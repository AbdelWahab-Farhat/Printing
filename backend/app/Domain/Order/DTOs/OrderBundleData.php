<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

/**
 * A bundle as a request describes it: the fields every order shares, written once, and the
 * per-order blocks that are laid over them.
 */
final readonly class OrderBundleData
{
    /** The keys that belong to the bundle's shared top level and are copied into every order. */
    private const SHARED_KEYS = [
        'customer_shop_id', 'city_id', 'region_id', 'recipient_name', 'recipient_phone',
        'address_details', 'delivery_paid_by',
    ];

    /**
     * @param  array<string, mixed>  $shared  the shared keys that were sent, still in request form
     * @param  list<array<string, mixed>>  $orders  per-order blocks, still in request form
     */
    public function __construct(
        public int $customerId,
        public ?string $notes,
        public ?string $clientToken,
        public array $shared,
        public array $orders,
    ) {}

    /**
     * @param  array<string, mixed>  $validated
     */
    public static function fromArray(array $validated): self
    {
        $notes = trim((string) ($validated['notes'] ?? ''));
        $token = trim((string) ($validated['client_token'] ?? ''));

        return new self(
            customerId: (int) ($validated['customer_id'] ?? 0),
            notes: $notes !== '' ? $notes : null,
            clientToken: $token !== '' ? $token : null,
            shared: array_intersect_key($validated, array_flip(self::SHARED_KEYS)),
            orders: array_values(is_array($validated['orders'] ?? null) ? $validated['orders'] : []),
        );
    }

    /**
     * @return list<OrderData>
     */
    public function ordersAsData(): array
    {
        return array_map(
            fn (array $order): OrderData => OrderData::fromArray([
                ...$this->shared,
                ...$order,
                'customer_id' => $this->customerId,
            ]),
            $this->orders,
        );
    }
}
