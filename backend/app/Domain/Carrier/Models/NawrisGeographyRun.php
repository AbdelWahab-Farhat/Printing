<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Models;

use App\Domain\Carrier\Enums\NawrisGeographyTrigger;
use App\Domain\Identity\Models\User;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * One pass of the geography sync: who or what started it, and what it found.
 *
 * **Deliberately neither `Auditable` nor `SoftDeletes`**, and listed in
 * `ModelConventionsTest::NOT_A_BUSINESS_RECORD`. It is a log of one run, the same kind of record
 * as the webhook log: the changes it produced are the business records, and they are audited.
 */
#[Fillable([])]
class NawrisGeographyRun extends Model
{
    /** The reason recorded on a run that stopped without saying why. */
    public const STOPPED_UNFINISHED = 'توقفت المزامنة دون أن تكتمل';

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'trigger' => NawrisGeographyTrigger::class,
            'dry_run' => 'boolean',
            'report' => 'array',
            'started_at' => 'datetime',
            'finished_at' => 'datetime',
        ];
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * @return HasMany<NawrisGeographyChange, $this>
     */
    public function changes(): HasMany
    {
        return $this->hasMany(NawrisGeographyChange::class, 'run_id');
    }

    /**
     * Records the report of a run that got to the end.
     *
     * **Not limited to a `running` run, on purpose.** It is only called once the changes are
     * committed, so "finished" is the truth even for a slow run the 15-minute sweep already
     * marked failed: the report then says what was written.
     *
     * @param  array<string, mixed>  $report
     */
    public function markFinished(array $report): void
    {
        $this->forceFill([
            'status' => 'finished',
            'report' => $report,
            'finished_at' => now(),
        ])->save();
    }

    /**
     * Records why a run stopped, **only if it is still `running`**.
     *
     * Several paths can report one failure (the service's rescue, then the queue's `failed()`),
     * and a late one must neither replace the first reason nor turn a finished run into a failed
     * one. The check and the write are one statement, so two of them cannot both pass it.
     */
    public function markFailed(string $error): void
    {
        $moved = static::query()
            ->whereKey($this->getKey())
            ->where('status', 'running')
            ->update([
                'status' => 'failed',
                'error' => mb_substr($error, 0, 500),
                'finished_at' => now(),
            ]);

        if ($moved > 0) {
            $this->refresh();
        }
    }
}
