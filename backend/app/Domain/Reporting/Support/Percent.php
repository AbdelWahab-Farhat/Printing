<?php

declare(strict_types=1);

namespace App\Domain\Reporting\Support;

/**
 * Percentages for the reports, as decimal strings to one place («65.7»), rounded half away from
 * zero. Null wherever the figure divided by is zero: no percentage describes that, and a 0 or
 * an infinity would each say something false.
 */
final class Percent
{
    /** [part] as a percentage of [whole]: a margin, or a share. */
    public static function of(string $part, string $whole): ?string
    {
        if (bccomp($whole, '0', 8) === 0) {
            return null;
        }

        return self::oneDecimal(bcdiv(bcmul($part, '100', 8), $whole, 8));
    }

    /**
     * How far [now] moved from [before], as a percentage of the size of [before].
     *
     * Divided by the size, not the signed figure, so the sign always says which way it went: a
     * loss of 50 that became a profit of 25 is +150, not −150.
     */
    public static function change(string $now, string $before): ?string
    {
        if (bccomp($before, '0', 8) === 0) {
            return null;
        }

        $size = ltrim($before, '-');

        return self::oneDecimal(bcdiv(bcmul(bcsub($now, $before, 8), '100', 8), $size, 8));
    }

    private static function oneDecimal(string $value): string
    {
        // bcadd truncates to the scale, so adding half a unit first rounds half away from zero.
        $half = bccomp($value, '0', 8) < 0 ? '-0.05' : '0.05';
        $rounded = bcadd($value, $half, 1);

        return $rounded === '-0.0' ? '0.0' : $rounded;
    }
}
