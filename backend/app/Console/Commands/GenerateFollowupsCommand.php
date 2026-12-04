<?php

declare(strict_types=1);

namespace App\Console\Commands;

use App\Domain\Followup\FollowupService;
use Illuminate\Console\Command;

/**
 * Makes today's follow-up tasks — every morning at 07:00 Tripoli (CUSTOMER-FOLLOWUP-PLAN.md D14).
 *
 * Safe to run again: a second run the same day makes nothing new. It writes only follow-up tasks
 * and sends nothing to anybody.
 */
class GenerateFollowupsCommand extends Command
{
    protected $signature = 'followups:generate';

    protected $description = 'Make today\'s customer follow-up tasks';

    public function handle(FollowupService $followups): int
    {
        $result = $followups->generate();

        $this->info(sprintf(
            'delivered: %d, lapsed: %d, reassigned: %d, closed: %d',
            $result['delivered'],
            $result['lapsed'],
            $result['reassigned'],
            $result['cancelled'],
        ));

        return self::SUCCESS;
    }
}
