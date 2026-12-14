<?php

declare(strict_types=1);

namespace App\Domain\Reporting\Queries;

use Illuminate\Support\Carbon;

final readonly class ProfitAndLossFilters
{
    public function __construct(
        public Carbon $from,
        public Carbon $to,
    ) {}

    /**
     * @param  array<string, mixed>  $validated
     */
    public static function fromArray(array $validated): self
    {
        return new self(
            from: Carbon::parse((string) $validated['from'])->startOfDay(),
            // Inclusive: a report for "today" should carry everything recognised today, not stop
            // at midnight.
            to: Carbon::parse((string) $validated['to'])->endOfDay(),
        );
    }

    /**
     * The period this one is compared with.
     *
     * Whole calendar months are compared with as many whole months just before them, so March
     * is compared with February, not with the 31 days before March 1. Any other range is
     * compared with the same number of days ending the day before it starts.
     */
    public function previous(): self
    {
        $wholeMonths = $this->from->day === 1 && $this->to->isSameDay($this->to->copy()->endOfMonth());

        if ($wholeMonths) {
            $months = ($this->to->year - $this->from->year) * 12 + $this->to->month - $this->from->month + 1;

            return new self(
                from: $this->from->copy()->subMonthsNoOverflow($months)->startOfDay(),
                to: $this->from->copy()->subDay()->endOfDay(),
            );
        }

        $days = (int) $this->from->copy()->startOfDay()->diffInDays($this->to->copy()->startOfDay()) + 1;

        return new self(
            from: $this->from->copy()->subDays($days)->startOfDay(),
            to: $this->from->copy()->subDay()->endOfDay(),
        );
    }
}
