<?php

use App\Console\Commands\SyncPermissions;
use App\Domain\Identity\Enums\PermissionName;
use App\Providers\AppServiceProvider;
use Illuminate\Database\Migrations\Migration;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\PermissionRegistrar;

/**
 * Creates the `preview_mockups.manage` row.
 *
 * **Created and granted to nobody**, like `billboards.manage`: deciding which products the
 * preview tool offers is a job, not something everybody does, so the administrator ticks it onto
 * whichever role should hold it. Administrators satisfy it already — the gate in
 * {@see AppServiceProvider} grants them everything.
 *
 * The row has to exist for the permission to be grantable at all: Spatie refuses
 * `givePermissionTo()` for a name it has never seen. {@see SyncPermissions} does this for a
 * running database; this covers migrations and the test suite, which runs them and no seeder.
 */
return new class extends Migration
{
    public function up(): void
    {
        Permission::findOrCreate(PermissionName::ManagePreviewMockups->value, 'web');

        app(PermissionRegistrar::class)->forgetCachedPermissions();
    }

    public function down(): void
    {
        Permission::query()
            ->where('name', PermissionName::ManagePreviewMockups->value)
            ->where('guard_name', 'web')
            ->delete();

        app(PermissionRegistrar::class)->forgetCachedPermissions();
    }
};
