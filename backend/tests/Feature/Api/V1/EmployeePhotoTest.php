<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use Database\Seeders\RoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * An employee's profile photo: set by the employee, or by a manager with `users.manage`.
 *
 * Arrange - Act - Assert throughout.
 */
class EmployeePhotoTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(RoleSeeder::class);
        config(['media.user_photos.disk' => 'public']);
        Storage::fake('public');
    }

    private function staffWith(PermissionName ...$permissions): User
    {
        $user = User::factory()->create();

        foreach ($permissions as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }

        $user->givePermissionTo(array_map(
            static fn (PermissionName $permission): string => $permission->value,
            $permissions,
        ));

        return $user;
    }

    /**
     * @return array<string, string>
     */
    private function tokenFor(User $user): array
    {
        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    // ─────────────────────────── my own photo ───────────────────────────

    public function test_an_employee_without_any_permission_can_set_their_own_photo(): void
    {
        // Arrange
        $employee = User::factory()->create();

        // Act
        $response = $this->post(
            '/api/v1/auth/me/photo',
            ['photo' => UploadedFile::fake()->image('me.jpg', 512, 512)],
            $this->tokenFor($employee),
        );

        // Assert — the answer is the signed-in user, permissions and all, so the app can swap it.
        $response->assertOk()
            ->assertJsonPath('data.id', $employee->id)
            ->assertJsonStructure(['data' => ['permissions']]);
        $this->assertNotNull($response->json('data.photo_url'));

        $path = (string) $employee->fresh()->photo_path;
        $this->assertStringStartsWith("users/{$employee->id}/", $path);
        Storage::disk('public')->assertExists($path);
    }

    public function test_replacing_my_photo_deletes_the_old_file(): void
    {
        // Arrange
        $employee = User::factory()->create();
        $headers = $this->tokenFor($employee);
        $this->post('/api/v1/auth/me/photo', ['photo' => UploadedFile::fake()->image('a.jpg')], $headers)
            ->assertOk();
        $first = (string) $employee->fresh()->photo_path;

        // Act
        $this->post('/api/v1/auth/me/photo', ['photo' => UploadedFile::fake()->image('b.jpg')], $headers)
            ->assertOk();

        // Assert
        $second = (string) $employee->fresh()->photo_path;
        $this->assertNotSame($first, $second);
        Storage::disk('public')->assertMissing($first);
        Storage::disk('public')->assertExists($second);
    }

    public function test_removing_my_photo_clears_it_and_a_second_remove_is_not_an_error(): void
    {
        // Arrange
        $employee = User::factory()->create();
        $headers = $this->tokenFor($employee);
        $this->post('/api/v1/auth/me/photo', ['photo' => UploadedFile::fake()->image('a.jpg')], $headers)
            ->assertOk();
        $path = (string) $employee->fresh()->photo_path;

        // Act
        $first = $this->deleteJson('/api/v1/auth/me/photo', [], $headers);
        $second = $this->deleteJson('/api/v1/auth/me/photo', [], $headers);

        // Assert
        $first->assertOk()->assertJsonPath('data.photo_url', null);
        $second->assertOk()->assertJsonPath('data.photo_url', null);
        $this->assertNull($employee->fresh()->photo_path);
        Storage::disk('public')->assertMissing($path);
    }

    public function test_a_file_that_is_not_an_image_is_refused(): void
    {
        // Arrange
        $employee = User::factory()->create();

        // Act
        $response = $this->post(
            '/api/v1/auth/me/photo',
            ['photo' => UploadedFile::fake()->create('cv.pdf', 10, 'application/pdf')],
            $this->tokenFor($employee),
        );

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors('photo');
        $this->assertNull($employee->fresh()->photo_path);
    }

    public function test_a_photo_over_the_size_limit_is_refused(): void
    {
        // Arrange
        config(['media.user_photos.max_kilobytes' => 100]);
        $employee = User::factory()->create();

        // Act
        $response = $this->post(
            '/api/v1/auth/me/photo',
            ['photo' => UploadedFile::fake()->image('big.jpg')->size(200)],
            $this->tokenFor($employee),
        );

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors('photo');
    }

    public function test_setting_my_photo_needs_a_sign_in(): void
    {
        // Act
        $response = $this->post(
            '/api/v1/auth/me/photo',
            ['photo' => UploadedFile::fake()->image('me.jpg')],
            ['Accept' => 'application/json'],
        );

        // Assert
        $response->assertUnauthorized();
    }

    // ─────────────────────────── a colleague's photo ───────────────────────────

    public function test_a_manager_can_set_and_remove_a_colleagues_photo(): void
    {
        // Arrange
        $manager = $this->staffWith(PermissionName::ManageUsers);
        $colleague = User::factory()->create();
        $headers = $this->tokenFor($manager);

        // Act
        $set = $this->post(
            "/api/v1/users/{$colleague->id}/photo",
            ['photo' => UploadedFile::fake()->image('them.jpg')],
            $headers,
        );
        $path = (string) $colleague->fresh()->photo_path;
        $removed = $this->deleteJson("/api/v1/users/{$colleague->id}/photo", [], $headers);

        // Assert
        $set->assertOk()->assertJsonPath('data.id', $colleague->id);
        $this->assertNotNull($set->json('data.photo_url'));
        Storage::disk('public')->assertMissing($path);
        $removed->assertOk()->assertJsonPath('data.photo_url', null);
    }

    public function test_an_employee_without_users_manage_cannot_change_a_colleagues_photo(): void
    {
        // Arrange — reading staff is not managing them.
        $reader = $this->staffWith(PermissionName::ViewUsers);
        $colleague = User::factory()->create();
        $headers = $this->tokenFor($reader);

        // Act
        $set = $this->post(
            "/api/v1/users/{$colleague->id}/photo",
            ['photo' => UploadedFile::fake()->image('them.jpg')],
            $headers + ['Accept' => 'application/json'],
        );
        $removed = $this->deleteJson("/api/v1/users/{$colleague->id}/photo", [], $headers);

        // Assert
        $set->assertForbidden();
        $removed->assertForbidden();
        $this->assertNull($colleague->fresh()->photo_path);
    }

    // ─────────────────────────── where the face is read ───────────────────────────

    public function test_the_employee_list_carries_each_photo_url_or_null(): void
    {
        // Arrange
        $viewer = $this->staffWith(PermissionName::ViewUsers);
        $withPhoto = User::factory()->create(['name' => 'مع صورة']);
        $withPhoto->forceFill(['photo_disk' => 'public', 'photo_path' => "users/{$withPhoto->id}/x.jpg"])->save();
        User::factory()->create(['name' => 'بلا صورة']);

        // Act
        $response = $this->getJson('/api/v1/users?per_page=100', $this->tokenFor($viewer));

        // Assert
        $response->assertOk();
        $rows = collect($response->json('data'))->keyBy('name');
        $this->assertStringContainsString("users/{$withPhoto->id}/x.jpg", (string) $rows['مع صورة']['photo_url']);
        $this->assertNull($rows['بلا صورة']['photo_url']);
    }
}
