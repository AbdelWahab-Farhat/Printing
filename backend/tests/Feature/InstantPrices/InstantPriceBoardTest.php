<?php

declare(strict_types=1);

namespace Tests\Feature\InstantPrices;

use App\Domain\Catalog\Enums\PricingUnit;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Models\InstantPriceRevision;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Tests\Support\SellsAtTheCounter;
use Tests\Support\WatchesInstantPrices;
use Tests\TestCase;

/**
 * `GET instant-sale/prices` — the home screen's instant-sale prices for one employee
 * (INSTANT-PRICES-HANDOVER.md §4.5; spec §4, §5, §7, §12).
 */
class InstantPriceBoardTest extends TestCase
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

    // ── What the card shows ──────────────────────────────────────────────────────

    public function test_one_uniform_price_with_its_sizes_in_order(): void
    {
        // Arrange — spec test 01.
        $branch = $this->counterBranch();
        [$product] = $this->shippingBags();
        $employee = $this->branchEmployee($branch);

        // Act
        $response = $this->board($employee);

        // Assert
        $response->assertOk()->assertJsonPath('status', true)->assertJsonCount(1, 'data');
        $card = $this->card($response, $product);
        $this->assertSame('أكياس شحن سادة', $card['name']);
        $this->assertSame('kilogram', $card['unit']);
        $this->assertSame('سعر الكيلو', $card['unit_label']);
        $this->assertSame(['min' => '36.000', 'max' => '36.000'], $card['price']);
        $this->assertNull($card['previous']);
        $this->assertNull($card['alert']);
        $this->assertFalse($card['needs_acknowledgement']);
        $this->assertFalse($card['is_new']);
        $this->assertSame(['صغير', 'متوسط', 'كبير', 'إكسترا'], array_column($card['sizes'], 'label'));
        $this->assertSame([25, 35], [$card['sizes'][0]['width_cm'], $card['sizes'][0]['height_cm']]);
        $this->assertSame('36.000', $card['sizes'][3]['price']);
        $this->assertFalse($card['sizes'][0]['tiered']);
        $this->assertNull($card['sizes'][0]['previous_price']);
        $this->assertFalse($card['sizes'][0]['is_new']);
        $this->assertSame(InstantPriceRevision::query()->sole()->getKey(), $card['revision_id']);
    }

    public function test_a_product_sold_by_the_piece_says_so(): void
    {
        // Arrange
        $branch = $this->counterBranch();
        [$product] = $this->shippingBags(unit: PricingUnit::Piece);
        $employee = $this->branchEmployee($branch);

        // Act
        $response = $this->board($employee);

        // Assert
        $response->assertOk();
        $this->assertSame('سعر القطعة', $this->card($response, $product)['unit_label']);
    }

    public function test_a_size_with_quantity_breaks_shows_its_first_tier(): void
    {
        // Arrange — owner's decision 2: the lowest tier, with «يبدأ من» when there are more.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['40.000', '36.000', '36.000', '36.000']);
        $sizes[0]->priceTiers()->create(['min_quantity' => 50, 'unit_price' => '35.000']);
        $employee = $this->branchEmployee($branch);

        // Act
        $response = $this->board($employee);

        // Assert
        $response->assertOk();
        $card = $this->card($response, $product);
        $this->assertSame('40.000', $card['sizes'][0]['price']);
        $this->assertTrue($card['sizes'][0]['tiered']);
        $this->assertFalse($card['sizes'][1]['tiered']);
        $this->assertSame(['min' => '36.000', 'max' => '40.000'], $card['price']);
    }

    public function test_every_eligible_product_is_listed_and_nothing_else(): void
    {
        // Arrange — spec test 06, and §10: the list never widens to ineligible products.
        $branch = $this->counterBranch();
        [$bags] = $this->shippingBags();
        [$inner] = $this->shippingBags(['45.000', '45.000', '45.000', '45.000'], 'أكياس يد داخلية');
        [$off] = $this->shippingBags(name: 'أكياس موقوفة');
        $off->forceFill(['is_instant_sale' => false])->save();
        $employee = $this->branchEmployee($branch);

        // Act
        $response = $this->board($employee);

        // Assert
        $response->assertOk()->assertJsonCount(2, 'data');
        $this->assertEqualsCanonicalizing([$bags->id, $inner->id], array_column($response->json('data'), 'id'));
    }

    // ── A change, and who sees it ────────────────────────────────────────────────

    public function test_a_uniform_change_strikes_the_old_price_for_an_employee_hired_before_it(): void
    {
        // Arrange — spec test 02: 32 → 36 on every size.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $employee = $this->branchEmployee($branch);
        $this->travel(1)->days();
        $this->repriceAll($sizes, '36.000');

        // Act
        $response = $this->board($employee);

        // Assert
        $response->assertOk();
        $card = $this->card($response, $product);
        $this->assertSame(['min' => '36.000', 'max' => '36.000'], $card['price']);
        $this->assertSame(['min' => '32.000', 'max' => '32.000'], $card['previous']);
        $this->assertSame('تم تحديث السعر', $card['alert']);
        $this->assertTrue($card['needs_acknowledgement']);
        $this->assertSame('32.000', $card['sizes'][0]['previous_price']);
    }

    public function test_an_employee_hired_after_the_change_starts_from_the_current_price(): void
    {
        // Arrange — owner's decision 3.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $this->travel(1)->days();
        $this->repriceAll($sizes, '36.000');
        $this->travel(1)->days();
        $newcomer = $this->branchEmployee($branch);

        // Act
        $response = $this->board($newcomer);

        // Assert
        $response->assertOk();
        $card = $this->card($response, $product);
        $this->assertNull($card['previous']);
        $this->assertNull($card['alert']);
        $this->assertFalse($card['needs_acknowledgement']);
    }

    public function test_acknowledging_clears_the_change_for_that_employee_only_and_survives_a_new_device(): void
    {
        // Arrange — spec tests 03, 04, 05.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $reader = $this->branchEmployee($branch);
        $other = $this->branchEmployee($branch);
        $this->travel(1)->days();
        $this->repriceAll($sizes, '36.000');
        $revisionId = $this->card($this->board($reader), $product)['revision_id'];
        $this->acknowledge($reader, $product, $revisionId)->assertOk();

        // Act — a fresh token stands for a reopened app or another phone.
        $this->app->get('auth')->forgetGuards();
        $readerBoard = $this->board($reader);
        $otherBoard = $this->board($other);

        // Assert
        $readerCard = $this->card($readerBoard, $product);
        $this->assertNull($readerCard['previous']);
        $this->assertNull($readerCard['alert']);
        $this->assertFalse($readerCard['needs_acknowledgement']);
        $this->assertSame(['min' => '36.000', 'max' => '36.000'], $readerCard['price']);
        $otherCard = $this->card($otherBoard, $product);
        $this->assertSame('تم تحديث السعر', $otherCard['alert']);
        $this->assertTrue($otherCard['needs_acknowledgement']);
    }

    public function test_one_size_changing_strikes_only_that_size(): void
    {
        // Arrange — spec §5.2, test 08: إكسترا 36 → 40.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags();
        $employee = $this->branchEmployee($branch);
        $this->travel(1)->days();
        $this->reprice($sizes[3], '40.000');

        // Act
        $response = $this->board($employee);

        // Assert
        $card = $this->card($response, $product);
        $this->assertSame(['min' => '36.000', 'max' => '40.000'], $card['price']);
        $this->assertSame('تم تحديث سعر مقاس واحد', $card['alert']);
        $this->assertSame([null, null, null, '36.000'], array_column($card['sizes'], 'previous_price'));
        $this->assertSame('40.000', $card['sizes'][3]['price']);
    }

    public function test_several_sizes_changing_up_and_down_are_counted(): void
    {
        // Arrange — spec §5.3, tests 09 and 10: صغير 36 → 34, كبير 36 → 38, إكسترا 40 → 42.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['36.000', '36.000', '36.000', '40.000']);
        $employee = $this->branchEmployee($branch);
        $this->travel(1)->days();
        $this->reprice($sizes[0], '34.000');
        $this->reprice($sizes[2], '38.000');
        $this->reprice($sizes[3], '42.000');

        // Act
        $response = $this->board($employee);

        // Assert
        $card = $this->card($response, $product);
        $this->assertSame(['min' => '34.000', 'max' => '42.000'], $card['price']);
        $this->assertSame('تم تحديث أسعار 3 مقاسات', $card['alert']);
        $this->assertSame(['36.000', null, '36.000', '40.000'], array_column($card['sizes'], 'previous_price'));
    }

    public function test_two_sizes_changing_use_the_dual(): void
    {
        // Arrange
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags();
        $employee = $this->branchEmployee($branch);
        $this->travel(1)->days();
        $this->reprice($sizes[0], '30.000');
        $this->reprice($sizes[1], '31.000');

        // Act
        $response = $this->board($employee);

        // Assert
        $this->assertSame('تم تحديث أسعار مقاسين', $this->card($response, $product)['alert']);
    }

    public function test_different_prices_becoming_one_say_they_were_unified(): void
    {
        // Arrange — spec §4.5, test 11: 36–42 → 36.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['36.000', '38.000', '40.000', '42.000']);
        $employee = $this->branchEmployee($branch);
        $this->travel(1)->days();
        $this->repriceAll($sizes, '36.000');

        // Act
        $response = $this->board($employee);

        // Assert
        $card = $this->card($response, $product);
        $this->assertSame('تم توحيد أسعار المقاسات', $card['alert']);
        $this->assertSame(['min' => '36.000', 'max' => '36.000'], $card['price']);
        $this->assertSame(['min' => '36.000', 'max' => '42.000'], $card['previous']);
        $this->assertSame([null, '38.000', '40.000', '42.000'], array_column($card['sizes'], 'previous_price'));
    }

    public function test_several_changes_before_reading_compare_with_what_was_last_seen(): void
    {
        // Arrange — spec §5.4, test 12: seen 32, then 34, then 36.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $employee = $this->branchEmployee($branch);
        $watcher = $this->branchEmployee($branch);
        $this->travel(1)->days();
        $this->repriceAll($sizes, '34.000');
        $this->board($watcher)->assertOk();
        $this->travel(1)->days();
        $this->repriceAll($sizes, '36.000');

        // Act
        $response = $this->board($employee);

        // Assert — every step is kept in the history.
        $card = $this->card($response, $product);
        $this->assertSame(['min' => '32.000', 'max' => '32.000'], $card['previous']);
        $this->assertSame(['min' => '36.000', 'max' => '36.000'], $card['price']);
        $this->assertSame(3, InstantPriceRevision::query()->where('product_id', $product->id)->count());
    }

    public function test_a_price_back_to_what_was_seen_strikes_nothing(): void
    {
        // Arrange — spec §5.4: 32, then 36, then back to 32 before reading.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $employee = $this->branchEmployee($branch);
        $this->travel(1)->days();
        $this->repriceAll($sizes, '36.000');
        $this->board($employee)->assertOk();
        $this->travel(1)->days();
        $this->repriceAll($sizes, '32.000');

        // Act
        $response = $this->board($employee);

        // Assert
        $card = $this->card($response, $product);
        $this->assertNull($card['previous']);
        $this->assertNull($card['alert']);
        $this->assertFalse($card['needs_acknowledgement']);
    }

    public function test_a_change_on_one_product_leaves_the_other_alone(): void
    {
        // Arrange — spec §5.5.
        $branch = $this->counterBranch();
        [$bags, $bagSizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        [$inner, $innerSizes] = $this->shippingBags(['45.000', '45.000', '45.000', '45.000'], 'أكياس يد داخلية');
        $employee = $this->branchEmployee($branch);
        $this->travel(1)->days();
        $this->repriceAll($bagSizes, '36.000');
        $this->repriceAll($innerSizes, '48.000');
        $board = $this->board($employee);
        $this->acknowledge($employee, $bags, $this->card($board, $bags)['revision_id'])->assertOk();

        // Act
        $response = $this->board($employee);

        // Assert
        $this->assertNull($this->card($response, $bags)['alert']);
        $this->assertSame('تم تحديث السعر', $this->card($response, $inner)['alert']);
        $this->assertTrue($this->card($response, $inner)['needs_acknowledgement']);
    }

    // ── Products and sizes coming and going ──────────────────────────────────────

    public function test_a_product_switched_on_later_is_marked_new(): void
    {
        // Arrange — spec §7.1, test 13.
        $branch = $this->counterBranch();
        $this->shippingBags();
        $employee = $this->branchEmployee($branch);
        $this->board($employee)->assertOk();
        $this->travel(1)->days();
        [$inner] = $this->shippingBags(['45.000', '45.000', '45.000', '45.000'], 'أكياس يد داخلية');

        // Act
        $response = $this->board($employee);

        // Assert
        $card = $this->card($response, $inner);
        $this->assertTrue($card['is_new']);
        $this->assertTrue($card['needs_acknowledgement']);
        $this->assertNull($card['previous']);
        $this->assertNull($card['alert']);
        $this->assertFalse($card['sizes'][0]['is_new']);
        $this->assertFalse(InstantPriceRevision::query()->where('product_id', $inner->id)->sole()->is_initial);
    }

    public function test_a_size_added_later_is_marked_new(): void
    {
        // Arrange — spec §7.2: جامبو 60×70.
        $branch = $this->counterBranch();
        [$product] = $this->shippingBags();
        $employee = $this->branchEmployee($branch);
        $this->board($employee)->assertOk();
        $this->travel(1)->days();
        $this->sizeOf($product, 'جامبو', 60, 70, '36.000', 4);

        // Act
        $response = $this->board($employee);

        // Assert
        $card = $this->card($response, $product);
        $this->assertFalse($card['is_new']);
        $this->assertCount(5, $card['sizes']);
        $this->assertSame('جامبو', $card['sizes'][4]['label']);
        $this->assertTrue($card['sizes'][4]['is_new']);
        $this->assertFalse($card['sizes'][0]['is_new']);
        $this->assertNull($card['alert']);
        $this->assertTrue($card['needs_acknowledgement']);
    }

    public function test_a_stopped_size_disappears(): void
    {
        // Arrange — spec §7.3, test 14.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags();
        $employee = $this->branchEmployee($branch);
        $sizes[3]->forceFill(['is_active' => false])->save();

        // Act
        $response = $this->board($employee);

        // Assert
        $this->assertSame(['صغير', 'متوسط', 'كبير'], array_column($this->card($response, $product)['sizes'], 'label'));
    }

    public function test_a_size_out_of_stock_keeps_its_price(): void
    {
        // Arrange — spec §7.4, test 15.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags();
        $this->stockUp($branch->default_warehouse_id, $sizes[0], '120.5');
        $employee = $this->branchEmployee($branch);

        // Act
        $response = $this->board($employee);

        // Assert
        $response->assertOk()
            ->assertJsonPath('meta.branch.id', $branch->id)
            ->assertJsonPath('meta.warehouse.id', $branch->default_warehouse_id);
        $card = $this->card($response, $product);
        $this->assertSame('120.500', $card['sizes'][0]['available_quantity']);
        $this->assertTrue($card['sizes'][0]['is_available']);
        $this->assertSame('0.000', $card['sizes'][1]['available_quantity']);
        $this->assertFalse($card['sizes'][1]['is_available']);
        $this->assertSame('36.000', $card['sizes'][1]['price']);
    }

    // ── The branch ───────────────────────────────────────────────────────────────

    public function test_availability_comes_from_the_branch_asked_for(): void
    {
        // Arrange — owner's decision 4: the first selling branch unless another is named.
        $first = $this->counterBranch(name: 'أ فرع');
        $second = $this->counterBranch(name: 'ب فرع');
        [$product, $sizes] = $this->shippingBags();
        $this->stockUp($second->default_warehouse_id, $sizes[0], '7');
        $employee = $this->branchEmployee($first, $second);

        // Act
        $byDefault = $this->board($employee);
        $named = $this->board($employee, ['branch_id' => $second->id]);

        // Assert
        $byDefault->assertOk()->assertJsonPath('meta.branch.id', $first->id);
        $this->assertFalse($this->card($byDefault, $product)['sizes'][0]['is_available']);
        $named->assertOk()->assertJsonPath('meta.branch.id', $second->id);
        $this->assertSame('7.000', $this->card($named, $product)['sizes'][0]['available_quantity']);
    }

    public function test_without_a_selling_branch_prices_show_and_availability_is_unknown(): void
    {
        // Arrange
        [$product] = $this->shippingBags();
        $employee = $this->branchEmployee();

        // Act
        $response = $this->board($employee);

        // Assert
        $response->assertOk()->assertJsonPath('meta.branch', null)->assertJsonPath('meta.warehouse', null);
        $card = $this->card($response, $product);
        $this->assertSame('36.000', $card['sizes'][0]['price']);
        $this->assertNull($card['sizes'][0]['available_quantity']);
        $this->assertNull($card['sizes'][0]['is_available']);
    }

    public function test_a_branch_that_is_not_the_employees_is_refused(): void
    {
        // Arrange
        $mine = $this->counterBranch(name: 'أ فرع');
        $theirs = $this->counterBranch(name: 'ب فرع');
        $this->shippingBags();
        $employee = $this->branchEmployee($mine);

        // Act
        $response = $this->board($employee, ['branch_id' => $theirs->id]);

        // Assert
        $response->assertUnprocessable()
            ->assertJsonPath('status', false)
            ->assertJsonValidationErrors('branch_id');
    }

    public function test_an_empty_board_is_an_empty_list(): void
    {
        // Arrange — spec test 26.
        $employee = $this->branchEmployee($this->counterBranch());

        // Act
        $response = $this->board($employee);

        // Assert
        $response->assertOk()->assertJsonPath('status', true)->assertJsonCount(0, 'data');
    }

    // ── Access ───────────────────────────────────────────────────────────────────

    public function test_a_guest_is_refused(): void
    {
        // Act
        $response = $this->getJson('/api/v1/instant-sale/prices');

        // Assert
        $response->assertUnauthorized();
    }

    public function test_someone_who_cannot_sell_instantly_is_refused(): void
    {
        // Arrange
        $user = User::factory()->create();

        // Act
        $response = $this->board($user);

        // Assert
        $response->assertForbidden();
    }

    public function test_a_branch_employee_cannot_change_a_price(): void
    {
        // Arrange — spec §10, test 20.
        [$product] = $this->shippingBags();
        $employee = $this->branchEmployee($this->counterBranch());

        // Act
        $response = $this->withHeaders($this->headersFor($employee))
            ->putJson("/api/v1/products/{$product->id}", ['name' => $product->name]);

        // Assert
        $response->assertForbidden();
        $this->assertSame('36.000', (string) $product->variants()->first()?->priceTiers()->first()?->unit_price);
    }
}
