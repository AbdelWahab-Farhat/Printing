<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Client;

use App\Domain\Customer\Models\Customer;
use App\Domain\Preview\Models\PreviewMockup;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

/**
 * Preview mockups as the customer app reads them: active ones only, in order, without the
 * fields staff use to manage the list.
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
     * @return array<string, string>
     */
    private function customerBearer(): array
    {
        $customer = Customer::factory()->registered()->create();

        return ['Authorization' => 'Bearer '.$customer->createToken('app')->plainTextToken];
    }

    public function test_customer_gets_active_mockups_in_order(): void
    {
        // Arrange
        $second = PreviewMockup::factory()->create(['sort_order' => 2]);
        $first = PreviewMockup::factory()->create(['sort_order' => 0]);
        PreviewMockup::factory()->create(['sort_order' => 1, 'is_active' => false]);
        PreviewMockup::factory()->create(['sort_order' => 3])->delete();

        // Act
        $response = $this->withHeaders($this->customerBearer())->getJson('/api/v1/client/preview-mockups');

        // Assert
        $response->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.id', $first->id)
            ->assertJsonPath('data.1.id', $second->id)
            ->assertJsonStructure(['data' => [['id', 'name', 'image_url', 'image_width', 'image_height',
                'width_cm', 'height_cm', 'margin_top_cm', 'margin_bottom_cm', 'margin_start_cm',
                'margin_end_cm', 'face' => ['left', 'top', 'right', 'bottom']]]]);
    }

    public function test_customer_payload_has_no_management_fields(): void
    {
        // Arrange
        PreviewMockup::factory()->create();

        // Act
        $response = $this->withHeaders($this->customerBearer())->getJson('/api/v1/client/preview-mockups');

        // Assert
        $response->assertOk()
            ->assertJsonMissingPath('data.0.is_active')
            ->assertJsonMissingPath('data.0.sort_order')
            ->assertJsonMissingPath('data.0.updated_at');
    }

    public function test_guest_is_refused(): void
    {
        // Act
        $response = $this->getJson('/api/v1/client/preview-mockups');

        // Assert
        $response->assertUnauthorized();
    }
}
