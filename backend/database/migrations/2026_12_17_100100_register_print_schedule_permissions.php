<?php

use App\Console\Commands\SyncPermissions;
use App\Domain\Identity\Enums\PermissionName;
use Illuminate\Database\Migrations\Migration;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\PermissionRegistrar;

/**
 * Creates the `print_schedule.view` and `print_schedule.manage` rows, **granted to nobody**:
 * the administrator ticks them onto whichever roles should hold them. Administrators satisfy
 * both already through the global gate.
 *
 * The rows have to exist for the permissions to be grantable at all: Spatie refuses
 * `givePermissionTo()` for a name it has never seen. {@see SyncPermissions} does this for a
 * running database; this covers migrations and the test suite, which runs no seeder.
 */
return new class extends Migration
{
    private const NAMES = [PermissionName::ViewPrintSchedule, PermissionName::ManagePrintSchedule];

    public function up(): void
    {
        foreach (self::NAMES as $name) {
            Permission::findOrCreate($name->value, 'web');
        }

        app(PermissionRegistrar::class)->forgetCachedPermissions();
    }

    public function down(): void
    {
        Permission::query()
            ->whereIn('name', array_map(fn (PermissionName $n) => $n->value, self::NAMES))
            ->where('guard_name', 'web')
            ->delete();

        app(PermissionRegistrar::class)->forgetCachedPermissions();
    }
};
