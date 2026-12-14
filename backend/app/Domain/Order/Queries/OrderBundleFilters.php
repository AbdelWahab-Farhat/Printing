<?php

declare(strict_types=1);

namespace App\Domain\Order\Queries;

final readonly class OrderBundleFilters
{
    public function __construct(
        /** Matches the bundle code, or the customer's name, code or phone. */
        public ?string $search = null,
        public ?int $customerId = null,
        /** `true`: at least one live order not yet closed. `false`: none. Null: both. */
        public ?bool $hasOpenOrders = null,
    ) {}

    /**
     * @param  array<string, mixed>  $query
     */
    public static function fromArray(array $query): self
    {
        $search = trim((string) ($query['search'] ?? ''));
        $customer = $query['customer_id'] ?? null;
        $open = $query['has_open_orders'] ?? null;

        return new self(
            search: $search !== '' ? $search : null,
            customerId: is_numeric($customer) ? (int) $customer : null,
            hasOpenOrders: $open === null || $open === ''
                ? null
                : filter_var($open, FILTER_VALIDATE_BOOLEAN, FILTER_NULL_ON_FAILURE),
        );
    }
}
