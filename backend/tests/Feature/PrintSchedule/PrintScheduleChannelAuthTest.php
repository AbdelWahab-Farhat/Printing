<?php

declare(strict_types=1);

namespace Tests\Feature\PrintSchedule;

use App\Domain\Customer\Models\Customer;
use App\Domain\Identity\Enums\PermissionName;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Broadcast;
use Tests\TestCase;

/**
 * Who may listen to `print-schedule`. Set up like RealtimeChannelAuthTest: the test broadcaster
 * `null` admits every channel, so the driver is switched to `reverb` with fake keys and the
 * channels are registered again on it.
 */
class PrintScheduleChannelAuthTest extends TestCase
{
    use PrintScheduleTestHelpers, RefreshDatabase;

    private const KEY = 'test-key';

    private const SECRET = 'test-secret';

    private const SOCKET_ID = '1234.5678';

    private const CHANNEL = 'private-print-schedule';

    protected function setUp(): void
    {
        parent::setUp();

        $this->seedPermissions();

        config([
            'broadcasting.default' => 'reverb',
            'broadcasting.connections.reverb.key' => self::KEY,
            'broadcasting.connections.reverb.secret' => self::SECRET,
            'broadcasting.connections.reverb.app_id' => 'test-app',
            'broadcasting.connections.reverb.options.host' => '127.0.0.1',
            'broadcasting.connections.reverb.options.port' => 1,
            'broadcasting.connections.reverb.options.scheme' => 'http',
            'broadcasting.connections.reverb.options.useTLS' => false,
        ]);

        Broadcast::forgetDrivers();

        require base_path('routes/channels.php');
    }

    private function auth(array $headers)
    {
        return $this->withHeaders($headers)->postJson('/api/v1/broadcasting/auth', [
            'socket_id' => self::SOCKET_ID,
            'channel_name' => self::CHANNEL,
        ]);
    }

    public function test_the_channel_admits_view_and_manage_only(): void
    {
        // Arrange
        $signature = self::KEY.':'.hash_hmac('sha256', self::SOCKET_ID.':'.self::CHANNEL, self::SECRET);

        // Act and assert
        $this->auth($this->as([PermissionName::ViewPrintSchedule]))
            ->assertOk()->assertExactJson(['auth' => $signature]);
        $this->auth($this->as([PermissionName::ManagePrintSchedule]))
            ->assertOk()->assertExactJson(['auth' => $signature]);
        $this->auth($this->as([PermissionName::ViewSupportTickets]))->assertForbidden();
        $this->auth($this->as([]))->assertForbidden();
    }

    public function test_a_customer_token_and_no_token_are_refused(): void
    {
        // Arrange
        $customer = Customer::factory()->registered()->create();

        // Act and assert
        $this->auth(['Authorization' => 'Bearer '.$customer->createToken('app')->plainTextToken])->assertUnauthorized();
        $this->postJson('/api/v1/broadcasting/auth', [
            'socket_id' => self::SOCKET_ID,
            'channel_name' => self::CHANNEL,
        ])->assertUnauthorized();
    }
}
