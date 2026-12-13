<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Application\Api\V1\Requests\Order\StoreOrderRequest;
use App\Application\Api\V1\Requests\OrderBundle\StoreBundledOrdersRequest;
use App\Application\Api\V1\Requests\OrderBundle\StoreOrderBundleRequest;
use Closure;
use Illuminate\Validation\Rules\In;
use Illuminate\Validation\Rules\RequiredIf;
use Stringable;
use Tests\TestCase;

/**
 * The per-order rules are written out three times (Scramble reads rules statically, so they
 * cannot be built from a shared array). This keeps the copies from drifting apart.
 */
class OrderBundleRulesDriftTest extends TestCase
{
    /** Keys the bundle states once at the top level, or refuses, rather than per order. */
    private const NOT_PER_ORDER = [
        'customer_id', 'customer_shop_id', 'city_id', 'region_id', 'order_bundle_id',
        'recipient_name', 'recipient_phone', 'address_details', 'delivery_paid_by',
        'is_compensation', 'compensation_reason', 'compensation_note', 'compensates_order_id',
    ];

    private const COMPENSATION = ['is_compensation', 'compensation_reason', 'compensation_note', 'compensates_order_id'];

    /** The order keys a bundle states once, for every order, under the same names. */
    private const SHARED = [
        'customer_shop_id', 'city_id', 'region_id', 'recipient_name', 'recipient_phone',
        'address_details', 'delivery_paid_by',
    ];

    /**
     * The per-order rules that differ from a single order's on purpose, and the rule kind that
     * each side drops for it. What is left of the two must still be identical.
     *
     * - `design_colors.*.design_id`: a single order checks against its own top-level
     *   `design_ids` (`Rule::in`); a bundled one against the SAME order's `design_ids`, which only
     *   a closure reading the index can see (plan, Task 4).
     * - `additional_cost_reason` / `_note`: the single order's `Rule::requiredIf` reads top-level
     *   input, so the bundle requests make the same check per index in `after()`.
     *
     * @var array<string, array{single: class-string|string, bundle: class-string|string|null}>
     */
    private const INTENDED = [
        'design_colors.*.design_id' => ['single' => In::class, 'bundle' => 'closure'],
        'additional_cost_reason' => ['single' => RequiredIf::class, 'bundle' => null],
        'additional_cost_note' => ['single' => RequiredIf::class, 'bundle' => null],
    ];

    /**
     * @param  array<string, mixed>  $rules
     * @return array<string, mixed>
     */
    private function perOrder(array $rules): array
    {
        $found = [];

        foreach ($rules as $key => $rule) {
            if (str_starts_with($key, 'orders.*.')) {
                $found[substr($key, strlen('orders.*.'))] = $rule;
            }
        }

        return $found;
    }

    /**
     * Rules reduced to something comparable: strings as written (with any `orders.*.` prefix in
     * a rule's own arguments removed), closures as `closure`, rule objects by class and state.
     *
     * @param  list<string>  $dropping  rule kinds (a class, or `closure`) left out
     * @return list<string>
     */
    private function describe(mixed $rule, array $dropping = []): array
    {
        $described = [];

        foreach ((array) $rule as $r) {
            $kind = $r instanceof Closure ? 'closure' : (is_object($r) ? $r::class : null);

            if ($kind !== null && in_array($kind, $dropping, true)) {
                continue;
            }

            $described[] = match (true) {
                is_string($r) => str_replace('orders.*.', '', $r),
                $r instanceof Closure => 'closure',
                default => $r::class.':'.(string) json_encode($r instanceof Stringable ? (string) $r : $this->stateOf($r)),
            };
        }

        return $described;
    }

    /**
     * A rule object's properties, protected ones included (an `Enum` rule keeps its class in a
     * protected property, and two enum rules must not compare equal just because neither is
     * public).
     *
     * @return array<string, mixed>
     */
    private function stateOf(object $rule): array
    {
        $state = [];

        foreach ((array) $rule as $name => $value) {
            $state[(string) preg_replace('/^\0.+\0/', '', (string) $name)] = $value instanceof Closure ? 'closure' : $value;
        }

        return $state;
    }

    public function test_the_bundle_requests_carry_the_same_per_order_keys_as_a_single_order(): void
    {
        $single = array_keys(array_diff_key(
            (new StoreOrderRequest)->rules(),
            array_flip(self::NOT_PER_ORDER),
        ));
        $bundle = array_keys(array_diff_key(
            $this->perOrder((new StoreOrderBundleRequest)->rules()),
            array_flip(self::COMPENSATION),
        ));

        $this->assertEqualsCanonicalizing($single, $bundle);
    }

    public function test_a_bundled_order_is_validated_exactly_as_a_single_order(): void
    {
        $single = array_diff_key((new StoreOrderRequest)->rules(), array_flip(self::NOT_PER_ORDER));
        $bundle = $this->perOrder((new StoreOrderBundleRequest)->rules());

        foreach ($single as $key => $rule) {
            $intended = self::INTENDED[$key] ?? null;

            $this->assertSame(
                $this->describe($rule, $intended === null ? [] : [$intended['single']]),
                $this->describe($bundle[$key], $intended === null || $intended['bundle'] === null ? [] : [$intended['bundle']]),
                $key,
            );
        }
    }

    public function test_the_shared_keys_are_validated_as_on_a_single_order(): void
    {
        $single = (new StoreOrderRequest)->rules();
        $create = (new StoreOrderBundleRequest)->rules();
        $add = (new StoreBundledOrdersRequest)->rules();

        $this->assertSame($this->describe($single['customer_id']), $this->describe($create['customer_id']));

        foreach (self::SHARED as $key) {
            $this->assertSame($this->describe($single[$key]), $this->describe($add[$key]), "add: {$key}");

            // A bundle may be created empty, so its city is required only with orders (plan,
            // Task 4). Every other shared key reads as on a single order.
            if ($key !== 'city_id') {
                $this->assertSame($this->describe($single[$key]), $this->describe($create[$key]), "create: {$key}");
            }
        }
    }

    public function test_both_bundle_requests_carry_identical_per_order_rules(): void
    {
        $create = $this->perOrder((new StoreOrderBundleRequest)->rules());
        $add = $this->perOrder((new StoreBundledOrdersRequest)->rules());

        $this->assertEqualsCanonicalizing(array_keys($create), array_keys($add));
        foreach ($create as $key => $rule) {
            $this->assertSame($this->describe($rule), $this->describe($add[$key]), $key);
        }
    }

    public function test_the_compensation_keys_are_prohibited_in_both(): void
    {
        foreach ([new StoreOrderBundleRequest, new StoreBundledOrdersRequest] as $request) {
            $rules = $this->perOrder($request->rules());

            foreach (self::COMPENSATION as $key) {
                $this->assertSame(['prohibited'], $rules[$key]);
            }
        }
    }
}
