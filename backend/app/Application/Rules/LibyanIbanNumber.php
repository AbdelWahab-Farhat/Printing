<?php

declare(strict_types=1);

namespace App\Application\Rules;

use App\Domain\EmployeeWallet\Support\LibyanIban;
use Closure;
use Illuminate\Contracts\Validation\ValidationRule;

/**
 * A Libyan IBAN whose check digits add up, so a mistyped digit is caught while its owner is still
 * looking at it and not after the transfer has gone somewhere else.
 */
final class LibyanIbanNumber implements ValidationRule
{
    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if (! is_string($value) || ! LibyanIban::isValid(LibyanIban::normalize($value))) {
            $fail('رقم الآيبان غير صحيح — يبدأ بـ LY ويتبعه 23 رقماً');
        }
    }
}
