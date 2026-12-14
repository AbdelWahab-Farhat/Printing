<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\OrderBundle;

use App\Application\Api\V1\Requests\Order\StoreOrderRequest;
use App\Domain\Customer\Support\PrintColors;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Order\Enums\AdditionalCostReason;
use App\Domain\Order\Enums\DeliveryPayer;
use App\Domain\Order\Enums\DesignSource;
use Closure;
use Illuminate\Contracts\Validation\Validator;
use Illuminate\Validation\Rule;

/**
 * Creates a bundle, optionally with its first orders (spec §5).
 *
 * Extends {@see StoreOrderRequest} only for its helpers; every rule is restated under `orders.*.`.
 * `StoreOrderRequest` has no `prepareForValidation` and its `after` hooks do not exist, so nothing
 * of the single-order shape leaks into the nested one.
 */
class StoreOrderBundleRequest extends StoreOrderRequest
{
    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'customer_id' => ['required', 'integer', Rule::exists('customers', 'id')->withoutTrashed()],
            'client_token' => ['nullable', 'string', 'max:64'],
            'customer_shop_id' => ['nullable', 'integer', Rule::exists('customer_shops', 'id')->withoutTrashed()],
            'city_id' => [Rule::requiredIf(fn (): bool => $this->hasOrders()), 'nullable', 'integer', Rule::exists('cities', 'id')->withoutTrashed()],
            'region_id' => ['nullable', 'integer', Rule::exists('regions', 'id')->withoutTrashed()],
            'recipient_name' => ['nullable', 'string', 'max:255'],
            'recipient_phone' => ['nullable', 'string', 'max:20'],
            'address_details' => ['nullable', 'string', 'max:1000'],
            'delivery_paid_by' => ['nullable', Rule::enum(DeliveryPayer::class)],
            // The bundle's own notes; each order has its own under `orders.*.notes`.
            'notes' => ['nullable', 'string', 'max:2000'],

            'orders' => ['nullable', 'array', 'max:20'],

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

    /**
     * Whether the request carries any order, which is what makes the shared city necessary.
     */
    protected function hasOrders(): bool
    {
        $orders = $this->input('orders');

        return is_array($orders) && $orders !== [];
    }

    /**
     * The design ids of the order an attribute such as `orders.2.design_colors.0.design_id`
     * belongs to.
     *
     * @return list<int>
     */
    protected function designIdsOfOrderAt(string $attribute): array
    {
        if (preg_match('/^orders\.(\d+)\./', $attribute, $m) !== 1) {
            return [];
        }

        $ids = $this->input("orders.{$m[1]}.design_ids");

        return is_array($ids)
            ? array_values(array_map(intval(...), array_filter($ids, is_numeric(...))))
            : [];
    }

    /**
     * What a single order requires only conditionally, checked per order so the error names the
     * order: a reason once there is an additional cost, a note once the reason is «other».
     *
     * @return list<Closure(Validator): void>
     */
    public function after(): array
    {
        return [
            function (Validator $validator): void {
                $orders = $this->input('orders');

                if (! is_array($orders)) {
                    return;
                }

                foreach (array_keys($orders) as $index) {
                    $cost = $this->input("orders.{$index}.additional_cost");
                    $reason = $this->input("orders.{$index}.additional_cost_reason");
                    $hasCost = is_numeric($cost) && (float) $cost > 0;

                    if ($hasCost && blank($reason)) {
                        $validator->errors()->add("orders.{$index}.additional_cost_reason", 'سبب التكلفة الإضافية مطلوب');
                    }

                    if ($hasCost && $reason === AdditionalCostReason::Other->value
                        && blank($this->input("orders.{$index}.additional_cost_note"))) {
                        $validator->errors()->add("orders.{$index}.additional_cost_note", 'اكتب سبب التكلفة الإضافية عند اختيار «أخرى»');
                    }
                }
            },
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'customer_id.required' => 'العميل مطلوب',
            'customer_id.exists' => 'العميل غير موجود',
            'city_id.required' => 'مدينة التوصيل مطلوبة',
            'city_id.exists' => 'المدينة غير موجودة',
            'region_id.exists' => 'المنطقة غير موجودة',
            'orders.max' => 'لا تزيد الطلبيات في المجموعة على :max',
            'orders.*.items.required' => 'الطلبية يجب أن تحتوي على منتج واحد على الأقل',
            'orders.*.items.min' => 'الطلبية يجب أن تحتوي على منتج واحد على الأقل',
            'orders.*.items.*.product_id.required' => 'المنتج مطلوب',
            'orders.*.items.*.product_variant_id.required' => 'المقاس مطلوب',
            'orders.*.items.*.quantity.required' => 'الكمية مطلوبة',
            'orders.*.items.*.quantity.min' => 'الكمية يجب أن تكون أكبر من صفر',
            'orders.*.items.*.unit_cost.prohibited' => 'لا تملك صلاحية تحديد تكلفة المورد',
            'orders.*.design_colors.*.print_colors.required' => 'حدّد ألوان الطباعة للتصميم',
            'orders.*.design_colors.*.print_colors.min' => 'حدّد ألوان الطباعة للتصميم',
            'orders.*.design_colors.*.print_colors.max' => 'لا تزيد ألوان الطباعة على :max',
            'orders.*.items.*.unit_cost.min' => 'تكلفة المورد لا يمكن أن تكون سالبة',
            'orders.*.discount.min' => 'الخصم لا يمكن أن يكون سالباً',
            'orders.*.additional_cost.min' => 'التكلفة الإضافية لا يمكن أن تكون سالبة',
            'orders.*.design_fee.min' => 'سعر التصميم لا يمكن أن يكون سالباً',
            'orders.*.design_colors.*.print_colors.*.name.required' => 'اسم اللون مطلوب',
            'orders.*.design_colors.*.print_colors.*.hex.required_without' => 'اختر اللون',
            'orders.*.design_colors.*.print_colors.*.hex.regex' => 'لون العيّنة يجب أن يكون بصيغة #RRGGBB',
            'orders.*.design_ids.*.exists' => 'التصميم غير موجود',
            'orders.*.vendor_id.exists' => 'المورد المحدد غير موجود',
            'orders.*.is_compensation.prohibited' => 'طلبية التعويض لا تدخل في مجموعة',
            'orders.*.compensation_reason.prohibited' => 'طلبية التعويض لا تدخل في مجموعة',
            'orders.*.compensation_note.prohibited' => 'طلبية التعويض لا تدخل في مجموعة',
            'orders.*.compensates_order_id.prohibited' => 'طلبية التعويض لا تدخل في مجموعة',
        ];
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return [
            'customer_id' => 'العميل',
            'customer_shop_id' => 'محل العميل',
            'city_id' => 'المدينة',
            'region_id' => 'المنطقة',
            'recipient_name' => 'اسم المستلم',
            'recipient_phone' => 'هاتف المستلم',
            'address_details' => 'تفاصيل العنوان',
            'delivery_paid_by' => 'من يدفع التوصيل',
            'orders' => 'الطلبيات',
            'orders.*.items' => 'بنود الطلبية',
            'orders.*.notes' => 'ملاحظات الطلبية',
            'orders.*.tracking_number' => 'رقم التتبع',
            'orders.*.items.*.product_id' => 'المنتج',
            'orders.*.items.*.product_variant_id' => 'المقاس',
            'orders.*.items.*.quantity' => 'الكمية',
            'orders.*.items.*.unit_price' => 'سعر الوحدة',
            'orders.*.items.*.unit_cost' => 'تكلفة المورد',
            'orders.*.items.*.notes' => 'ملاحظات البند',
            'orders.*.vendor_id' => 'المورد',
            'orders.*.design_source' => 'مصدر التصميم',
            'orders.*.design_ids' => 'التصاميم',
            'orders.*.design_fee' => 'سعر التصميم',
            'orders.*.discount' => 'الخصم',
            'orders.*.additional_cost' => 'التكلفة الإضافية',
            'orders.*.additional_cost_reason' => 'سبب التكلفة الإضافية',
            'orders.*.additional_cost_note' => 'ملاحظة التكلفة الإضافية',
        ];
    }
}
