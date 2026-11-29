<?php

use App\Domain\Identity\Enums\PermissionName;
use Illuminate\Database\Migrations\Migration;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\PermissionRegistrar;

/**
 * «متابعة العملاء» — the three grants, so the roles screen can tick them. Nobody holds them yet:
 * the owner gives `customer_followups.work` to the employees who make the calls, and only holders
 * of it get a daily list (administrators reach the screens through `Gate::before`, but are never
 * handed tasks).
 */
return new class extends Migration
{
    private const PERMISSIONS = [
        PermissionName::WorkCustomerFollowups,
        PermissionName::ViewAllCustomerFollowups,
        PermissionName::ManageCustomerFollowups,
    ];

    public function up(): void
    {
        foreach (self::PERMISSIONS as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }

        app(PermissionRegistrar::class)->forgetCachedPermissions();
    }

    public function down(): void
    {
        Permission::query()
            ->whereIn('name', array_map(fn (PermissionName $p) => $p->value, self::PERMISSIONS))
            ->where('guard_name', 'web')
            ->delete();

        app(PermissionRegistrar::class)->forgetCachedPermissions();
    }
};
