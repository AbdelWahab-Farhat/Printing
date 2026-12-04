<?php

declare(strict_types=1);

namespace App\Domain\Followup\Queries;

use App\Domain\Followup\Enums\FollowupStatus;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Support\FollowupCalendar;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;

/**
 * Who gets a daily list: active employees holding `customer_followups.work`, directly or through a
 * role (D6). Any number of them — the plan's two are an example.
 *
 * Asked of the permission tables, not of the gate: administrators pass every gate through
 * `Gate::before`, and a list handed to everybody who passes would hand the owner tasks too.
 */
final class FollowupWorkers
{
    /**
     * @return list<int>
     */
    public function ids(): array
    {
        return $this->query()->pluck('users.id')->map(fn ($id): int => (int) $id)->values()->all();
    }

    public function isWorker(?User $user): bool
    {
        return $user !== null && in_array((int) $user->id, $this->ids(), true);
    }

    /**
     * The workers with today's load — «موظفو المتابعة» and the reassign pickers: open tasks due
     * on or before `$today`, those of them already late, and the tasks each closed today.
     *
     * @return Collection<int, User>
     */
    public function withLoad(string $today): Collection
    {
        $open = fn () => CustomerFollowup::query()->open()
            ->whereColumn('customer_followups.assignee_id', 'users.id');

        return $this->query()
            ->select(['users.id', 'users.name', 'users.employee_code'])
            ->selectSub(
                $open()->whereDate('due_on', '<=', $today)->selectRaw('count(*)')->toBase(),
                'open_followups',
            )
            ->selectSub(
                $open()->whereDate('due_on', '<', $today)->selectRaw('count(*)')->toBase(),
                'late_followups',
            )
            ->selectSub(
                CustomerFollowup::query()
                    ->whereColumn('customer_followups.closed_by', 'users.id')
                    ->where('status', FollowupStatus::Done->value)
                    ->where('closed_at', '>=', FollowupCalendar::startOf($today))
                    ->selectRaw('count(*)')
                    ->toBase(),
                'done_today',
            )
            ->orderBy('users.name')
            ->get();
    }

    /**
     * @return Builder<User>
     */
    private function query(): Builder
    {
        $permission = PermissionName::WorkCustomerFollowups->value;

        $direct = DB::table('model_has_permissions')
            ->join('permissions', 'permissions.id', '=', 'model_has_permissions.permission_id')
            ->where('permissions.name', $permission)
            ->where('model_has_permissions.model_type', (new User)->getMorphClass())
            ->select('model_has_permissions.model_id');

        $viaRole = DB::table('model_has_roles')
            ->join('role_has_permissions', 'role_has_permissions.role_id', '=', 'model_has_roles.role_id')
            ->join('permissions', 'permissions.id', '=', 'role_has_permissions.permission_id')
            ->where('permissions.name', $permission)
            ->where('model_has_roles.model_type', (new User)->getMorphClass())
            ->select('model_has_roles.model_id');

        return User::query()
            ->where('users.is_active', true)
            ->where(fn ($query) => $query->whereIn('users.id', $direct)->orWhereIn('users.id', $viaRole))
            ->orderBy('users.id');
    }
}
