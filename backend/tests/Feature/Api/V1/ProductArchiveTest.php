<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Enums\RoleName;
use App\Domain\Identity\Models\Role;
use App\Domain\Identity\Models\User;
use App\Domain\Marketing\Models\Billboard;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Shortage\Models\Shortage;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * Archiving a product, the archive listing and restoring — see Docs/products/PRODUCT-ARCHIVE.md.
 *
 * Arrange - Act - Assert throughout.
 */
class ProductArchiveTest extends TestCase
{
    use RefreshDatabase;

    /**
     * @return array<string, string>
     */
    private function admin(): array
    {
        $user = User::factory()->create();
        Role::findOrCreate(RoleName::Admin->value, 'web');
        $user->syncRoles([RoleName::Admin->value]);

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /**
     * Somebody holding exactly these grants.
     *
     * @return array<string, string>
     */
    private function holding(PermissionName ...$grants): array
    {
        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }

        $user = User::factory()->create();
        $user->givePermissionTo(array_map(static fn (PermissionName $p): string => $p->value, $grants));

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    // ─────────────────────────── archiving ───────────────────────────

    public function test_archiving_an_unused_product_moves_it_to_the_archive(): void
    {
        // Arrange
        $product = Product::factory()->create();
        $variant = ProductVariant::factory()->create(['product_id' => $product->id]);

        // Act
        $response = $this->withHeaders($this->admin())->deleteJson("/api/v1/products/{$product->id}");

        // Assert — soft: the row and its sizes are still there for a restore.
        $response->assertOk()
            ->assertJson(['message' => 'تم حذف المنتج ونقله إلى الأرشيف'])
            ->assertJsonPath('data.id', $product->id);
        $this->assertNotNull($response->json('data.archived_at'));
        $this->assertSoftDeleted('products', ['id' => $product->id]);
        $this->assertNotSoftDeleted('product_variants', ['id' => $variant->id]);
    }

    public function test_an_archived_product_leaves_the_catalogue_and_its_own_page(): void
    {
        // Arrange
        $product = Product::factory()->create();
        $headers = $this->admin();
        $this->withHeaders($headers)->deleteJson("/api/v1/products/{$product->id}")->assertOk();

        // Act
        $index = $this->withHeaders($headers)->getJson('/api/v1/products');
        $show = $this->withHeaders($headers)->getJson("/api/v1/products/{$product->id}");
        $update = $this->withHeaders($headers)->putJson("/api/v1/products/{$product->id}", ['name' => 'x']);

        // Assert
        $this->assertNotContains($product->id, array_column($index->json('data'), 'id'));
        $show->assertNotFound();
        $update->assertNotFound();
    }

    public function test_archiving_is_refused_for_a_product_on_an_order(): void
    {
        // Arrange
        $item = OrderItem::factory()->create();
        $product = $item->product;

        // Act
        $response = $this->withHeaders($this->admin())->deleteJson("/api/v1/products/{$product->id}");

        // Assert
        $response->assertStatus(422);
        $this->assertStringContainsString('طلبيات', (string) $response->json('message'));
        $this->assertNotSoftDeleted('products', ['id' => $product->id]);
    }

    public function test_archiving_is_refused_for_a_product_whose_only_order_is_archived(): void
    {
        // Arrange — the order line still names the product, even with the order in the archive.
        $item = OrderItem::factory()->create();
        Order::query()->whereKey($item->order_id)->update(['deleted_at' => now()]);
        $product = $item->product;

        // Act
        $response = $this->withHeaders($this->admin())->deleteJson("/api/v1/products/{$product->id}");

        // Assert
        $response->assertStatus(422);
        $this->assertNotSoftDeleted('products', ['id' => $product->id]);
    }

    public function test_archiving_names_every_kind_of_record_holding_the_product(): void
    {
        // Arrange
        $product = Product::factory()->create();
        Shortage::factory()->create(['product_id' => $product->id]);
        Billboard::factory()->create(['product_id' => $product->id]);

        // Act
        $response = $this->withHeaders($this->admin())->deleteJson("/api/v1/products/{$product->id}");

        // Assert
        $response->assertStatus(422);
        $message = (string) $response->json('message');
        $this->assertStringContainsString('نواقص', $message);
        $this->assertStringContainsString('إعلانات', $message);
    }

    public function test_archiving_needs_its_own_grant(): void
    {
        // Arrange — editing the catalogue is not enough.
        $product = Product::factory()->create();
        $headers = $this->holding(PermissionName::ViewProducts, PermissionName::ManageProducts);

        // Act
        $response = $this->withHeaders($headers)->deleteJson("/api/v1/products/{$product->id}");

        // Assert
        $response->assertForbidden();
        $this->assertNotSoftDeleted('products', ['id' => $product->id]);
    }

    // ─────────────────────────── the archive ───────────────────────────

    public function test_the_archive_lists_archived_products_only(): void
    {
        // Arrange
        $kept = Product::factory()->create();
        $archived = Product::factory()->create();
        $archived->delete();

        // Act
        $response = $this->withHeaders($this->admin())->getJson('/api/v1/products/archive');

        // Assert
        $response->assertOk();
        $ids = array_column($response->json('data'), 'id');
        $this->assertSame([$archived->id], $ids);
        $this->assertNotContains($kept->id, $ids);
    }

    public function test_the_archive_needs_its_own_grant(): void
    {
        // Arrange
        $headers = $this->holding(PermissionName::ViewProducts);

        // Act
        $response = $this->withHeaders($headers)->getJson('/api/v1/products/archive');

        // Assert
        $response->assertForbidden();
    }

    public function test_the_catalogue_listing_ignores_an_archived_flag_in_the_query_string(): void
    {
        // Arrange
        $archived = Product::factory()->create();
        $archived->delete();

        // Act
        $response = $this->withHeaders($this->holding(PermissionName::ViewProducts))
            ->getJson('/api/v1/products?archived=1');

        // Assert
        $response->assertOk();
        $this->assertNotContains($archived->id, array_column($response->json('data'), 'id'));
    }

    // ─────────────────────────── restoring ───────────────────────────

    public function test_restoring_brings_the_product_back_whole(): void
    {
        // Arrange
        $product = Product::factory()->create(['is_active' => false]);
        $variant = ProductVariant::factory()->create(['product_id' => $product->id]);
        $headers = $this->admin();
        $this->withHeaders($headers)->deleteJson("/api/v1/products/{$product->id}")->assertOk();

        // Act
        $response = $this->withHeaders($headers)->postJson("/api/v1/products/{$product->id}/restore");

        // Assert — and it keeps the activity it left with.
        $response->assertOk()
            ->assertJson(['message' => 'تمت استعادة المنتج'])
            ->assertJsonPath('data.archived_at', null)
            ->assertJsonPath('data.is_active', false)
            ->assertJsonPath('data.variants.0.id', $variant->id);
        $this->assertNotSoftDeleted('products', ['id' => $product->id]);
    }

    public function test_restoring_a_product_that_is_not_archived_changes_nothing(): void
    {
        // Arrange
        $product = Product::factory()->create();

        // Act
        $response = $this->withHeaders($this->admin())->postJson("/api/v1/products/{$product->id}/restore");

        // Assert
        $response->assertOk()->assertJsonPath('data.archived_at', null);
    }

    public function test_restoring_needs_the_archive_grant(): void
    {
        // Arrange
        $product = Product::factory()->create();
        $product->delete();
        $headers = $this->holding(PermissionName::ViewProducts, PermissionName::ManageProducts);

        // Act
        $response = $this->withHeaders($headers)->postJson("/api/v1/products/{$product->id}/restore");

        // Assert
        $response->assertForbidden();
        $this->assertSoftDeleted('products', ['id' => $product->id]);
    }
}
