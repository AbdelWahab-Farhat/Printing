<?php

declare(strict_types=1);

namespace App\Domain\Order\Support;

use BackedEnum;
use DateTimeInterface;

/**
 * What one status move did, stored on its timeline row as `effects` — ORDER-STATUS-UNDO.md §٧٫١.
 *
 * **An undo reverses what is written here, never what the status usually does.** The same status
 * does different things on different visits: «جاهزة للطباعة» draws stock only while
 * `stock_deducted_at` is empty, and «جاهزة» books production only while `ready_at` is. An order
 * that went to the press, back to design and to «جاهزة للطباعة» again drew nothing the second
 * time, and undoing that visit must return nothing to the shelf.
 *
 * Collected by `ChangeOrderStatus` while the move runs and written with the row. Every key is
 * optional; only what happened is stored.
 */
final class TransitionEffects
{
    /** @var array<string, string|int|float|bool|null> */
    private array $columnsBefore = [];

    private bool $drewStock = false;

    private bool $restatedStock = false;

    /** @var array<int, string|null> order item id → `warehouse_quantity` before the move */
    private array $warehouseQuantitiesBefore = [];

    /** @var list<int> */
    private array $productionCostEntryIds = [];

    private ?int $paymentId = null;

    private ?int $reversedPaymentId = null;

    private ?int $approvedDesignId = null;

    /** @var array<int, string> order item id → `shortage_quantity` before the move */
    private array $shortagesBefore = [];

    private bool $partialDelivery = false;

    /**
     * The order columns the move is about to overwrite, as they stood. Called with the
     * attributes the move writes, before it writes them.
     *
     * @param  array<string, mixed>  $before  column → value read off the order
     */
    public function rememberColumns(array $before): void
    {
        foreach ($before as $column => $value) {
            if (array_key_exists($column, $this->columnsBefore)) {
                continue;
            }

            $this->columnsBefore[$column] = self::scalar($value);
        }
    }

    public function drewStock(): void
    {
        $this->drewStock = true;
    }

    public function restatedStock(): void
    {
        $this->restatedStock = true;
    }

    /** @param  array<int, string|null>  $quantities */
    public function rememberWarehouseQuantities(array $quantities): void
    {
        $this->warehouseQuantitiesBefore = $quantities;
    }

    /** @param  list<int>  $ids */
    public function bookedProductionCosts(array $ids): void
    {
        $this->productionCostEntryIds = array_values(array_map('intval', $ids));
    }

    public function recordedPayment(?int $paymentId): void
    {
        $this->paymentId = $paymentId;
    }

    public function reversedPayment(?int $paymentId): void
    {
        $this->reversedPaymentId = $paymentId;
    }

    public function approvedDesign(?int $designId): void
    {
        $this->approvedDesignId = $designId;
    }

    /** @param  array<int, string>  $quantities */
    public function rememberShortages(array $quantities): void
    {
        if ($this->shortagesBefore === []) {
            $this->shortagesBefore = $quantities;
        }
    }

    public function deliveredPartly(): void
    {
        $this->partialDelivery = true;
    }

    /** @return array<string, mixed> */
    public function toArray(): array
    {
        return array_filter([
            'columns_before' => $this->columnsBefore,
            'drew_stock' => $this->drewStock,
            'restated_stock' => $this->restatedStock,
            'warehouse_quantities_before' => $this->warehouseQuantitiesBefore,
            'production_cost_entry_ids' => $this->productionCostEntryIds,
            'payment_id' => $this->paymentId,
            'reversed_payment_id' => $this->reversedPaymentId,
            'approved_design_id' => $this->approvedDesignId,
            'shortages_before' => $this->shortagesBefore,
            'partial_delivery' => $this->partialDelivery,
        ], fn ($value) => $value !== null && $value !== false && $value !== []);
    }

    /**
     * Read back off a timeline row. Null on rows written before the column existed.
     *
     * @param  array<string, mixed>|null  $stored
     */
    public static function fromArray(?array $stored): ?self
    {
        if ($stored === null) {
            return null;
        }

        $effects = new self;
        $effects->columnsBefore = (array) ($stored['columns_before'] ?? []);
        $effects->drewStock = (bool) ($stored['drew_stock'] ?? false);
        $effects->restatedStock = (bool) ($stored['restated_stock'] ?? false);
        $effects->warehouseQuantitiesBefore = self::unkeyed($stored['warehouse_quantities_before'] ?? []);
        $effects->productionCostEntryIds = array_values(array_map('intval', (array) ($stored['production_cost_entry_ids'] ?? [])));
        $effects->paymentId = isset($stored['payment_id']) ? (int) $stored['payment_id'] : null;
        $effects->reversedPaymentId = isset($stored['reversed_payment_id']) ? (int) $stored['reversed_payment_id'] : null;
        $effects->approvedDesignId = isset($stored['approved_design_id']) ? (int) $stored['approved_design_id'] : null;
        /** @var array<int, string> $shortages */
        $shortages = array_map('strval', self::unkeyed($stored['shortages_before'] ?? []));
        $effects->shortagesBefore = $shortages;
        $effects->partialDelivery = (bool) ($stored['partial_delivery'] ?? false);

        return $effects;
    }

    /** @return array<string, string|int|float|bool|null> */
    public function columnsBefore(): array
    {
        return $this->columnsBefore;
    }

    public function didDrawStock(): bool
    {
        return $this->drewStock;
    }

    public function didRestateStock(): bool
    {
        return $this->restatedStock;
    }

    /** @return array<int, string|null> */
    public function warehouseQuantitiesBefore(): array
    {
        return $this->warehouseQuantitiesBefore;
    }

    /** @return list<int> */
    public function productionCostEntryIds(): array
    {
        return $this->productionCostEntryIds;
    }

    public function paymentId(): ?int
    {
        return $this->paymentId;
    }

    public function reversedPaymentId(): ?int
    {
        return $this->reversedPaymentId;
    }

    public function approvedDesignId(): ?int
    {
        return $this->approvedDesignId;
    }

    /** @return array<int, string> */
    public function shortagesBefore(): array
    {
        return $this->shortagesBefore;
    }

    public function wasPartialDelivery(): bool
    {
        return $this->partialDelivery;
    }

    private static function scalar(mixed $value): string|int|float|bool|null
    {
        return match (true) {
            $value === null, is_scalar($value) => $value,
            $value instanceof DateTimeInterface => $value->format(DateTimeInterface::ATOM),
            $value instanceof BackedEnum => $value->value,
            default => (string) $value,
        };
    }

    /**
     * @param  mixed  $stored
     * @return array<int, mixed>
     */
    private static function unkeyed($stored): array
    {
        $map = [];

        foreach ((array) $stored as $id => $value) {
            $map[(int) $id] = $value;
        }

        return $map;
    }
}
