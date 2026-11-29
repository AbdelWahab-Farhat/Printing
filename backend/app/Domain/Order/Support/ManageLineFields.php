<?php

declare(strict_types=1);

namespace App\Domain\Order\Support;

use App\Application\Api\V1\Requests\Order\ManageOrderLinesRequest;
use App\Application\Api\V1\Resources\OrderResource;
use App\Domain\Catalog\Enums\PricingUnit;
use App\Domain\Catalog\Enums\ProductionMode;
use App\Domain\Catalog\Models\ProductPriceTier;
use App\Domain\Order\Actions\ManageOrderLines;
use App\Domain\Order\DTOs\LineManagement;
use App\Domain\Order\DTOs\ManagedLine;
use App\Domain\Order\DTOs\TransitionField;
use App\Domain\Order\Enums\OrderFlow;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Support\DecimalText;

/**
 * What "Manage order lines" may change on one order, line by line — the one place its rules live.
 *
 * **One description, read three times**, the way {@see TransitionFields} is for a status change:
 * {@see OrderResource} sends it as `manage_lines`, {@see ManageOrderLinesRequest} derives its
 * validation from the same fields, and {@see ManageOrderLines} refuses, under the order's lock,
 * whatever {@see refusals()} finds against a fresh copy. The app draws what it is sent and holds
 * no rule of its own, so opening or locking a box is a change here alone.
 *
 * **Per line, two boxes and no price** (owner's decisions, 2026-11-28):
 *
 * - "Quantity" — in the unit the line is sold in. The unit price follows it on the server
 *   (`AddOrderItem::reprice()`); nobody types a price here.
 * - "Stock quantity" — what left, or will leave, the shelf, in the shelf's unit. On a line whose
 *   two units agree it *is* the quantity, so it follows that box read-only. On a line stocked in
 *   another unit (printed bags sold by the piece, weighed by the kilo) it is its own figure once
 *   the stock has been drawn, and read-only and empty before.
 *
 * **What locks a box, in the order it is asked:**
 *
 * 1. The order — under review, delivered, settled, cancelled, rejected, instant or archived: the
 *    whole form, with one reason.
 * 2. A courier holding the parcel — an open Nawris parcel, "Out for delivery", or a return still
 *    with the courier or the carrier, whichever courier it is: nothing that changes the total, so
 *    every quantity. A correction of what left the shelf changes no total and stays. Back at the
 *    office ("Returned office", "Resend") the parcel is ours again, unless Nawris still holds it.
 * 3. The press — from "Printing" a printed line's quantity is ink on bags; fewer bags taken is
 *    a partial delivery, never bags back on the plain shelf.
 * 4. A draw that cannot move again — see {@see RedrawGuard}: every box that would move it.
 * 5. A product archived, or a size removed, since the order was taken — it has no catalogue
 *    entry to price a new quantity from. What left the shelf can still be corrected.
 * 6. An unpriced quote-on-request line — it has no price to follow its quantity with.
 *
 * An outsourced line has no stock box at all: its goods were never on a shelf of ours.
 */
final class ManageLineFields
{
    /**
     * The statuses the screen is shut in, whatever else holds — see {@see unavailableBecause()}.
     *
     * @var list<OrderStatus>
     */
    private const SHUT = [
        OrderStatus::Requested,
        OrderStatus::Delivered,
        OrderStatus::Settled,
        OrderStatus::Cancelled,
        OrderStatus::RequestRejected,
    ];

    /**
     * The statuses that say the press has run on this order, or that the bags are past it.
     *
     * @var list<OrderStatus>
     */
    private const PAST_THE_PRESS = [
        OrderStatus::Printing,
        OrderStatus::Ready,
        OrderStatus::OfficePickup,
        OrderStatus::OutForDelivery,
        OrderStatus::ReturnedCourier,
        OrderStatus::ReturnedCarrier,
        OrderStatus::ReturnedOffice,
        OrderStatus::Resend,
    ];

    public const PRINTED_QUANTITY_LOCKED = 'بعد الطباعة: الكمية الأقل تُسجَّل بالتسليم الجزئي';

    public const AT_THE_CARRIER = 'الطلبية عند شركة الشحن: لا يمكن تغيير الإجمالي';

    public const WITH_THE_COURIER = 'الطلبية مع المندوب: لا يمكن تغيير الإجمالي';

    public const PRODUCT_ARCHIVED = 'المنتج مؤرشف: لا يمكن إعادة تسعيره';

    /**
     * The ceiling on either box. A million bags or kilos on one line is far past any real order,
     * and it keeps quantity × price inside the columns the totals are written to.
     */
    public const MAX_QUANTITY = 1000000;

    /** A figure the columns can hold: up to seven whole digits and three decimals, no sign. */
    private const DECIMAL = '/^\d{1,7}(\.\d{1,3})?$/';

    /**
     * Where the courier physically holds the parcel, whoever the courier is.
     *
     * @var list<OrderStatus>
     */
    private const WITH_A_COURIER = [
        OrderStatus::OutForDelivery,
        OrderStatus::ReturnedCourier,
    ];

    public static function quantityKey(OrderItem $item): string
    {
        return "lines.{$item->getKey()}.quantity";
    }

    public static function stockQuantityKey(OrderItem $item): string
    {
        return "lines.{$item->getKey()}.stock_quantity";
    }

    /**
     * [$parcelOpen] is whether a Nawris parcel holding this order is still open. Asked by the
     * caller because an order may not know a carrier exists (RULES §3): the resource reads the
     * parcel the controller attached, and the request and the action ask the carrier.
     */
    public static function for(Order $order, bool $parcelOpen): LineManagement
    {
        $order->loadMissing([
            'items.product.productCategory.parent',
            // How a line is made, even once its product is archived — see OrderItem::productionMode().
            'items.archivedProduct.productCategory.parent',
            'items.variant.stockItem',
            'items.variant.priceTiers',
        ]);

        $shut = self::unavailableBecause($order);

        $totalLock = match (true) {
            $parcelOpen, $order->status === OrderStatus::ReturnedCarrier => self::AT_THE_CARRIER,
            in_array($order->status, self::WITH_A_COURIER, true) => self::WITH_THE_COURIER,
            default => null,
        };

        // Asked once for the order: whether its draw may be put back and taken again.
        $drawLock = $shut === null && $order->stock_deducted_at !== null
            ? RedrawGuard::refusal($order)?->getMessage()
            : null;

        $lines = [];

        foreach ($order->items as $item) {
            $lines[] = self::line($order, $item, $shut, $totalLock, $drawLock);
        }

        return new LineManagement(
            available: $shut === null,
            reason: $shut,
            lines: $lines,
            notices: $shut === null ? self::notices($order, $totalLock) : [],
        );
    }

    /**
     * Every answer the descriptions refuse, keyed like the answers: `lines.12.quantity` => why.
     *
     * **The action's half of "one logic".** The request already refused all of this through the
     * rules the same fields produce; this asks again under the order's lock, of a description
     * built from the order as it stands now — a parcel handed over, or the press started, while
     * the screen was open.
     *
     * @param  array<string, string>  $answers  only the boxes the client sent, keyed by field key
     * @return array<string, string>
     */
    public static function refusals(LineManagement $management, array $answers): array
    {
        $refusals = [];

        foreach ($answers as $key => $answer) {
            $field = $management->field($key);

            if ($field === null) {
                $refusals[$key] = 'هذا البند ليس من بنود الطلبية، أو لا يُعدَّل هنا — أعد فتح الطلبية';

                continue;
            }

            if ($field->locked) {
                $refusals[$key] = $field->lockReason ?? "«{$field->label}» لا يُعدَّل هنا";

                continue;
            }

            // Digits, a point and three decimals at most — before any arithmetic, which would
            // choke on «2e1» or overflow on a figure no column can hold.
            if (preg_match(self::DECIMAL, $answer) !== 1) {
                $refusals[$key] = "{$field->label}: رقمٌ بثلاث خانات عشرية على الأكثر";

                continue;
            }

            if ($field->min !== null && bccomp($answer, self::decimal($field->min), 3) < 0) {
                $refusals[$key] = "{$field->label} لا يقل عن ".DecimalText::trim(self::decimal($field->min));

                continue;
            }

            if ($field->max !== null && bccomp($answer, self::decimal($field->max), 3) > 0) {
                $refusals[$key] = "{$field->label} لا يزيد على ".DecimalText::trim(self::decimal($field->max));

                continue;
            }

            if ($field->whole && preg_match('/^\d+(\.0+)?$/', $answer) !== 1) {
                $refusals[$key] = "{$field->label} بالعدد الكامل، بلا كسور";
            }
        }

        // A box made mandatory by another one being answered — "Stock quantity" beside a moved
        // quantity on a line weighed by the kilo.
        foreach ($management->fields() as $field) {
            if ($field->locked || $field->requiredWith === null) {
                continue;
            }

            if (isset($answers[$field->requiredWith]) && ! isset($answers[$field->key])) {
                $refusals[$field->key] ??= "{$field->label} مطلوب مع تغيير الكمية";
            }
        }

        // A box reset by another must be typed anew when that one moves: the old figure belongs
        // to the old value. Sent back unchanged it would leave the shelf as it was.
        foreach ($management->fields() as $field) {
            $partner = $field->resetWith === null ? null : $management->field($field->resetWith);

            if ($field->locked || $partner === null || ! isset($answers[$field->key], $answers[$partner->key])) {
                continue;
            }

            $moved = $partner->value === null
                || preg_match(self::DECIMAL, $answers[$partner->key]) !== 1
                || bccomp($answers[$partner->key], $partner->value, 3) !== 0;

            if ($moved
                && $field->value !== null
                && preg_match(self::DECIMAL, $answers[$field->key]) === 1
                && bccomp($answers[$field->key], $field->value, 3) === 0) {
                $refusals[$field->key] ??= "أدخل {$field->label} للكمية الجديدة — القديمة كانت للكمية السابقة";
            }
        }

        return $refusals;
    }

    /**
     * Why the whole form is shut, or null when it is open.
     */
    private static function unavailableBecause(Order $order): ?string
    {
        return match (true) {
            $order->trashed() => 'الطلبية في الأرشيف: لا تُدار بنودها',
            $order->isInstant() => 'طلبية فورية: تُعدَّل من شاشتها',
            $order->status === OrderStatus::Requested => 'الطلبية بانتظار المراجعة: تُقبل أولاً ثم تُدار بنودها',
            in_array($order->status, self::SHUT, true) => "لا تُدار بنود طلبية «{$order->status->label()}»",
            default => null,
        };
    }

    private static function line(Order $order, OrderItem $item, ?string $shut, ?string $totalLock, ?string $drawLock): ManagedLine
    {
        $outsourced = $item->productionMode() === ProductionMode::Outsourced;
        $drawn = $item->fulfillment_stock_movement_id !== null;

        $fields = [self::quantity($order, $item, $shut, $totalLock, $drawLock, $outsourced, $drawn)];

        if (! $outsourced) {
            $fields[] = self::stockQuantity($order, $item, $fields[0], $shut, $drawLock, $drawn);
        }

        return new ManagedLine(
            id: (int) $item->getKey(),
            title: "{$item->product_name} — {$item->variant_label}",
            unitPrice: $item->unit_price === null ? null : (string) $item->unit_price,
            lineTotal: $item->line_total === null ? null : (string) $item->line_total,
            fields: $fields,
        );
    }

    /**
     * "Quantity" — in the unit the line is sold in. See the class docblock for what locks it.
     */
    private static function quantity(
        Order $order,
        OrderItem $item,
        ?string $shut,
        ?string $totalLock,
        ?string $drawLock,
        bool $outsourced,
        bool $drawn,
    ): TransitionField {
        $lock = match (true) {
            $shut !== null => $shut,
            $totalLock !== null => $totalLock,
            $item->productionMode() === ProductionMode::InHouse && self::pressRan($order) => self::PRINTED_QUANTITY_LOCKED,
            $drawn && $drawLock !== null => $drawLock,
            // Nothing to price a new quantity from: the catalogue no longer holds the product, or
            // the size. Archived, not changed — so the line keeps the price it was sold at.
            $item->product === null || $item->variant === null => self::PRODUCT_ARCHIVED,
            ! $item->isPriced() && ! $item->product->hasListedPrices() => 'بند بلا سعر: يُسعَّر من «تعديل الطلبية» أولاً',
            default => null,
        };

        $hint = match (true) {
            $lock !== null => null,
            $outsourced => 'بند وسيط: يُعاد تسعيره، ولا يخرج شيء من المخزن',
            $drawn => 'تغيير الكمية يعيد السحب من المخزن',
            default => null,
        };

        return TransitionField::number(
            key: self::quantityKey($item),
            label: self::quantityLabel($item->pricing_unit),
            min: (float) self::quantityFloor($item),
            max: self::MAX_QUANTITY,
            hint: $hint,
            value: (string) $item->quantity,
            whole: $item->pricing_unit->requiresWholeQuantities(),
            unit: $item->pricing_unit->label(),
            locked: $lock !== null,
            lockReason: $lock,
        );
    }

    /**
     * "Stock quantity" — always drawn on a line we stock, so what leaves the shelf is never a
     * guess. See the class docblock.
     */
    private static function stockQuantity(
        Order $order,
        OrderItem $item,
        TransitionField $quantity,
        ?string $shut,
        ?string $drawLock,
        bool $drawn,
    ): TransitionField {
        $unit = $item->stockUnit();
        $label = "الكمية من المخزن ({$unit->label()})";
        $key = self::stockQuantityKey($item);

        // The units agree: what leaves is the quantity, so the box follows that one.
        if (! $item->isStockedInAnotherUnit()) {
            return TransitionField::number(
                key: $key,
                label: $label,
                hint: 'تتبع الكمية',
                value: $drawn ? $item->producedQuantity() : (string) $item->quantity,
                whole: $unit->requiresWholeQuantities(),
                unit: $unit->label(),
                locked: true,
                follows: $quantity->key,
            );
        }

        // Weighed at the draw, and not before: there is nothing on the scale yet.
        if (! $drawn) {
            return TransitionField::number(
                key: $key,
                label: $label,
                hint: 'يُوزن عند «'.self::drawingStatus($order)->label().'»',
                unit: $unit->label(),
                locked: true,
            );
        }

        $lock = $shut ?? $drawLock;

        return TransitionField::number(
            key: $key,
            label: $label,
            // Above zero: a line that keeps its quantity keeps some goods. Taking all of them
            // back is a partial delivery or a cancellation, not a correction.
            min: $unit->requiresWholeQuantities() ? 1 : 0.001,
            max: self::MAX_QUANTITY,
            hint: $lock !== null ? null : (
                $quantity->locked
                    ? 'تصحيح ما خرج من المخزن فقط — الكمية لا تتغيّر'
                    : 'ما خرج من المخزن — يُصحَّح وحده، ويُدخل من جديد إن تغيّرت الكمية'
            ),
            value: $item->producedQuantity(),
            whole: $unit->requiresWholeQuantities(),
            unit: $unit->label(),
            locked: $lock !== null,
            lockReason: $lock,
            // A moved quantity takes a fresh figure with it: the old weight was for the old count,
            // so the box empties when the quantity moves and the old figure is refused beside it.
            requiredWith: $quantity->locked ? null : $quantity->key,
            resetWith: $quantity->locked ? null : $quantity->key,
        );
    }

    /**
     * @return list<TransitionField>
     */
    private static function notices(Order $order, ?string $totalLock): array
    {
        $notices = [];

        if ($totalLock !== null) {
            $notices[] = TransitionField::notice('notice_total_locked', 'الكميات مقفلة', $totalLock);
        }

        $notices[] = TransitionField::notice(
            'notice_price',
            'السعر',
            'يتغيّر سعر الوحدة تلقائياً حسب الكمية، ويُعاد حساب الإجمالي',
        );

        if ($order->is_compensation) {
            $notices[] = TransitionField::notice(
                'notice_compensation',
                'طلبية تعويض',
                'إجماليها صفر مهما تغيّرت الكميات',
            );
        }

        if ($order->ready_at !== null) {
            $notices[] = TransitionField::notice(
                'notice_costs',
                'التكلفة',
                'بعد «جاهزة» تُعاد حساب تكلفة كل بند تغيّر ما خرج له من المخزن أو كميته',
            );
        }

        return $notices;
    }

    /**
     * "Quantity" for a line sold by the piece, "Quantity (kg)" for one sold by weight.
     */
    private static function quantityLabel(PricingUnit $unit): string
    {
        return $unit === PricingUnit::Piece ? 'الكمية' : "الكمية ({$unit->label()})";
    }

    /**
     * The lowest quantity the line may take: one unit, the catalogue's minimum and lowest price
     * tier, and never below what is recorded missing — the floors `AddOrderItem` and
     * `SyncOrderItems` would otherwise refuse with no box to point at.
     */
    private static function quantityFloor(OrderItem $item): string
    {
        $floors = [$item->pricing_unit->requiresWholeQuantities() ? '1' : '0.001'];

        if ($item->shortage_quantity !== null) {
            $floors[] = (string) $item->shortage_quantity;
        }

        $product = $item->product;

        if ($product !== null) {
            $floors[] = (string) $product->min_order_quantity;

            if ($product->hasListedPrices() && $item->variant !== null && $item->variant->priceTiers->isNotEmpty()) {
                $floors[] = (string) $item->variant->priceTiers
                    ->sortBy(fn (ProductPriceTier $tier): float => (float) $tier->min_quantity)
                    ->first()
                    ?->min_quantity;
            }
        }

        $floor = '0';

        foreach ($floors as $candidate) {
            if (bccomp($candidate, $floor, 3) > 0) {
                $floor = $candidate;
            }
        }

        return $floor;
    }

    /**
     * Whether the press has run on this order, or the bags are past it: the status says so, or
     * the stamps do for an order sent back to the designer after the press started.
     */
    private static function pressRan(Order $order): bool
    {
        return in_array($order->status, self::PAST_THE_PRESS, true)
            || $order->printing_started_at !== null
            || $order->ready_at !== null;
    }

    /** Where this order's stock leaves the shelf: "Ready" on the plain road, else the handover. */
    private static function drawingStatus(Order $order): OrderStatus
    {
        return $order->production_flow === OrderFlow::NoProduction
            ? OrderStatus::Ready
            : OrderStatus::ReadyToPrint;
    }

    private static function decimal(float $value): string
    {
        return number_format($value, 3, '.', '');
    }
}
