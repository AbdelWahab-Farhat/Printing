<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Exceptions;

use App\Support\Exceptions\DomainException;

/** A request that was decided, or somebody tried to delete, stays as it is: it is the record. */
final class WithdrawalRequestIsPermanent extends DomainException
{
    public static function alreadyClosed(): self
    {
        return new self('طلب السحب المغلق لا يُعدَّل');
    }

    public static function cannotBeDeleted(): self
    {
        return new self('طلبات السحب لا تُحذف — يمكن إلغاء الطلب المعلّق');
    }
}
