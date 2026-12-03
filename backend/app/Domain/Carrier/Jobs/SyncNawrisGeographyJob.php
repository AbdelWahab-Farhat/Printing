<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Jobs;

use App\Domain\Carrier\CarrierService;
use App\Domain\Carrier\Models\NawrisGeographyRun;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Throwable;

/**
 * The geography sync off the request cycle and off the scheduler's own process.
 *
 * Takes the run's id, not the model, so a queued job never carries a stale copy. Never retried:
 * the run row records the failure, and tomorrow night simply tries again.
 *
 * **A killed job still leaves a failed run.** A real run makes one area call per linked city, each
 * with its own HTTP timeout, which is well past `queue:work`'s default 60 seconds. The worker
 * serving this queue needs `--timeout` of at least {@see $timeout}, and the connection's
 * `retry_after` must be above that, or the job is handed out again mid-run (NAWRIS-CHANGES.md
 * §10). When the worker does kill it, {@see failed()} marks the run, so it does not read
 * "running" forever.
 */
class SyncNawrisGeographyJob implements ShouldQueue
{
    use Queueable;

    public int $tries = 1;

    /** Seconds; below the sync lock's 900, so a hung run is killed before another may start. */
    public int $timeout = 600;

    public function __construct(private readonly int $runId) {}

    public function handle(CarrierService $carrier): void
    {
        $run = NawrisGeographyRun::query()->find($this->runId);

        if ($run === null || $run->status !== 'running') {
            return;
        }

        $carrier->runGeographySync($run);
    }

    /**
     * Called by the worker once it gives up on the job: a timeout, a crash, an exception.
     *
     * The run gets the Arabic reason the app shows, not the exception's own (English) words: the
     * queue has already reported and logged the exception itself. A run the service already
     * marked keeps its own reason, and a finished run stays finished:
     * {@see NawrisGeographyRun::markFailed()} only moves a run that is still running.
     */
    public function failed(?Throwable $exception): void
    {
        NawrisGeographyRun::query()->find($this->runId)?->markFailed(NawrisGeographyRun::STOPPED_UNFINISHED);
    }
}
