<?php

declare(strict_types=1);

namespace App\Domain\Followup\Support;

use Carbon\CarbonImmutable;

/**
 * Business days for follow-up — Tripoli dates, and the off days of {@see FollowupPolicy}.
 *
 * Dates are `Y-m-d` strings in the business zone; instants for SQL are converted to UTC here,
 * the way `EmployeeWallet\Support\BusinessDay` does for its own context.
 */
final class FollowupCalendar
{
    /** Today in Tripoli. */
    public static function today(): string
    {
        return CarbonImmutable::now(self::zone())->toDateString();
    }

    /** The first instant of a business day, in UTC. */
    public static function startOf(string $date): CarbonImmutable
    {
        return CarbonImmutable::parse($date, self::zone())->startOfDay()->utc();
    }

    public static function addDays(string $date, int $days): string
    {
        return CarbonImmutable::parse($date)->addDays($days)->toDateString();
    }

    /** A Tripoli date for an instant. */
    public static function dateOf(CarbonImmutable $instant): string
    {
        return $instant->setTimezone(self::zone())->toDateString();
    }

    /**
     * @param  list<int>  $offDays
     */
    public static function isOffDay(string $date, array $offDays): bool
    {
        return in_array(CarbonImmutable::parse($date)->isoWeekday(), $offDays, true);
    }

    /**
     * The day itself, or the first working day after it (D15: a Friday callback shows Saturday).
     *
     * @param  list<int>  $offDays
     */
    public static function onOrAfterWorkingDay(string $date, array $offDays): string
    {
        // Seven off days would loop forever; the settings screen refuses that, and this stops
        // after a week regardless.
        for ($i = 0; $i < 7 && self::isOffDay($date, $offDays); $i++) {
            $date = self::addDays($date, 1);
        }

        return $date;
    }

    /**
     * The working day after `$date` — where a «لم يرد» task goes (D8).
     *
     * @param  list<int>  $offDays
     */
    public static function nextWorkingDay(string $date, array $offDays): string
    {
        return self::onOrAfterWorkingDay(self::addDays($date, 1), $offDays);
    }

    private static function zone(): string
    {
        return (string) config('app.business_timezone', 'Africa/Tripoli');
    }
}
