<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\Order;

use App\Domain\Carrier\CarrierService;
use App\Domain\Order\DTOs\LineManagement;
use App\Domain\Order\DTOs\OrderLineChange;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Support\ManageLineFields;
use Closure;
use Illuminate\Foundation\Http\FormRequest;

/**
 * "Manage order lines": the boxes that changed, keyed by line id —
 * `{"lines": {"12": {"quantity": "250"}, "14": {"stock_quantity": "9.5"}}}`.
 *
 * **Its rules are the description's.** {@see ManageLineFields} built the `manage_lines` the app
 * drew; this asks it again and turns every field into its rule — a locked box is `prohibited`
 * with its reason, a weight that goes with a moved quantity is `required_with` it — so the form
 * cannot offer what the endpoint refuses. Errors come back under the field's own key,
 * `lines.12.quantity`, which is the key the app drew the box under.
 *
 * No price travels: it follows the quantity on the server. Whether the order is open at all is
 * asked by the action on the locked row; the grant is on the route.
 */
class ManageOrderLinesRequest extends FormRequest
{
    /** The two boxes a line has. Anything else under a line is refused, not dropped. */
    private const BOXES = ['quantity', 'stock_quantity'];

    private ?LineManagement $management = null;

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        $rules = [
            'lines' => ['required', 'array', 'min:1', function (string $attribute, mixed $value, Closure $fail): void {
                // The whole form is shut — said once, with the reason the screen drew.
                if (! $this->management()->available) {
                    $fail((string) $this->management()->reason);

                    return;
                }

                $lineIds = array_map(fn ($line): int => $line->id, $this->management()->lines);

                foreach ((array) $value as $id => $boxes) {
                    // The id as the description wrote it: «012» or «12.0» would read as line 12
                    // here and be refused, or worse ignored, further on.
                    if (preg_match('/^[1-9]\d*$/', (string) $id) !== 1 || ! in_array((int) $id, $lineIds, true)) {
                        $fail("البند رقم {$id} ليس من بنود هذه الطلبية — أعد فتح الطلبية");

                        return;
                    }

                    $extra = array_diff(array_keys((array) $boxes), self::BOXES);

                    if ($extra !== []) {
                        $fail('لا يُرسل هنا إلا الكمية والكمية من المخزن: '.implode('، ', $extra));

                        return;
                    }
                }
            }],
            'lines.*' => ['array'],

            // The `manage_lines.version` the screen was drawn from. A save built on a screen
            // that is no longer the order is refused by the action — see LineManagement::version().
            'version' => ['required', 'string', 'size:40'],
        ];

        foreach ($this->management()->fields() as $field) {
            $rules += $field->rules(bag: null);
        }

        return $rules;
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        $messages = [
            'lines.required' => 'لم يتغيّر شيء في البنود',
            'version.required' => 'أعد فتح الشاشة: هذه النسخة من التطبيق لا ترسل نسخة الطلبية',
        ];

        foreach ($this->management()->fields() as $field) {
            $messages += $field->messages(bag: null);
        }

        return $messages;
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        $attributes = [];

        foreach ($this->management()->fields() as $field) {
            $attributes[$field->key] = $field->label;
        }

        return $attributes;
    }

    /** The `manage_lines.version` the screen was drawn from. */
    public function version(): string
    {
        return (string) $this->validated('version');
    }

    /**
     * @return list<OrderLineChange>
     */
    public function changes(): array
    {
        /** @var array<int|string, array<string, mixed>> $lines */
        $lines = (array) $this->validated('lines');

        $changes = [];

        foreach ($lines as $id => $boxes) {
            $quantity = $boxes['quantity'] ?? null;
            $stockQuantity = $boxes['stock_quantity'] ?? null;

            if ($quantity === null && $stockQuantity === null) {
                continue;
            }

            $changes[] = new OrderLineChange(
                itemId: (int) $id,
                quantity: $quantity === null ? null : (string) $quantity,
                stockQuantity: $stockQuantity === null ? null : (string) $stockQuantity,
            );
        }

        return $changes;
    }

    /**
     * The same description the resource sent, built once per request.
     */
    private function management(): LineManagement
    {
        if ($this->management !== null) {
            return $this->management;
        }

        $order = $this->route('order');

        if (! $order instanceof Order) {
            return $this->management = new LineManagement(false, null, [], []);
        }

        return $this->management = ManageLineFields::for(
            $order,
            app(CarrierService::class)->openParcelFor($order) !== null,
        );
    }
}
