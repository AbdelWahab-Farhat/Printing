<?php

declare(strict_types=1);

namespace Tests\Feature\Followups;

use App\Domain\Customer\Models\Customer;
use App\Domain\Followup\FollowupService;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Enums\RoleName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\Models\Role;
use Tests\TestCase;

/**
 * Shared ground for «متابعة العملاء»: the plan's calendar (today = Saturday 2026-11-28, Tripoli),
 * workers, customers and orders placed on given days.
 *
 * The examples are the plan's own (Docs/customers/CUSTOMER-FOLLOWUP-PLAN.md §3), so a failing test
 * names the decision it broke.
 */
abstract class FollowupTestCase extends TestCase
{
    use RefreshDatabase;

    protected const ZONE = 'Africa/Tripoli';

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }

        $this->onDay('2026-11-28');
    }

    /** Moves the clock to 08:00 Tripoli on `$date`. */
    protected function onDay(string $date, string $time = '08:00'): void
    {
        $this->travelTo(CarbonImmutable::parse("{$date} {$time}", self::ZONE));
    }

    /** An employee who gets a daily list (`customer_followups.work`), through a role. */
    protected function worker(string $name): User
    {
        $user = User::factory()->create(['name' => $name]);
        $role = Role::findOrCreate('متابعة العملاء', 'web');
        $role->givePermissionTo(PermissionName::WorkCustomerFollowups->value);
        $user->assignRole($role);

        return $user;
    }

    protected function manager(): User
    {
        $user = User::factory()->create(['name' => 'المدير']);
        $user->givePermissionTo([
            PermissionName::ManageCustomerFollowups->value,
            PermissionName::ViewAllCustomerFollowups->value,
        ]);

        return $user;
    }

    protected function admin(): User
    {
        $user = User::factory()->create(['name' => 'المالك']);
        Role::findOrCreate(RoleName::Admin->value, 'web');
        $user->syncRoles([RoleName::Admin->value]);

        return $user;
    }

    /** A customer whose last order was placed on `$lastOrderOn` (Tripoli), or none. */
    protected function customer(string $name, ?string $lastOrderOn = null, OrderStatus $status = OrderStatus::Settled): Customer
    {
        $customer = Customer::factory()->create(['name' => $name]);

        if ($lastOrderOn !== null) {
            $this->order($customer, $lastOrderOn, $status);
        }

        return $customer;
    }

    protected function order(Customer $customer, string $placedOn, OrderStatus $status = OrderStatus::Settled, ?string $deliveredOn = null, array $attributes = []): Order
    {
        $placed = CarbonImmutable::parse("{$placedOn} 10:00", self::ZONE)->utc();

        return Order::factory()->forCustomer($customer)->status($status)->create([
            'placed_at' => $placed,
            'created_at' => $placed,
            'delivered_at' => $deliveredOn === null ? null : CarbonImmutable::parse("{$deliveredOn} 12:00", self::ZONE)->utc(),
            ...$attributes,
        ]);
    }

    /** An attempt written straight to the table, as if somebody had recorded it on `$on`. */
    protected function attemptOn(Customer $customer, User $by, string $on, string $outcome = 'interested'): void
    {
        DB::table('customer_followup_attempts')->insert([
            'customer_id' => $customer->id,
            'user_id' => $by->id,
            'outcome' => $outcome,
            'contacted_at' => CarbonImmutable::parse("{$on} 11:00", self::ZONE)->utc(),
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    /**
     * @return array{cancelled: int, reassigned: int, delivered: int, lapsed: int}
     */
    protected function generate(): array
    {
        return app(FollowupService::class)->generate();
    }

    protected function openTaskOf(Customer $customer): ?CustomerFollowup
    {
        return CustomerFollowup::query()->open()->where('customer_id', $customer->id)->first();
    }

    /**
     * @return list<string> Customer names on this worker's open list.
     */
    protected function namesOn(User $worker): array
    {
        return CustomerFollowup::query()->open()
            ->where('assignee_id', $worker->id)
            ->join('customers', 'customers.id', '=', 'customer_followups.customer_id')
            ->orderBy('customer_followups.id')
            ->pluck('customers.name')
            ->all();
    }

    /**
     * @return array<string, string>
     */
    protected function headersOf(User $user): array
    {
        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }
}
