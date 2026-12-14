<?php

declare(strict_types=1);

namespace Tests\Feature\InstantPrices;

use App\Domain\Identity\Models\User;
use App\Domain\Order\Models\InstantPriceAcknowledgement;
use App\Domain\Order\Models\InstantPriceRevision;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Tests\Support\SellsAtTheCounter;
use Tests\Support\WatchesInstantPrices;
use Tests\TestCase;

/**
 * `POST instant-sale/prices/{product}/acknowledge` — «تم الاطلاع على السعر الجديد»
 * (INSTANT-PRICES-HANDOVER.md §4.6; spec §6, tests 03, 21, 22).
 */
class AcknowledgeInstantPricesTest extends TestCase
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

    public function test_reading_the_new_price_is_recorded_for_the_employee(): void
    {
        // Arrange
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $employee = $this->branchEmployee($branch);
        $this->travel(1)->days();
        $this->repriceAll($sizes, '36.000');
        $revisionId = $this->card($this->board($employee), $product)['revision_id'];

        // Act
        $response = $this->acknowledge($employee, $product, $revisionId);

        // Assert
        $response->assertOk()
            ->assertJsonPath('status', true)
            ->assertJsonPath('data.product_id', $product->id)
            ->assertJsonPath('data.revision_id', $revisionId)
            ->assertJsonPath('data.acknowledged_at', '2026-11-02T09:00:00.000000Z');
        $this->assertDatabaseHas('instant_price_acknowledgements', [
            'user_id' => $employee->id,
            'product_id' => $product->id,
            'instant_price_revision_id' => $revisionId,
        ]);
    }

    public function test_a_second_tap_records_nothing_more(): void
    {
        // Arrange — a double tap, or a retry after a timeout that had in fact succeeded.
        $branch = $this->counterBranch();
        [$product] = $this->shippingBags();
        $employee = $this->branchEmployee($branch);
        $revisionId = $this->card($this->board($employee), $product)['revision_id'];
        $this->acknowledge($employee, $product, $revisionId)->assertOk();
        $this->travel(1)->hours();

        // Act
        $response = $this->acknowledge($employee, $product, $revisionId);

        // Assert
        $response->assertOk()->assertJsonPath('data.acknowledged_at', '2026-11-01T09:00:00.000000Z');
        $this->assertSame(1, InstantPriceAcknowledgement::query()->count());
    }

    public function test_a_revision_overtaken_by_a_newer_one_is_refused(): void
    {
        // Arrange — spec test 22: the price moved again while the employee was reading.
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $employee = $this->branchEmployee($branch);
        $this->travel(1)->days();
        $this->repriceAll($sizes, '34.000');
        $shown = $this->card($this->board($employee), $product)['revision_id'];
        $this->travel(1)->hours();
        $this->repriceAll($sizes, '36.000');

        // Act — nothing has recorded the 36 yet; the acknowledgement itself must notice it.
        $response = $this->acknowledge($employee, $product, $shown);

        // Assert
        $response->assertStatus(409)->assertJsonPath('status', false);
        $this->assertSame(0, InstantPriceAcknowledgement::query()->count());
        $card = $this->card($this->board($employee), $product);
        $this->assertSame(['min' => '32.000', 'max' => '32.000'], $card['previous']);
        $this->assertTrue($card['needs_acknowledgement']);
    }

    public function test_another_products_revision_is_refused(): void
    {
        // Arrange
        $branch = $this->counterBranch();
        [$bags] = $this->shippingBags();
        [$inner] = $this->shippingBags(name: 'أكياس يد داخلية');
        $employee = $this->branchEmployee($branch);
        $this->board($employee)->assertOk();
        $innerRevision = InstantPriceRevision::query()->where('product_id', $inner->id)->sole();

        // Act
        $response = $this->acknowledge($employee, $bags, $innerRevision->id);

        // Assert
        $response->assertStatus(409);
        $this->assertSame(0, InstantPriceAcknowledgement::query()->count());
    }

    public function test_the_revision_is_required(): void
    {
        // Arrange
        [$product] = $this->shippingBags();
        $employee = $this->branchEmployee($this->counterBranch());

        // Act
        $response = $this->withHeaders($this->headersFor($employee))
            ->postJson("/api/v1/instant-sale/prices/{$product->id}/acknowledge", ['revision_id' => 'abc']);

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('revision_id');
    }

    public function test_an_unknown_product_is_not_found(): void
    {
        // Arrange
        $employee = $this->branchEmployee($this->counterBranch());

        // Act
        $response = $this->withHeaders($this->headersFor($employee))
            ->postJson('/api/v1/instant-sale/prices/999999/acknowledge', ['revision_id' => 1]);

        // Assert
        $response->assertNotFound();
    }

    public function test_a_guest_is_refused(): void
    {
        // Arrange
        [$product] = $this->shippingBags();

        // Act
        $response = $this->postJson("/api/v1/instant-sale/prices/{$product->id}/acknowledge", ['revision_id' => 1]);

        // Assert
        $response->assertUnauthorized();
    }

    public function test_someone_who_cannot_sell_instantly_is_refused(): void
    {
        // Arrange
        [$product] = $this->shippingBags();
        $user = User::factory()->create();

        // Act
        $response = $this->acknowledge($user, $product, 1);

        // Assert
        $response->assertForbidden();
        $this->assertSame(0, InstantPriceAcknowledgement::query()->count());
    }
}
