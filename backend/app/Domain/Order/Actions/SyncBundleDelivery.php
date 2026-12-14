<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Carrier\CarrierService;
use App\Domain\Delivery\Enums\FulfilmentType;
use App\Domain\Identity\Models\User;
use App\Domain\Order\DTOs\BundleDeliveryValues;
use App\Domain\Order\DTOs\BundleSyncResult;
use App\Domain\Order\DTOs\OrderData;
use App\Domain\Order\DTOs\OrderDestination;
use App\Domain\Order\Enums\BundleDeliveryField;
use App\Domain\Order\Enums\DesignSource;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Exceptions\BundleResendNeedsConfirmation;
use App\Domain\Order\Exceptions\OrderCannotTakeBundleDelivery;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use Illuminate\Database\Eloquent\Collection;

/**
 * Keeps the delivery details of every order in a bundle the same (ORDER-BUNDLES-DESIGN.md §11).
 *
 * The details are the address (city, region, street), the recipient's name and phone, and who
 * pays delivery. When one order's change moves them, the same values are copied to the other
 * orders; an order that joins takes the values of the bundle's oldest open order.
 *
 * **Each other order meets the rules it would meet if it were edited directly**, through
 * {@see UpdateOrder} and {@see ChangeDeliveryPayer}. A field the order cannot take — its address
 * is frozen, it is closed, the move to «إعادة إرسال» needs a permission the actor lacks — is
 * decided **before** anything is written, with the same tests those actions make, and the order
 * keeps that field and is reported. Nothing here catches an exception: a refusal that still
 * reaches an action is a real failure and rolls the whole change back.
 *
 * **Locks.** The caller holds one transaction. The bundle row is locked first ({@see lockBundle()}),
 * then the edited order, then the others in ascending id. Every path that changes a bundle's
 * membership takes the bundle row first too, so two edits in one bundle wait for each other
 * instead of deadlocking.
 *
 * **No recursion.** The orders written here are changed through the actions, never through the
 * service method that calls this class, so a copied change is never copied again.
 */
final class SyncBundleDelivery
{
    private const CLOSED = 'الطلبية مغلقة';

    private const NEEDS_RESEND_PERMISSION = 'نقلها من «استلام مكتب» إلى «إعادة إرسال» يحتاج صلاحية هذه الحالة';

    private const IN_PARCEL = 'في طرد مفتوح لدى شركة التوصيل';

    public function __construct(
        private readonly UpdateOrder $updateOrder,
        private readonly ChangeDeliveryPayer $changePayer,
        private readonly ResolveOrderDestination $resolveDestination,
    ) {}

    /**
     * Lock the order's bundle row for the rest of the current transaction. Nothing without one.
     */
    public function lockBundle(Order $order): void
    {
        if ($order->order_bundle_id !== null) {
            OrderBundle::query()->whereKey($order->order_bundle_id)->lockForUpdate()->first();
        }
    }

    /**
     * Refuses an edit that would move orders of the bundle to «إعادة إرسال» without the yes.
     *
     * Asked only when at least one **other** order would move: an order alone in the edit keeps
     * today's behaviour, moving with the edit and no question asked. When others move, the edited
     * order is listed with them if it moves too.
     *
     * @throws BundleResendNeedsConfirmation
     */
    public function guardResends(Order $order, OrderData $data, ?User $actor, bool $confirmed): void
    {
        if ($confirmed || $order->order_bundle_id === null) {
            return;
        }

        $target = BundleDeliveryValues::fromEdit($data, $order);

        if (! $target->movesDestinationOf(BundleDeliveryValues::of($order))) {
            return;
        }

        $destination = ($this->resolveDestination)($target->cityId, $target->regionId);

        $moving = $this->siblingsOf($order, lock: false)
            ->filter(fn (Order $sibling): bool => $this->wouldMoveToResend($sibling, $target, $destination)
                && $this->refusalFor($sibling, BundleDeliveryField::Address, $target, $destination, $actor) === null)
            ->values()
            ->all();

        if ($moving === []) {
            return;
        }

        if ($this->wouldMoveToResend($order, $target, $destination)) {
            array_unshift($moving, $order);
        }

        throw BundleResendNeedsConfirmation::make($moving);
    }

    /**
     * Copies what an edit changed on [$source] to the other orders of its bundle.
     *
     * @param  BundleDeliveryValues  $before  the source's values before the edit
     * @return BundleSyncResult|null null when the order is in no bundle or the edit moved none of
     *                               the details
     */
    public function propagateEdit(Order $source, BundleDeliveryValues $before, ?User $actor): ?BundleSyncResult
    {
        if ($source->order_bundle_id === null) {
            return null;
        }

        $after = BundleDeliveryValues::of($source);
        $fields = $after->differencesFrom($before, BundleDeliveryField::editable());

        if ($fields === []) {
            return null;
        }

        $destination = in_array(BundleDeliveryField::Address, $fields, true)
            ? ($this->resolveDestination)($after->cityId, $after->regionId)
            : null;

        $updated = [];
        $skipped = [];

        foreach ($this->siblingsOf($source, lock: true) as $sibling) {
            $need = $after->differencesFrom(BundleDeliveryValues::of($sibling), $fields);

            if ($need === []) {
                continue;
            }

            [$allowed, $reasons] = $this->sortFields($sibling, $need, $after, $destination, $actor);

            if ($allowed !== []) {
                ($this->updateOrder)($sibling, $this->editFor($sibling, $after, $allowed), $actor);
                $updated[] = (string) $sibling->code;
            }

            if ($reasons !== []) {
                $skipped[] = ['code' => (string) $sibling->code, 'reason' => implode('، ', $reasons)];
            }
        }

        return $this->result($source, $updated, $skipped);
    }

    /**
     * Copies a new delivery payer to the other orders of the bundle.
     *
     * An order in an open courier parcel is skipped: the parcel's own payer change covers the
     * orders it holds, and the caller has already changed those named in [$alreadyChanged].
     *
     * @param  list<int>  $alreadyChanged  ids of the orders the caller changed with the source
     */
    public function propagatePayer(Order $source, array $alreadyChanged): ?BundleSyncResult
    {
        if ($source->order_bundle_id === null) {
            return null;
        }

        $after = BundleDeliveryValues::of($source);
        $updated = [];
        $skipped = [];

        foreach ($this->siblingsOf($source, lock: true) as $sibling) {
            if (in_array((int) $sibling->getKey(), $alreadyChanged, true)
                || $sibling->delivery_paid_by === $after->deliveryPaidBy) {
                continue;
            }

            $reason = $this->payerRefusalFor($sibling);

            if ($reason !== null) {
                $skipped[] = ['code' => (string) $sibling->code, 'reason' => $reason];

                continue;
            }

            ($this->changePayer)($sibling, $after->deliveryPaidBy);
            $updated[] = (string) $sibling->code;
        }

        return $this->result($source, $updated, $skipped);
    }

    /**
     * Gives orders joining [$bundle] the delivery details of its oldest open order.
     *
     * All or nothing: an order that cannot take a detail refuses the whole attach, so a bundle
     * never gains an order that will travel under another address. The orders must already be
     * locked by the caller, with the bundle row before them.
     *
     * @param  Collection<int, Order>  $joining
     *
     * @throws OrderCannotTakeBundleDelivery
     * @throws BundleResendNeedsConfirmation
     */
    public function alignJoining(OrderBundle $bundle, Collection $joining, ?User $actor, bool $confirmed): void
    {
        $reference = $this->referenceOf($bundle, $joining->modelKeys());

        if ($reference === null) {
            return;
        }

        $values = BundleDeliveryValues::of($reference);
        $destination = null;
        $plans = [];
        $moving = [];

        foreach ($joining as $order) {
            $need = $values->differencesFrom(BundleDeliveryValues::of($order), BundleDeliveryField::cases());

            if ($need === []) {
                continue;
            }

            if (in_array(BundleDeliveryField::Address, $need, true)) {
                $destination ??= ($this->resolveDestination)($values->cityId, $values->regionId);
            }

            foreach ($need as $field) {
                $reason = $field === BundleDeliveryField::DeliveryPayer
                    ? $this->payerRefusalFor($order)
                    : $this->refusalFor($order, $field, $values, $destination, $actor);

                if ($reason !== null) {
                    throw OrderCannotTakeBundleDelivery::make((string) $order->code, $reason);
                }
            }

            if ($destination !== null && $this->wouldMoveToResend($order, $values, $destination)) {
                $moving[] = $order;
            }

            $plans[] = [$order, $need];
        }

        if ($moving !== [] && ! $confirmed) {
            throw BundleResendNeedsConfirmation::make($moving);
        }

        foreach ($plans as [$order, $need]) {
            $edited = array_values(array_filter($need, fn (BundleDeliveryField $field): bool => $field !== BundleDeliveryField::DeliveryPayer));

            if ($edited !== []) {
                $order = ($this->updateOrder)($order, $this->editFor($order, $values, $edited), $actor);
            }

            if (in_array(BundleDeliveryField::DeliveryPayer, $need, true)) {
                ($this->changePayer)($order, $values->deliveryPaidBy);
            }
        }
    }

    /**
     * The order a new order taken into [$bundle] copies its delivery details from, or null.
     */
    public function referenceValues(OrderBundle $bundle): ?BundleDeliveryValues
    {
        $reference = $this->referenceOf($bundle, []);

        return $reference === null ? null : BundleDeliveryValues::of($reference);
    }

    /**
     * The bundle's oldest open order, outside [$exclude]: the one whose details the others follow.
     * A closed order's address is history, not a plan, so it is never the reference.
     *
     * @param  list<int|string>  $exclude
     */
    private function referenceOf(OrderBundle $bundle, array $exclude): ?Order
    {
        return Order::query()
            ->where('order_bundle_id', $bundle->getKey())
            ->whereKeyNot($exclude)
            ->orderBy('id')
            ->get()
            ->first(fn (Order $order): bool => ! $order->status->isClosed());
    }

    /**
     * @return Collection<int, Order>
     */
    private function siblingsOf(Order $order, bool $lock): Collection
    {
        $query = Order::query()
            ->where('order_bundle_id', $order->order_bundle_id)
            ->whereKeyNot($order->getKey())
            ->orderBy('id');

        return ($lock ? $query->lockForUpdate() : $query)->get();
    }

    /**
     * Splits [$need] into the fields [$order] can take and the reasons it keeps the others.
     *
     * @param  list<BundleDeliveryField>  $need
     * @return array{0: list<BundleDeliveryField>, 1: list<string>}
     */
    private function sortFields(Order $order, array $need, BundleDeliveryValues $values, ?OrderDestination $destination, ?User $actor): array
    {
        $allowed = [];
        $reasons = [];

        foreach ($need as $field) {
            $reason = $this->refusalFor($order, $field, $values, $destination, $actor);

            if ($reason === null) {
                $allowed[] = $field;
            } elseif (! in_array($reason, $reasons, true)) {
                $reasons[] = $reason;
            }
        }

        return [$allowed, $reasons];
    }

    /**
     * Why [$order] cannot take [$field] from [$values], or null when it can: the tests
     * {@see UpdateOrder} makes, asked before it is called.
     */
    private function refusalFor(Order $order, BundleDeliveryField $field, BundleDeliveryValues $values, ?OrderDestination $destination, ?User $actor): ?string
    {
        // UpdateOrder::guardClosedOrder(): a closed order takes a discount and nothing else.
        if ($order->status->isClosed()) {
            return self::CLOSED;
        }

        $frozen = sprintf('العنوان والهاتف لا يتغيّران وهي «%s»', $order->status->label());

        return match ($field) {
            BundleDeliveryField::Address => match (true) {
                ! $values->movesDestinationOf(BundleDeliveryValues::of($order)) => null,
                ! $order->destinationIsEditable() => $frozen,
                $destination !== null
                    && $this->wouldMoveToResend($order, $values, $destination)
                    && $actor?->can(OrderStatus::Resend->permission()->value) !== true => self::NEEDS_RESEND_PERMISSION,
                default => null,
            },
            BundleDeliveryField::RecipientPhone => $order->destinationIsEditable() ? null : $frozen,
            BundleDeliveryField::RecipientName => null,
            BundleDeliveryField::DeliveryPayer => $this->payerRefusalFor($order),
        };
    }

    /**
     * Why [$order]'s payer cannot follow the bundle, or null: the test {@see ChangeDeliveryPayer}
     * makes, and the open parcel whose payer is changed for all its orders at once.
     */
    private function payerRefusalFor(Order $order): ?string
    {
        if (! $order->deliveryPayerIsEditable()) {
            return self::CLOSED;
        }

        // Resolved here rather than injected, as GuardBundleMembership does: the carrier context
        // reaches the order service again, and a constructor dependency would be a cycle.
        return app(CarrierService::class)->openParcelFor($order) === null ? null : self::IN_PARCEL;
    }

    /**
     * The move UpdateOrder::moveToResend() makes: an order at the counter given a delivery city.
     */
    private function wouldMoveToResend(Order $order, BundleDeliveryValues $values, OrderDestination $destination): bool
    {
        return $order->status === OrderStatus::OfficePickup
            && $destination->fulfilmentType === FulfilmentType::Delivery
            && $values->movesDestinationOf(BundleDeliveryValues::of($order));
    }

    /**
     * The edit that changes [$fields] of [$order] to [$values] and leaves everything else as it is.
     *
     * Built from the order's own columns because UpdateOrder takes the whole order, the way the
     * edit form sends it. The lines are left out, which leaves them untouched, and so is the
     * urgent flag. A field not being copied is sent back exactly as stored, untrimmed: UpdateOrder
     * compares the phone as it is stored, and a frozen phone with a stray space must not read as
     * somebody changing it.
     *
     * @param  list<BundleDeliveryField>  $fields
     */
    private function editFor(Order $order, BundleDeliveryValues $values, array $fields): OrderData
    {
        $copies = fn (BundleDeliveryField $field): bool => in_array($field, $fields, true);
        $address = $copies(BundleDeliveryField::Address);

        return new OrderData(
            customerId: (int) $order->customer_id,
            cityId: $address ? $values->cityId : (int) $order->city_id,
            customerShopId: $order->customer_shop_id === null ? null : (int) $order->customer_shop_id,
            regionId: $address ? $values->regionId : ($order->region_id === null ? null : (int) $order->region_id),
            designSource: $order->design_source ?? DesignSource::None,
            recipientName: $copies(BundleDeliveryField::RecipientName) ? $values->recipientName : $order->recipient_name,
            recipientPhone: $copies(BundleDeliveryField::RecipientPhone) ? $values->recipientPhone : $order->recipient_phone,
            addressDetails: $address ? $values->addressDetails : $order->address_details,
            notes: $order->notes,
            discount: (string) $order->discount,
            additionalCost: (string) $order->additional_cost,
            additionalCostReason: $order->additional_cost_reason,
            additionalCostNote: $order->additional_cost_note,
            vendorId: $order->vendor_id === null ? null : (int) $order->vendor_id,
            trackingNumber: $order->tracking_number,
        );
    }

    /**
     * @param  list<string>  $updated
     * @param  list<array{code: string, reason: string}>  $skipped
     */
    private function result(Order $source, array $updated, array $skipped): ?BundleSyncResult
    {
        if ($updated === [] && $skipped === []) {
            return null;
        }

        $code = OrderBundle::withTrashed()->whereKey($source->order_bundle_id)->value('code');

        return new BundleSyncResult((string) $code, $updated, $skipped);
    }
}
