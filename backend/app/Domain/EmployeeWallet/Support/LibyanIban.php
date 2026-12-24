<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Support;

/**
 * A Libyan IBAN: `LY`, two check digits, then 21 more.
 *
 * The twin of `libyan_iban.dart` in the staff app. The two are kept identical on purpose: a
 * number the phone accepts and the server refuses is a form nobody can finish.
 */
final class LibyanIban
{
    private const DOTS = '••••';

    /**
     * What somebody typed or pasted, as the bank writes it: no spaces, dashes or invisible
     * direction marks, Latin digits, upper case.
     */
    public static function normalize(string $written): string
    {
        $latin = strtr($written, array_combine(
            mb_str_split('٠١٢٣٤٥٦٧٨٩۰۱۲۳۴۵۶۷۸۹'),
            [...range('0', '9'), ...range('0', '9')],
        ));

        // \p{Z} is every kind of space, \p{C} the control and direction marks a copy carries.
        return mb_strtoupper((string) preg_replace('/[\p{Z}\p{C}\-]+/u', '', $latin));
    }

    /** Expects what {@see normalize()} returns. */
    public static function isValid(string $iban): bool
    {
        if (preg_match('/^LY\d{23}$/D', $iban) !== 1) {
            return false;
        }

        // ISO 13616: the first four move to the end, letters become numbers (L = 21, Y = 34), and
        // the whole is 1 modulo 97. Digit by digit, because the number does not fit an integer.
        $digits = substr($iban, 4).'2134'.substr($iban, 2, 2);
        $remainder = 0;

        foreach (str_split($digits) as $digit) {
            $remainder = ($remainder * 10 + (int) $digit) % 97;
        }

        return $remainder === 1;
    }

    /**
     * Enough to recognise an account, not enough to pay it: «LY83 •••• 0361». A plain account
     * number has no country and check digits to show, so only its end stays, and a short one shows
     * less of it.
     */
    public static function mask(string $number): string
    {
        $length = mb_strlen($number);

        if ($length < 6) {
            return self::DOTS;
        }

        $end = mb_substr($number, $length < 9 ? -2 : -4);

        return self::isValid($number)
            ? mb_substr($number, 0, 4).' '.self::DOTS.' '.$end
            : self::DOTS.' '.$end;
    }

    /**
     * The same change set with one column masked on both sides — for the audit trail.
     *
     * Applied after the diff, so a change the mask hides still leaves its row.
     *
     * @param  array<string, mixed>  $changes  `attributes` and `old`, as the activity log builds them
     * @return array<string, mixed>
     */
    public static function maskChanges(array $changes, string $column): array
    {
        foreach (['attributes', 'old'] as $side) {
            if (is_string($changes[$side][$column] ?? null)) {
                $changes[$side][$column] = self::mask($changes[$side][$column]);
            }
        }

        return $changes;
    }
}
