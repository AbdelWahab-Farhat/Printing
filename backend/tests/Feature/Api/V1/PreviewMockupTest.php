<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Preview\Models\PreviewMockup;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * Preview mockups — the products the design preview tool draws a customer's artwork on.
 *
 * Any signed-in staff member reads the active list; everything else sits behind
 * `preview_mockups.manage`. Arrange - Act - Assert throughout.
 */
class PreviewMockupTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        Storage::fake('public');
    }

    /**
     * @return array{0: array<string, string>, 1: User}
     */
    private function actor(PermissionName ...$permissions): array
    {
        $user = User::factory()->create();

        foreach ($permissions as $permission) {
            $user->givePermissionTo($permission->value);
        }

        return [['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken], $user];
    }

    /**
     * @return array<string, string>
     */
    private function manager(): array
    {
        return $this->actor(PermissionName::ManagePreviewMockups)[0];
    }

    /**
     * @return array<string, mixed>
     */
    private function payload(array $overrides = []): array
    {
        return [
            'name' => 'أكياس شحن',
            'image' => UploadedFile::fake()->image('bag.png', 1200, 1200),
            'width_cm' => 35,
            'height_cm' => 45,
            'margin_top_cm' => 2,
            'margin_bottom_cm' => 2,
            'margin_start_cm' => 2,
            'margin_end_cm' => 2,
            'face_left' => 0.27,
            'face_top' => 0.25,
            'face_right' => 0.72,
            'face_bottom' => 0.82,
            'is_active' => '1',
            ...$overrides,
        ];
    }

    // ─────────────────────── reading ───────────────────────

    public function test_any_staff_member_lists_active_mockups_in_order(): void
    {
        // Arrange
        $second = PreviewMockup::factory()->create(['sort_order' => 2]);
        $first = PreviewMockup::factory()->create(['sort_order' => 0]);
        PreviewMockup::factory()->create(['sort_order' => 1, 'is_active' => false]);
        [$headers] = $this->actor();

        // Act
        $response = $this->getJson('/api/v1/preview-mockups', $headers);

        // Assert
        $response->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.id', $first->id)
            ->assertJsonPath('data.1.id', $second->id);
        $this->assertIsFloat($response->json('data.0.face.left'));
        $this->assertSame(1200, $response->json('data.0.image_width'));
    }

    public function test_all_includes_inactive_and_needs_the_permission(): void
    {
        // Arrange
        PreviewMockup::factory()->count(2)->create();
        PreviewMockup::factory()->create(['is_active' => false]);

        // Act + Assert
        $this->getJson('/api/v1/preview-mockups/all', $this->actor()[0])->assertForbidden();
        $this->getJson('/api/v1/preview-mockups/all', $this->manager())
            ->assertOk()
            ->assertJsonCount(3, 'data');
    }

    // ─────────────────────── creating ───────────────────────

    public function test_creating_stores_the_image_and_returns_the_mockup(): void
    {
        // Arrange
        [$headers, $user] = $this->actor(PermissionName::ManagePreviewMockups);

        // Act
        $response = $this->post('/api/v1/preview-mockups', $this->payload(), [...$headers, 'Accept' => 'application/json']);

        // Assert
        $response->assertCreated()
            ->assertJsonPath('message', 'تم إضافة الصنف')
            ->assertJsonPath('data.name', 'أكياس شحن')
            ->assertJsonPath('data.width_cm', 35)
            ->assertJsonPath('data.face.right', 0.72)
            ->assertJsonPath('data.is_active', true);

        $mockup = PreviewMockup::query()->firstOrFail();
        $this->assertStringStartsWith('preview-mockups/', $mockup->path);
        Storage::disk('public')->assertExists($mockup->path);
        $this->assertSame($user->id, $mockup->created_by);
        $this->assertSame(1200, $mockup->width_px);
    }

    /**
     * @return array<string, array{0: array<string, mixed>, 1: string}>
     */
    public static function invalidCreates(): array
    {
        return [
            'missing image' => [['image' => null], 'image'],
            'not an image' => [['image' => 'TEXT'], 'image'],
            'margins eat the width' => [['margin_start_cm' => 20, 'margin_end_cm' => 15], 'margin_start_cm'],
            'margins eat the height' => [['margin_top_cm' => 30, 'margin_bottom_cm' => 16], 'margin_top_cm'],
            'face inverted horizontally' => [['face_left' => 0.8, 'face_right' => 0.2], 'face_right'],
            'face out of the image' => [['face_bottom' => 1.2], 'face_bottom'],
            'duplicate name' => [['name' => 'موجود'], 'name'],
        ];
    }

    /**
     * @param  array<string, mixed>  $overrides
     */
    #[DataProvider('invalidCreates')]
    public function test_create_validation(array $overrides, string $field): void
    {
        // Arrange
        PreviewMockup::factory()->create(['name' => 'موجود']);
        if (($overrides['image'] ?? null) === 'TEXT') {
            $overrides['image'] = UploadedFile::fake()->create('notes.txt', 10, 'text/plain');
        }
        if (array_key_exists('image', $overrides) && $overrides['image'] === null) {
            $payload = $this->payload();
            unset($payload['image']);
        } else {
            $payload = $this->payload($overrides);
        }

        // Act
        $response = $this->post('/api/v1/preview-mockups', $payload, [...$this->manager(), 'Accept' => 'application/json']);

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors($field);
        $this->assertSame(1, PreviewMockup::query()->count());
    }

    public function test_margin_and_face_messages_are_in_arabic(): void
    {
        // Act
        $response = $this->post('/api/v1/preview-mockups', $this->payload([
            'margin_start_cm' => 20, 'margin_end_cm' => 15, 'face_left' => 0.8, 'face_right' => 0.2,
        ]), [...$this->manager(), 'Accept' => 'application/json']);

        // Assert
        $response->assertJsonValidationErrors(['margin_start_cm', 'face_right']);
        $this->assertSame('الهوامش أكبر من عرض المنتج', $response->json('errors.margin_start_cm.0'));
        $this->assertSame('إطار وجه المنتج غير صالح', $response->json('errors.face_right.0'));
    }

    public function test_margins_are_checked_after_rounding_to_the_stored_precision(): void
    {
        // Act: 29.95 stores as 30.0 (rounded up) and 14.96 as 15.0, leaving nothing printable.
        $response = $this->post('/api/v1/preview-mockups', $this->payload([
            'width_cm' => 29.95, 'margin_start_cm' => 14.96, 'margin_end_cm' => 14.96,
        ]), [...$this->manager(), 'Accept' => 'application/json']);

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('margin_start_cm');
    }

    public function test_a_new_item_goes_to_the_end_when_no_position_is_sent(): void
    {
        // Arrange
        PreviewMockup::factory()->create(['sort_order' => 0]);
        PreviewMockup::factory()->create(['sort_order' => 1]);
        $headers = $this->manager();

        // Act
        $response = $this->post('/api/v1/preview-mockups', $this->payload(), [...$headers, 'Accept' => 'application/json']);

        // Assert
        $response->assertCreated()->assertJsonPath('data.sort_order', 2);
        $list = $this->getJson('/api/v1/preview-mockups', $headers)->json('data');
        $this->assertSame($response->json('data.id'), end($list)['id']);
    }

    // ─────────────────────── updating ───────────────────────

    public function test_a_partial_update_leaves_other_fields_alone(): void
    {
        // Arrange
        $mockup = PreviewMockup::factory()->create();

        // Act
        $response = $this->patchJson("/api/v1/preview-mockups/{$mockup->id}", ['is_active' => false], $this->manager());

        // Assert
        $response->assertOk()->assertJsonPath('message', 'تم تحديث الصنف');
        $fresh = $mockup->fresh();
        $this->assertFalse($fresh->is_active);
        $this->assertSame($mockup->name, $fresh->name);
        $this->assertSame($mockup->width_cm, $fresh->width_cm);
        $this->assertSame($mockup->face_left, $fresh->face_left);
    }

    public function test_update_checks_margins_against_the_stored_size(): void
    {
        // Arrange
        $mockup = PreviewMockup::factory()->create(['width_cm' => 30, 'margin_start_cm' => 1, 'margin_end_cm' => 1]);

        // Act
        $response = $this->patchJson("/api/v1/preview-mockups/{$mockup->id}", [
            'margin_start_cm' => 15, 'margin_end_cm' => 15,
        ], $this->manager());

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('margin_start_cm');
    }

    public function test_update_allows_keeping_its_own_name(): void
    {
        // Arrange
        $mockup = PreviewMockup::factory()->create(['name' => 'ورقي']);

        // Act + Assert
        $this->patchJson("/api/v1/preview-mockups/{$mockup->id}", ['name' => 'ورقي', 'sort_order' => 4], $this->manager())
            ->assertOk()
            ->assertJsonPath('data.sort_order', 4);
    }

    public function test_replacing_the_image_points_at_the_new_file(): void
    {
        // Arrange
        $mockup = PreviewMockup::factory()->create();
        Storage::disk('public')->put($mockup->path, 'old');

        // Act
        $response = $this->post("/api/v1/preview-mockups/{$mockup->id}/image", [
            'image' => UploadedFile::fake()->image('new.webp', 800, 600),
        ], [...$this->manager(), 'Accept' => 'application/json']);

        // Assert
        $response->assertOk()->assertJsonPath('message', 'تم تحديث الصورة');
        $fresh = $mockup->fresh();
        $this->assertNotSame($mockup->path, $fresh->path);
        Storage::disk('public')->assertExists($fresh->path);
        Storage::disk('public')->assertExists($mockup->path);
        $this->assertSame(800, $fresh->width_px);
    }

    // ─────────────────────── deleting and ordering ───────────────────────

    public function test_deleting_soft_deletes_and_hides_from_both_lists(): void
    {
        // Arrange
        $mockup = PreviewMockup::factory()->create();
        $headers = $this->manager();

        // Act
        $this->deleteJson("/api/v1/preview-mockups/{$mockup->id}", [], $headers)
            ->assertOk()
            ->assertJsonPath('message', 'تم حذف الصنف');

        // Assert
        $this->assertSoftDeleted($mockup);
        $this->getJson('/api/v1/preview-mockups', $headers)->assertJsonCount(0, 'data');
        $this->getJson('/api/v1/preview-mockups/all', $headers)->assertJsonCount(0, 'data');
    }

    public function test_reorder_rewrites_sort_order(): void
    {
        // Arrange
        $a = PreviewMockup::factory()->create(['sort_order' => 0]);
        $b = PreviewMockup::factory()->create(['sort_order' => 1]);
        $c = PreviewMockup::factory()->create(['sort_order' => 2]);

        // Act
        $response = $this->patchJson('/api/v1/preview-mockups/order', ['ids' => [$c->id, $a->id, $b->id]], $this->manager());

        // Assert
        $response->assertOk()->assertJsonPath('message', 'تم حفظ الترتيب');
        $this->assertSame(0, $c->fresh()->sort_order);
        $this->assertSame(1, $a->fresh()->sort_order);
        $this->assertSame(2, $b->fresh()->sort_order);
    }

    // ─────────────────────── permission ───────────────────────

    /**
     * @return array<string, array{0: string, 1: string}>
     */
    public static function writeRoutes(): array
    {
        return [
            'store' => ['post', '/api/v1/preview-mockups'],
            'update' => ['patch', '/api/v1/preview-mockups/{id}'],
            'image' => ['post', '/api/v1/preview-mockups/{id}/image'],
            'delete' => ['delete', '/api/v1/preview-mockups/{id}'],
            'reorder' => ['patch', '/api/v1/preview-mockups/order'],
        ];
    }

    #[DataProvider('writeRoutes')]
    public function test_write_routes_need_the_permission(string $method, string $uri): void
    {
        // Arrange
        $mockup = PreviewMockup::factory()->create();

        // Act
        $response = $this->json($method, str_replace('{id}', (string) $mockup->id, $uri), [], $this->actor()[0]);

        // Assert
        $response->assertForbidden();
    }
}
