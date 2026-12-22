<?php

use App\Domain\Identity\Enums\PermissionName;
use Illuminate\Database\Migrations\Migration;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\PermissionRegistrar;

/**
 * «تحديد أجرة المصمم» — registered so the roles screen can tick it, and granted to no role: the
 * owner decides who sets what goes into a designer's wallet. Administrators still reach it
 * through `Gate::before`. SERVICE-PAY-DESIGN §3.
 */
return new class extends Migration
{
    public function up(): void
    {
        Permission::findOrCreate(PermissionName::SetDesignTicketPay->value, 'web');

        app(PermissionRegistrar::class)->forgetCachedPermissions();
    }

    public function down(): void
    {
        Permission::query()
            ->where('name', PermissionName::SetDesignTicketPay->value)
            ->where('guard_name', 'web')
            ->delete();

        app(PermissionRegistrar::class)->forgetCachedPermissions();
    }
};
