<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\Order;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Order\Enums\AdditionalCostReason;
use App\Domain\Order\Enums\DesignSource;
use Illuminate\Validation\Rule;

/**
 * The same shape as creating, minus the two things an order may not change.
 *
 * `customer_id` is absent: an order belongs to whoever placed it, and reassigning one would
 * rewrite two histories to fix a typo. `items` becomes optional — omitting it leaves the lines
 * alone, exactly as omitting `variants` leaves a product's price list alone.
 *
 * Written out in full rather than merged onto the parent's: Scramble reads `rules()` statically
 * to build the request body and cannot follow `array_merge(parent::rules(), …)`, which would
 * publish this endpoint with no documented body at all.
 */
class UpdateOrderRequest extends StoreOrderRequest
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

            'design_source' => ['sometimes', Rule::enum(DesignSource::class)],

            'recipient_name' => ['nullable', 'string', 'max:255'],
            'recipient_phone' => ['nullable', 'string', 'max:20'],
            'address_details' => ['nullable', 'string', 'max:1000'],
            'notes' => ['nullable', 'string', 'max:2000'],

            // No `design_fee`: an edit never moves it, and older builds that still send it are
            // simply not read. It has its own route — see SetOrderDesignFeeRequest.
            'discount' => ['nullable', 'numeric', 'min:0', 'max:9999999999.99', $this->wholeDinars('discount')],

            // The same three as on the way in — see StoreOrderRequest for why the reason is
            // required as soon as there is an amount to explain.
            'additional_cost' => ['nullable', 'numeric', 'min:0', 'max:9999999999.99', $this->wholeDinars('additional_cost')],
            'additional_cost_reason' => [
                Rule::requiredIf(fn () => (float) $this->input('additional_cost', 0) > 0),
                'nullable',
                Rule::enum(AdditionalCostReason::class),
            ],
            'additional_cost_note' => [
                Rule::requiredIf(
                    fn () => $this->input('additional_cost_reason') === AdditionalCostReason::Other->value
                        && (float) $this->input('additional_cost', 0) > 0
                ),
                'nullable',
                'string',
                'max:500',
            ],

            // Who is making it. Changeable while the order is open — the vendor a job was sent
            // to is exactly the kind of thing that turns out to be the wrong one on the day —
            // and re-snapshotted with its name when it moves; see `UpdateOrder`.
            'vendor_id' => ['nullable', 'integer', Rule::exists('vendors', 'id')->withoutTrashed()],

            'tracking_number' => ['nullable', 'string', 'max:100'],

            // The yes to other orders of the bundle moving from «استلام مكتب» to «إعادة إرسال»
            // with this address. Asked only when one would; see BundleResendNeedsConfirmation.
            'confirm_bundle_resend' => ['sometimes', 'boolean'],

            // «مستعجلة». `sometimes`, not `nullable`: on an edit the key being absent means
            // «اتركها كما هي», and a null arriving in its place would be a third state nothing
            // downstream has a meaning for. See `OrderData::$isUrgent`.
            'is_urgent' => ['sometimes', 'boolean'],

            // Optional here: omit to leave the lines untouched, send to edit the set. A line that
            // comes back with its `id` is kept and edited in place; one without is added; an
            // existing id left out is removed — see `SyncOrderItems`. Whether an id belongs to
            // this order is the action's question, not a rule here: it needs the order.
            'items' => ['sometimes', 'array', 'min:1', 'max:100'],
            'items.*.id' => ['nullable', 'integer', 'distinct'],
            'items.*.product_id' => ['required', 'integer', Rule::exists('products', 'id')->withoutTrashed()],
            'items.*.product_variant_id' => ['required', 'integer', Rule::exists('product_variants', 'id')->withoutTrashed()],
            'items.*.quantity' => ['required', 'numeric', 'min:0.001', 'max:999999999'],
            'items.*.unit_price' => ['nullable', 'numeric', 'min:0', 'max:9999999.999'],

            // On a kept line, a new figure for what the vendor charges; absent leaves it alone.
            // See StoreOrderRequest for why it is refused rather than dropped.
            'items.*.unit_cost' => [
                Rule::prohibitedIf(fn (): bool => $this->user()?->can(PermissionName::ViewProductCost->value) !== true),
                'nullable', 'numeric', 'min:0', 'max:9999999.999',
            ],
            'items.*.notes' => ['nullable', 'string', 'max:500'],
            'items.*.sort_order' => ['sometimes', 'integer', 'min:0', 'max:65535'],

            // **Only after the stock has left**, and only for a line stocked in another unit than
            // it is sold in that is added or changes quantity: the shelf's figure, which
            // «جاهزة للطباعة» asked for the first time. Whether it is needed is the action's
            // question — it depends on the line and the order, not on the request.
            'items.*.warehouse_quantity' => ['nullable', 'numeric', 'gt:0', 'decimal:0,3', 'max:999999999'],

            // **The removed full edit's fields, refused rather than dropped — for one release.**
            // Staff app 1.20.0 and 1.20.1 send them on every save from a holder of
            // `orders.edit_fully`; dropped silently, a typed price would read as saved. The
            // refusal tells the person to update the app. Remove these once no 1.20.x is left.
            'delivery_price' => ['prohibited'],
            'delivery_cost' => ['prohibited'],
            'shipping_company_id' => ['prohibited'],
            'courier_name' => ['prohibited'],
            'courier_phone' => ['prohibited'],
            'deposit_expected_amount' => ['prohibited'],
            'placed_at' => ['prohibited'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        $update = 'حدّث التطبيق: هذه الحقول لم تعد تُعدَّل من هنا';

        return [
            ...parent::messages(),
            'delivery_price.prohibited' => $update,
            'delivery_cost.prohibited' => $update,
            'shipping_company_id.prohibited' => $update,
            'courier_name.prohibited' => $update,
            'courier_phone.prohibited' => $update,
            'deposit_expected_amount.prohibited' => $update,
            'placed_at.prohibited' => $update,
        ];
    }
}
