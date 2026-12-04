<?php

declare(strict_types=1);

namespace Tests\Feature\InstantPrices;

use App\Domain\Customer\Models\Customer;
use App\Domain\Order\Models\Order;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Tests\Support\SellsAtTheCounter;
use Tests\Support\WatchesInstantPrices;
use Tests\TestCase;

/**
 * The price an instant order is taken or edited at must be the one the employee was shown
 * (INSTANT-PRICES-HANDOVER.md §4.7; spec §9, tests 18 and 19).
 */
class InstantOrderPriceCheckTest extends TestCase
{
    use RefreshDatabase;
    use SellsAtTheCounter;
    use WatchesInstantPrices;

    protected function setUp(): void
    {
        parent::setUp();

        $this->registerPermissions();
        $this->travelTo(Carbon::parse('2026-11-01 09:00:00'));
    }

    /**
     * @param  list<array{0: mixed, 1: mixed, 2: string|int, 3?: string}>  $lines  product, size, quantity, expected price
     * @return array<string, mixed>
     */
    private function priced(mixed $branch, array $lines): array
    {
        $body = $this->sale($branch, array_map(fn (array $line): array => [$line[0], $line[1], $line[2]], $lines));

        foreach ($lines as $index => $line) {
            if (isset($line[3])) {
                $body['items'][$index]['expected_unit_price'] = $line[3];
            }
        }

        return $body;
    }

    // ── Taking an order ──────────────────────────────────────────────────────────

    public function test_an_order_at_the_price_shown_is_taken(): void
    {
        // Arrange
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags();
        $this->stockUp($branch->default_warehouse_id, $sizes[0], '50');
        $employee = $this->branchEmployee($branch);

        // Act
        $response = $this->withHeaders($this->headersFor($employee))
            ->postJson('/api/v1/instant-orders', $this->priced($branch, [[$product, $sizes[0], 10, '36']]));

        // Assert
        $response->assertCreated()->assertJsonPath('data.items.0.unit_price', '36.000');
    }

    public function test_a_price_changed_while_the_form_was_open_refuses_the_order_and_writes_nothing(): void
    {
        // Arrange — spec §9: the form was opened at 32, the price is 36 when it is sent.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $this->stockUp($branch->default_warehouse_id, $sizes[0], '50');
        $this->stockUp($branch->default_warehouse_id, $sizes[1], '50');
        $employee = $this->branchEmployee($branch);
        $this->reprice($sizes[0], '36.000');

        // Act
        $response = $this->withHeaders($this->headersFor($employee))->postJson('/api/v1/instant-orders', $this->priced($branch, [
            [$product, $sizes[0], 10, '32.000'],
            [$product, $sizes[1], '2.5', '32.000'],
        ]));

        // Assert
        $response->assertStatus(409)
            ->assertJsonPath('status', false)
            ->assertJsonPath('message', 'تغيّر السعر أثناء إنشاء الطلب')
            ->assertJsonPath('data.subtotal', '440.00')
            ->assertJsonPath('data.lines.0.index', 0)
            ->assertJsonPath('data.lines.0.product_id', $product->id)
            ->assertJsonPath('data.lines.0.product_variant_id', $sizes[0]->id)
            ->assertJsonPath('data.lines.0.product_name', 'أكياس شحن سادة')
            ->assertJsonPath('data.lines.0.size_label', 'صغير')
            ->assertJsonPath('data.lines.0.quantity', '10.000')
            ->assertJsonPath('data.lines.0.expected_unit_price', '32.000')
            ->assertJsonPath('data.lines.0.unit_price', '36.000')
            ->assertJsonPath('data.lines.0.line_total', '360.00')
            ->assertJsonPath('data.lines.0.changed', true)
            ->assertJsonPath('data.lines.1.unit_price', '32.000')
            ->assertJsonPath('data.lines.1.line_total', '80.00')
            ->assertJsonPath('data.lines.1.changed', false);
        $this->assertSame(0, Order::query()->count());
        $this->assertSame(0, Customer::query()->count());
        $this->assertSame('50.000', $this->shelf((int) $branch->default_warehouse_id, $sizes[0]));
    }

    public function test_sending_again_with_the_new_price_takes_the_order(): void
    {
        // Arrange — «اعتماد السعر الجديد».
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $this->stockUp($branch->default_warehouse_id, $sizes[0], '50');
        $employee = $this->branchEmployee($branch);
        $this->reprice($sizes[0], '36.000');
        $refused = $this->withHeaders($this->headersFor($employee))
            ->postJson('/api/v1/instant-orders', $this->priced($branch, [[$product, $sizes[0], 10, '32.000']]));
        $refused->assertStatus(409);

        // Act
        $response = $this->withHeaders($this->headersFor($employee))->postJson(
            '/api/v1/instant-orders',
            $this->priced($branch, [[$product, $sizes[0], 10, $refused->json('data.lines.0.unit_price')]]),
        );

        // Assert
        $response->assertCreated()->assertJsonPath('data.items.0.unit_price', '36.000');
    }

    public function test_an_older_app_that_sends_no_price_is_still_served(): void
    {
        // Arrange
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags();
        $this->stockUp($branch->default_warehouse_id, $sizes[0], '50');
        $employee = $this->branchEmployee($branch);

        // Act
        $response = $this->withHeaders($this->headersFor($employee))
            ->postJson('/api/v1/instant-orders', $this->priced($branch, [[$product, $sizes[0], 10]]));

        // Assert
        $response->assertCreated();
    }

    public function test_the_expected_price_must_be_a_number(): void
    {
        // Arrange
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags();
        $employee = $this->branchEmployee($branch);

        // Act
        $response = $this->withHeaders($this->headersFor($employee))
            ->postJson('/api/v1/instant-orders', $this->priced($branch, [[$product, $sizes[0], 10, 'ستة']]));

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('items.0.expected_unit_price');
    }

    // ── Editing an order ─────────────────────────────────────────────────────────

    public function test_an_edit_that_reprices_a_line_at_a_stale_price_is_refused_and_changes_nothing(): void
    {
        // Arrange — the quantity moved, so the line would be priced again at today's 36.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $this->stockUp($branch->default_warehouse_id, $sizes[0], '50');
        $employee = $this->branchEmployee($branch);
        $order = $this->takeInstantOrder($branch, $employee, $product, $sizes[0], 10);
        $line = $order->items()->sole();
        $this->reprice($sizes[0], '36.000');

        // Act
        $response = $this->withHeaders($this->headersFor($employee))->putJson("/api/v1/instant-orders/{$order->id}", [
            'items' => [[
                'id' => $line->id,
                'product_id' => $product->id,
                'product_variant_id' => $sizes[0]->id,
                'quantity' => 12,
                'expected_unit_price' => '32.000',
            ]],
        ]);

        // Assert
        $response->assertStatus(409)
            ->assertJsonPath('data.lines.0.unit_price', '36.000')
            ->assertJsonPath('data.lines.0.line_total', '432.00')
            ->assertJsonPath('data.subtotal', '432.00');
        $this->assertSame('10.000', (string) $line->refresh()->quantity);
        $this->assertSame('32.000', (string) $line->unit_price);
        $this->assertSame('320.00', (string) $order->refresh()->grand_total);
        $this->assertSame('40.000', $this->shelf((int) $branch->default_warehouse_id, $sizes[0]));
    }

    public function test_an_edit_that_leaves_a_lines_quantity_alone_keeps_its_price(): void
    {
        // Arrange — spec test 19: an order already taken keeps the price it was taken at.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $this->stockUp($branch->default_warehouse_id, $sizes[0], '50');
        $employee = $this->branchEmployee($branch);
        $order = $this->takeInstantOrder($branch, $employee, $product, $sizes[0], 10);
        $line = $order->items()->sole();
        $this->reprice($sizes[0], '36.000');
        $this->board($employee)->assertOk();

        // Act
        $response = $this->withHeaders($this->headersFor($employee))->putJson("/api/v1/instant-orders/{$order->id}", [
            'items' => [[
                'id' => $line->id,
                'product_id' => $product->id,
                'product_variant_id' => $sizes[0]->id,
                'quantity' => 10,
                'expected_unit_price' => '32.000',
            ]],
            'notes' => 'ملاحظة',
        ]);

        // Assert
        $response->assertOk();
        $this->assertSame('32.000', (string) $line->refresh()->unit_price);
        $this->assertSame('320.00', (string) $order->refresh()->grand_total);
    }

    public function test_a_new_line_at_a_stale_price_is_refused(): void
    {
        // Arrange
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $this->stockUp($branch->default_warehouse_id, $sizes[0], '50');
        $this->stockUp($branch->default_warehouse_id, $sizes[1], '50');
        $employee = $this->branchEmployee($branch);
        $order = $this->takeInstantOrder($branch, $employee, $product, $sizes[0], 10);
        $line = $order->items()->sole();
        $this->reprice($sizes[1], '36.000');

        // Act
        $response = $this->withHeaders($this->headersFor($employee))->putJson("/api/v1/instant-orders/{$order->id}", [
            'items' => [
                ['id' => $line->id, 'product_id' => $product->id, 'product_variant_id' => $sizes[0]->id, 'quantity' => 10, 'expected_unit_price' => '32.000'],
                ['product_id' => $product->id, 'product_variant_id' => $sizes[1]->id, 'quantity' => 5, 'expected_unit_price' => '32.000'],
            ],
        ]);

        // Assert
        $response->assertStatus(409)
            ->assertJsonPath('data.lines.0.changed', false)
            ->assertJsonPath('data.lines.0.unit_price', '32.000')
            ->assertJsonPath('data.lines.1.index', 1)
            ->assertJsonPath('data.lines.1.changed', true)
            ->assertJsonPath('data.lines.1.unit_price', '36.000')
            ->assertJsonPath('data.subtotal', '500.00');
        $this->assertSame(1, $order->items()->count());
        $this->assertSame('50.000', $this->shelf((int) $branch->default_warehouse_id, $sizes[1]));
    }
}
