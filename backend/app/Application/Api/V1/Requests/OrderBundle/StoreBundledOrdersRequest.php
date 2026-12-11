<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\OrderBundle;

use App\Domain\Customer\Support\PrintColors;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Order\Enums\AdditionalCostReason;
use App\Domain\Order\Enums\DeliveryPayer;
use App\Domain\Order\Enums\DesignSource;
use Closure;
use Illuminate\Validation\Rule;

/**
 * New orders into a bundle that exists (spec §5): the same body as {@see StoreOrderBundleRequest}
 * without `customer_id` and `client_token`, because the customer comes from the bundle.
 */
class StoreBundledOrdersRequest extends StoreOrderBundleRequest
{
    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'customer_shop_id' => ['nullable', 'integer', Rule::exists('customer_shops', 'id')->withoutTrashed()],
            'city_id' => ['required', 'integer', Rule::exists('cities', 'id')->withoutTrashed()],
            'region_id' => ['nullable', 'integer', Rule::exists('regions', 'id')->withoutTrashed()],
            'recipient_name' => ['nullable', 'string', 'max:255'],
            'recipient_phone' => ['nullable', 'string', 'max:20'],
            'address_details' => ['nullable', 'string', 'max:1000'],
            'delivery_paid_by' => ['nullable', Rule::enum(DeliveryPayer::class)],

            'orders' => ['required', 'array', 'min:1', 'max:20'],

            // ── One order's own keys, copied from StoreOrderRequest::rules() under `orders.*.` ──
            // Written out as literals (Scramble reads rules statically). The nested conditionals
            // (additional cost reason and note) are checked in after(), which can see the index.
            'orders.*.items' => ['required', 'array', 'min:1', 'max:100'],
            'orders.*.items.*.product_id' => ['required', 'integer', Rule::exists('products', 'id')->withoutTrashed()],
            'orders.*.items.*.product_variant_id' => ['required', 'integer', Rule::exists('product_variants', 'id')->withoutTrashed()],
            'orders.*.items.*.quantity' => ['required', 'numeric', 'min:0.001', 'max:999999999'],
            'orders.*.items.*.unit_price' => ['nullable', 'numeric', 'min:0', 'max:9999999.999'],
            // Refused outright to anybody without `products.view_cost`, as on a single order.
            'orders.*.items.*.unit_cost' => [
                Rule::prohibitedIf(fn (): bool => $this->user()?->can(PermissionName::ViewProductCost->value) !== true),
                'nullable', 'numeric', 'min:0', 'max:9999999.999',
            ],
            'orders.*.items.*.notes' => ['nullable', 'string', 'max:500'],
            'orders.*.items.*.sort_order' => ['sometimes', 'integer', 'min:0', 'max:65535'],
            'orders.*.vendor_id' => ['nullable', 'integer', Rule::exists('vendors', 'id')->withoutTrashed()],
            'orders.*.design_source' => ['sometimes', Rule::enum(DesignSource::class)],
            'orders.*.design_ids' => ['sometimes', 'array', 'max:50'],
            'orders.*.design_ids.*' => ['integer', Rule::exists('customer_designs', 'id')->withoutTrashed()],
            'orders.*.design_colors' => ['sometimes', 'array', 'max:50'],
            'orders.*.design_colors.*.design_id' => [
                'required', 'integer',
                // Only a design that is also in the SAME order's design_ids.
                function (string $attribute, mixed $value, Closure $fail): void {
                    if (! in_array((int) $value, $this->designIdsOfOrderAt($attribute), true)) {
                        $fail('ألوانٌ لتصميمٍ لم يُختر في الطلبية');
                    }
                },
            ],
            'orders.*.design_colors.*.print_colors' => ['required', 'array', 'min:1', 'max:'.PrintColors::MAX],
            'orders.*.design_colors.*.print_colors.*.name' => ['required', 'string', 'max:'.PrintColors::NAME_MAX],
            'orders.*.design_colors.*.print_colors.*.code' => ['nullable', 'string', 'max:'.PrintColors::CODE_MAX],
            'orders.*.design_colors.*.print_colors.*.hex' => [
                'nullable', 'required_without:orders.*.design_colors.*.print_colors.*.code', 'string', 'regex:'.PrintColors::HEX_PATTERN,
            ],
            'orders.*.design_fee' => ['nullable', 'numeric', 'min:0', 'max:9999999999.99', $this->wholeDinars('design_fee')],
            'orders.*.discount' => ['nullable', 'numeric', 'min:0', 'max:9999999999.99', $this->wholeDinars('discount')],
            'orders.*.additional_cost' => ['nullable', 'numeric', 'min:0', 'max:9999999999.99', $this->wholeDinars('additional_cost')],
            'orders.*.additional_cost_reason' => ['nullable', Rule::enum(AdditionalCostReason::class)],
            'orders.*.additional_cost_note' => ['nullable', 'string', 'max:500'],
            'orders.*.notes' => ['nullable', 'string', 'max:2000'],
            'orders.*.is_urgent' => ['sometimes', 'boolean'],
            'orders.*.tracking_number' => ['nullable', 'string', 'max:100'],

            // A bundle never takes a compensation order (spec §5); the four keys are refused.
            'orders.*.is_compensation' => ['prohibited'],
            'orders.*.compensation_reason' => ['prohibited'],
            'orders.*.compensation_note' => ['prohibited'],
            'orders.*.compensates_order_id' => ['prohibited'],
        ];
    }
}
