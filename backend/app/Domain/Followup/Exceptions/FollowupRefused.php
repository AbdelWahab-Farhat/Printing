<?php

declare(strict_types=1);

namespace App\Domain\Followup\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * A follow-up write that the rules refuse — each case its own Arabic sentence, 422.
 */
final class FollowupRefused extends DomainException
{
    public static function taskIsClosed(): self
    {
        return new self('هذه المهمة مغلقة. سجّل التواصل من ملف العميل');
    }

    public static function callbackRequired(): self
    {
        return new self('حدّد موعد المتابعة');
    }

    public static function callbackNotAllowed(): self
    {
        return new self('لا يُحدَّد موعد متابعة مع هذه النتيجة');
    }

    public static function callbackMustBeAhead(): self
    {
        return new self('موعد المتابعة يكون من الغد فصاعداً، وخلال سنة');
    }

    public static function customerOptedOut(): self
    {
        return new self('العميل لا يرغب بالتواصل، فلا يُحدَّد له موعد متابعة');
    }

    public static function notAWorker(): self
    {
        return new self('هذا الموظف لا يملك صلاحية تنفيذ مهام المتابعة');
    }

    public static function orderNeedsOrderCreated(): self
    {
        return new self('تُربط الطلبية مع نتيجة «تم إنشاء طلب» فقط');
    }

    public static function orderNotLinkable(): self
    {
        return new self('لا يمكن ربط هذه الطلبية: ليست لهذا العميل، أو قديمة، أو ملغاة، أو مرتبطة بتواصل آخر');
    }

    public static function everyDayIsOff(): self
    {
        return new self('لا بدّ من يوم عمل واحد على الأقل في الأسبوع');
    }
}
