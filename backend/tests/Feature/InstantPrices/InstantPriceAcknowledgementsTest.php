<?php

declare(strict_types=1);

namespace Tests\Feature\InstantPrices;

use App\Domain\Catalog\Models\Product;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Enums\RoleName;
use App\Domain\Identity\Models\Role;
use App\Domain\Identity\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Testing\TestResponse;
use Tests\Support\SellsAtTheCounter;
use Tests\Support\WatchesInstantPrices;
use Tests\TestCase;

/**
 * `GET products/{product}/instant-price-acknowledgements` — who has read a product's latest
 * instant-sale price change and who has not (INSTANT-PRICES-HANDOVER.md §4.9; owner's decision 5).
 */
class InstantPriceAcknowledgementsTest extends TestCase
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

    private function admin(string $name = 'المدير'): User
    {
        Role::findOrCreate(RoleName::Admin->value, 'web');

        $user = User::factory()->create(['name' => $name]);
        $user->assignRole(RoleName::Admin->value);

        return $user;
    }

    private function readers(User $user, Product $product): TestResponse
    {
        return $this->withHeaders($this->headersFor($user))
            ->getJson("/api/v1/products/{$product->id}/instant-price-acknowledgements");
    }

    /**
     * @return array<string, mixed>
     */
    private function row(TestResponse $response, User $user): array
    {
        $row = collect($response->json('data.employees'))->firstWhere('id', $user->id);

        $this->assertNotNull($row, "User {$user->id} is not listed.");

        return $row;
    }

    public function test_each_employee_is_seen_not_seen_or_not_required(): void
    {
        // Arrange
        $branch = $this->counterBranch();
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $reader = $this->branchEmployee($branch);
        $late = $this->branchEmployee($branch);
        $this->travel(1)->days();
        $editor = $this->admin('مدير الأسعار');
        $this->actingAs($editor);
        $this->repriceAll($sizes, '36.000');
        $this->app->get('auth')->forgetGuards();
        $revisionId = $this->card($this->board($reader), $product)['revision_id'];
        $this->travel(2)->hours();
        $this->acknowledge($reader, $product, $revisionId)->assertOk();
        $this->travel(1)->days();
        $newcomer = $this->branchEmployee($branch);
        $outsider = User::factory()->create();

        // Act
        $response = $this->readers($this->admin(), $product);

        // Assert
        $response->assertOk()
            ->assertJsonPath('status', true)
            ->assertJsonPath('data.revision.id', $revisionId)
            ->assertJsonPath('data.revision.created_at', '2026-11-02T09:00:00.000000Z')
            ->assertJsonPath('data.revision.changed_by.name', 'مدير الأسعار')
            ->assertJsonPath('data.revision.price', ['min' => '36.000', 'max' => '36.000'])
            ->assertJsonPath('data.revision.previous', ['min' => '32.000', 'max' => '32.000'])
            ->assertJsonPath('data.revision.summary', 'تم تحديث السعر')
            ->assertJsonPath('data.counts', ['seen' => 1, 'not_seen' => 1, 'not_required' => 1]);
        $this->assertSame(['status' => 'seen', 'seen_at' => '2026-11-02T11:00:00.000000Z'], array_intersect_key($this->row($response, $reader), ['status' => 1, 'seen_at' => 1]));
        $this->assertSame('not_seen', $this->row($response, $late)['status']);
        $this->assertNull($this->row($response, $late)['seen_at']);
        $this->assertSame('not_required', $this->row($response, $newcomer)['status']);
        $this->assertNotContains($outsider->id, array_column($response->json('data.employees'), 'id'));
        $this->assertNotContains($editor->id, array_column($response->json('data.employees'), 'id'));
    }

    public function test_a_product_never_sold_instantly_has_nothing_to_read(): void
    {
        // Arrange
        $product = Product::factory()->create();

        // Act
        $response = $this->readers($this->admin(), $product);

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.revision', null)
            ->assertJsonPath('data.employees', [])
            ->assertJsonPath('data.counts', ['seen' => 0, 'not_seen' => 0, 'not_required' => 0]);
    }

    public function test_someone_who_cannot_view_products_is_refused(): void
    {
        // Arrange — a branch employee sells at the price; they do not audit who read it.
        [$product] = $this->shippingBags();
        $employee = $this->branchEmployee($this->counterBranch());

        // Act
        $response = $this->readers($employee, $product);

        // Assert
        $response->assertForbidden();
    }

    public function test_a_reader_of_products_may_look(): void
    {
        // Arrange
        [$product] = $this->shippingBags();
        $role = Role::findOrCreate('قارئ المنتجات', 'web');
        $role->givePermissionTo(PermissionName::ViewProducts->value);
        $user = User::factory()->create();
        $user->assignRole($role);

        // Act
        $response = $this->readers($user, $product);

        // Assert
        $response->assertOk();
    }

    public function test_a_guest_is_refused(): void
    {
        // Arrange
        [$product] = $this->shippingBags();

        // Act
        $response = $this->getJson("/api/v1/products/{$product->id}/instant-price-acknowledgements");

        // Assert
        $response->assertUnauthorized();
    }

    public function test_an_unknown_product_is_not_found(): void
    {
        // Act
        $response = $this->withHeaders($this->headersFor($this->admin()))
            ->getJson('/api/v1/products/999999/instant-price-acknowledgements');

        // Assert
        $response->assertNotFound();
    }
}
