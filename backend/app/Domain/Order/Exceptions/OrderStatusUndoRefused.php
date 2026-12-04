<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Domain\Order\Enums\OrderStatus;
use App\Support\Exceptions\DomainException;

/**
 * «تراجع عن الحالة» will not take this order back, and why — ORDER-STATUS-UNDO.md §٢.
 *
 * Each refusal names its reason, so the button can say it before anybody taps.
 */
final class OrderStatusUndoRefused extends DomainException
{
    public static function because(string $reason): self
    {
        return new self($reason);
    }

    public static function statusChanged(OrderStatus $now): self
    {
        return new self("تغيّرت حالة الطلبية إلى «{$now->label()}» قبل التراجع — حدّث الشاشة وحاول من جديد");
    }

    public static function notFromHere(OrderStatus $status): self
    {
        return new self("لا يُتراجع عن «{$status->label()}» بهذا الزر");
    }

    public static function nothingBefore(): self
    {
        return new self('لا يذكر سجلّ الطلبية حالةً قبل هذه، فلا وجهةَ ترجع إليها');
    }

    public static function historyDisagrees(): self
    {
        return new self('سجلّ الطلبية لا يطابق حالتها الحالية، فلا يُعرف ما الذي يُتراجع عنه');
    }

    public static function olderMove(): self
    {
        return new self('هذه الخطوة سُجّلت قبل أن يحفظ النظام أثر كلّ خطوة، ولا يُعرف بدقّة ما الذي فعلته — صحّحها يدوياً');
    }

    public static function archived(): self
    {
        return new self('الطلبية مؤرشفة — استعِدها أولاً');
    }

    public static function instant(): self
    {
        return new self('الطلبيات الفورية لا يُتراجع عن حالتها بهذا الزر');
    }
}
