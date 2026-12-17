<?php

declare(strict_types=1);

namespace Tests\Feature\PrintSchedule;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\PrintSchedule\Enums\PrintScheduleStatus;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Gate;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

class PrintScheduleSchemaTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }
    }

    public function test_a_second_active_schedule_is_refused_by_the_database(): void
    {
        PrintSchedule::factory()->create(['number' => 1]);

        $this->expectException(UniqueConstraintViolationException::class);

        PrintSchedule::factory()->create(['number' => 2]);
    }

    public function test_two_closed_schedules_are_fine(): void
    {
        PrintSchedule::factory()->closed()->create(['number' => 1]);
        PrintSchedule::factory()->closed()->create(['number' => 2]);

        $this->assertSame(2, PrintSchedule::query()->where('status', PrintScheduleStatus::Closed)->count());
    }

    public function test_an_order_is_in_a_schedule_once(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $order = Order::factory()->create();
        PrintScheduleEntry::factory()->create(['print_schedule_id' => $schedule->id, 'order_id' => $order->id, 'position' => 1]);

        $this->expectException(UniqueConstraintViolationException::class);

        PrintScheduleEntry::factory()->create(['print_schedule_id' => $schedule->id, 'order_id' => $order->id, 'position' => 2]);
    }

    public function test_an_archived_order_still_resolves_from_its_entry(): void
    {
        $order = Order::factory()->create();
        $entry = PrintScheduleEntry::factory()->create(['order_id' => $order->id]);
        $order->delete();

        $this->assertSame($order->id, $entry->fresh()->order?->id);
    }

    public function test_print_quantity_subtracts_the_shortage_only(): void
    {
        $line = OrderItem::factory()->make([
            'quantity' => '500', 'shortage_quantity' => '50', 'undelivered_quantity' => '100',
        ]);
        $this->assertSame('450.000', $line->printQuantity());

        $line->shortage_quantity = '600';
        $this->assertSame('0.000', $line->printQuantity());

        $line->shortage_quantity = null;
        $line->undelivered_quantity = null;
        $this->assertSame('500.000', $line->printQuantity());
    }

    public function test_the_permissions_exist(): void
    {
        $this->assertTrue(Permission::query()->where('name', 'print_schedule.view')->exists());
        $this->assertTrue(Permission::query()->where('name', 'print_schedule.manage')->exists());

        $viewer = User::factory()->create();
        $viewer->givePermissionTo(PermissionName::ViewPrintSchedule->value);
        $manager = User::factory()->create();
        $manager->givePermissionTo(PermissionName::ManagePrintSchedule->value);
        $nobody = User::factory()->create();

        $this->assertTrue(Gate::forUser($viewer)->allows('print_schedule.read'));
        $this->assertTrue(Gate::forUser($manager)->allows('print_schedule.read'));
        $this->assertFalse(Gate::forUser($nobody)->allows('print_schedule.read'));
    }

    public function test_creating_a_schedule_and_an_entry_writes_audit_rows(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $entry = PrintScheduleEntry::factory()->create(['print_schedule_id' => $schedule->id]);

        $this->assertSame(1, $schedule->activities()->where('event', 'created')->count());
        $this->assertSame(1, $entry->activities()->where('event', 'created')->count());
        $this->assertArrayHasKey('print_schedule_entry', $schedule->auditTrailSubjects());
        $this->assertSame([$entry->id], $schedule->auditTrailSubjects()['print_schedule_entry']);
    }
}
