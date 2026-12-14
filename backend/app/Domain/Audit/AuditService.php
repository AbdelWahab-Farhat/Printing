<?php

declare(strict_types=1);

namespace App\Domain\Audit;

use App\Domain\Audit\Contracts\HasAuditTrail;
use App\Domain\Audit\Enums\AuditEvent;
use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Audit\Models\ActivityLog;
use App\Domain\Audit\Queries\ActivityFilters;
use App\Domain\Audit\Queries\ActivityListQuery;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

/**
 * The Audit module's public front door.
 *
 * Everything else asks here — no controller queries {@see ActivityLog} itself. The seam earns
 * its keep the day the trail moves somewhere a relational query cannot reach it: a separate
 * database once it outgrows this one, or an append-only store. Only this class would change.
 *
 * **There is no `record()` method, and that is the design.** Nothing calls the audit module to
 * write; models log themselves through {@see Concerns\Auditable}. A trail you have to remember
 * to write to is a trail with holes in exactly the places someone was in a hurry.
 *
 * Dependencies point *into* this module and never out of it. Audit knows the
 * {@see HasAuditTrail} interface; it does not know that a Product exists.
 */
class AuditService
{
    public function __construct(private readonly ActivityListQuery $listQuery) {}

    /**
     * Who created each of these records, by record id — the signed-in user on its `created`
     * entry. Records created by nobody signed in, or with no entry, are absent.
     *
     * @param  list<int>  $ids
     * @return array<int, int>
     */
    public function creatorsOf(AuditSubject $subject, array $ids): array
    {
        if ($ids === []) {
            return [];
        }

        return ActivityLog::query()
            ->where('subject_type', $subject->value)
            ->whereIn('subject_id', $ids)
            ->where('event', AuditEvent::Created->value)
            ->where('causer_type', AuditSubject::User->value)
            ->whereNotNull('causer_id')
            ->orderBy('id')
            ->get(['subject_id', 'causer_id'])
            ->mapWithKeys(fn (ActivityLog $entry): array => [(int) $entry->subject_id => (int) $entry->causer_id])
            ->all();
    }

    /**
     * One record's history — its own entries plus those of anything it owns.
     *
     * @return LengthAwarePaginator<int, ActivityLog>
     */
    public function paginateFor(HasAuditTrail $record, ActivityFilters $filters, int $perPage = 15): LengthAwarePaginator
    {
        return ($this->listQuery)($record->auditTrailSubjects(), $filters, $perPage);
    }

    /**
     * How many entries of each kind one record's history holds.
     *
     * Sent beside the page so a history screen's filter chips can say what tapping each one
     * would give. Counting on the client would be a lie the moment the trail is longer than a
     * page — which, for a customer of any age, it always is.
     *
     * @return array<string, int>
     */
    public function eventCountsFor(HasAuditTrail $record, ActivityFilters $filters): array
    {
        return $this->listQuery->countsByEvent($record->auditTrailSubjects(), $filters);
    }

    /**
     * The fields one record's history has something to say about — what its field search offers.
     *
     * @return list<AuditField>
     */
    public function fieldsFor(HasAuditTrail $record): array
    {
        return $this->listQuery->fieldsIn($record->auditTrailSubjects());
    }

    /**
     * Everything that has happened, newest first.
     *
     * @return LengthAwarePaginator<int, ActivityLog>
     */
    public function paginate(ActivityFilters $filters, int $perPage = 15): LengthAwarePaginator
    {
        return ($this->listQuery)(null, $filters, $perPage);
    }
}
