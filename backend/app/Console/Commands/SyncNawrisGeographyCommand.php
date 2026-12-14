<?php

declare(strict_types=1);

namespace App\Console\Commands;

use App\Domain\Carrier\CarrierService;
use App\Domain\Carrier\Enums\NawrisGeographyTrigger;
use App\Domain\Carrier\Models\NawrisGeographyRun;
use Illuminate\Console\Command;

/**
 * Compares Nawris's governments and areas with our cities and regions, now, in this process.
 *
 * **Synchronous on purpose.** Somebody at a terminal wants the answer on the screen, not a queued
 * job to go and find. The nightly run uses the queue; this one calls the same code directly.
 *
 * `nawris:map-geography` is kept as an alias because the deploy notes still say that name.
 * `--dry-run` prints the same report and writes nothing but the run's own log row.
 *
 * **Nothing is caught here.** A failure is already recorded on the run by the service and
 * rethrown, and artisan prints the Arabic message the exception carries.
 */
class SyncNawrisGeographyCommand extends Command
{
    protected $signature = 'nawris:sync-geography {--dry-run : Report what would change without writing it}';

    protected $description = 'Sync our cities and regions with Nawris governments and areas';

    /** @var list<string> */
    protected $aliases = ['nawris:map-geography'];

    public function handle(CarrierService $carrier): int
    {
        $preview = (bool) $this->option('dry-run');

        $run = $carrier->startGeographyRun(NawrisGeographyTrigger::Console, $preview, null);

        $run = $carrier->runGeographySync($run);

        // The service marks a run it could not start (the lock was held) failed without throwing.
        if ($run->status === 'failed') {
            $this->error((string) $run->error);

            return self::FAILURE;
        }

        $this->print($run, $preview);

        return self::SUCCESS;
    }

    private function print(NawrisGeographyRun $run, bool $preview): void
    {
        $report = (array) $run->report;
        $findings = (array) ($report['findings'] ?? []);

        $this->line($preview ? 'معاينة — لم يُكتب شيء:' : 'تم التحديث:');
        $this->line("  طُبّق: {$report['applied']}   بانتظار المراجعة: {$report['pending']}   أُلغي: {$report['superseded']}");

        $guesses = array_values(array_filter(
            $findings,
            fn (array $finding): bool => in_array($finding['kind'], ['city_proposed', 'region_proposed'], true),
        ));

        // **Printed before the to-do lists, and deliberately loud.** These are guesses: names
        // matched a letter or two away. An unread guess on a city is a parcel in the wrong town.
        if ($guesses !== []) {
            $this->newLine();
            $this->warn('مطابقات تقريبية — راجعها ('.count($guesses).'):');
            $this->line('  اسمنا ← اسمهم. هذه تخمينات لا حقائق، وتنتظر قرارك في شاشة المراجعة.');

            foreach ($guesses as $guess) {
                $ours = $guess['region_name'] ?? $guess['city_name'];
                $this->line('  - '.$ours.' ← '.$guess['new_name']);
            }
        }

        if (($report['skipped_cities'] ?? []) !== []) {
            $this->newLine();
            $this->warn('مدن تخطّيناها لأن قائمة مناطقها وصلت فارغة ('.count($report['skipped_cities']).'):');

            foreach ($report['skipped_cities'] as $name) {
                $this->line('  - '.$name);
            }
        }

        foreach ([
            'مدن لا مقابل لها عندهم' => $report['unmatched_cities'] ?? [],
            'مناطق لا مقابل لها عندهم' => $report['unmatched_regions'] ?? [],
        ] as $heading => $names) {
            if ($names === []) {
                continue;
            }

            $this->newLine();
            $this->warn($heading.' ('.count($names).'):');

            foreach ($names as $name) {
                $this->line('  - '.$name);
            }
        }
    }
}
