<?php

use App\Domain\Identity\Enums\PermissionName;
use Illuminate\Database\Migrations\Migration;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\PermissionRegistrar;

/**
 * «خصم تحت الصفر» on customer and employee wallets — registered so the roles screen can tick
 * them, and granted to nobody: the owner hands them out. Administrators still reach them through
 * `Gate::before`. CUSTOMER-WALLET §٩, EMPLOYEE-WALLET-DESIGN §١٥.
 */
return new class extends Migration
{
    private const PERMISSIONS = [
        PermissionName::TakeCustomerWalletsBelowZero,
        PermissionName::TakeEmployeeWalletsBelowZero,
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
