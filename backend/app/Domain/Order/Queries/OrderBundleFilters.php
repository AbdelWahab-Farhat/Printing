<?php

declare(strict_types=1);

namespace App\Domain\Order\Queries;

use App\Domain\Order\Enums\OrderBundleListState;

final readonly class OrderBundleFilters
{
    public function __construct(
        /** The bundle's code, the number of an order in it, or the customer's name, code or phone. */
        public ?string $search = null,
        public ?int $customerId = null,
        /** `true`: at least one live order not yet closed. `false`: none. Null: both. */
        public ?bool $hasOpenOrders = null,
        /** How ready the bundle is; null does not restrict. */
        public ?OrderBundleListState $state = null,
    ) {}

    /**
     * @param  array<string, mixed>  $query
     */
    public static function fromArray(array $query): self
    {
        $search = trim((string) ($query['search'] ?? ''));
        $customer = $query['customer_id'] ?? null;
        $open = $query['has_open_orders'] ?? null;
        $state = $query['state'] ?? null;

        return new self(
            search: $search !== '' ? $search : null,
            customerId: is_numeric($customer) ? (int) $customer : null,
            hasOpenOrders: $open === null || $open === ''
                ? null
                : filter_var($open, FILTER_VALIDATE_BOOLEAN, FILTER_NULL_ON_FAILURE),
            state: is_string($state) ? OrderBundleListState::tryFrom($state) : null,
        );
    }
}
