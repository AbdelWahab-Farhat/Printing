<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * A hand-back to the vendor that the rules do not allow. PURCHASE-ORDER-RETURNS.md §3.
 */
final class PurchaseReturnRefused extends DomainException
{
    public function __construct(string $message, private readonly ?string $field = null)
    {
        parent::__construct($message);
    }

    public static function notReceived(): self
    {
        return new self('لا يُرجَع من أمر شراء لم يكتمل استلامه', 'status');
    }

    public static function predatesTreasury(): self
    {
        return new self('أمر الشراء هذا سابق للنظام المالي — لا يُسجَّل عليه مرتجع', 'status');
    }

    public static function lineNotOnOrder(int $id): self
    {
        return new self("البند {$id} ليس من هذا الأمر", 'lines');
    }

    /** An older investor deal's goods. The fund's own can go back. */
    public static function lineFunded(string $item): self
    {
        return new self("«{$item}» ممول من صفقة مستثمر — لا يُرجَع", 'lines');
    }

    public static function moreThanOnShelf(string $item, string $left): self
    {
        return new self("المتبقي من «{$item}» على هذه الشحنة في المخزن هو {$left}", 'lines');
    }

    public static function nothingToReturn(): self
    {
        return new self('اختر كمية للإرجاع من بند واحد على الأقل', 'lines');
    }

    public static function amountAboveCap(string $cap): self
    {
        return new self("أكثر ما يُسترد هو {$cap}", 'amount');
    }

    /** Cash taken in with the return beyond what the return leaves the vendor owing back. */
    public static function cashRefundExceedsDue(string $due): self
    {
        return bccomp($due, '0', 2) === 0
            ? new self('هذا المرتجع يُنقص الدين فقط — لا يُسترد عليه نقد', 'cash_refund.amount')
            : new self("أكثر ما يُسترد نقداً مع هذا المرتجع هو {$due}", 'cash_refund.amount');
    }

    public static function alreadyReversed(): self
    {
        return new self('هذا المرتجع تم التراجع عنه من قبل', 'return');
    }

    public static function refundDependsOnIt(string $refunded): self
    {
        return new self("سُجّل استرداد نقدي بمبلغ {$refunded} على هذا الأمر — تراجع عنه أولاً", 'return');
    }

    /** The returned units would come back at a cost they never carried. */
    public static function expenseLandedSince(): self
    {
        return new self('سُجّل مصروف على بضاعة هذا الأمر بعد المرتجع — تراجع عن المصروف أولاً', 'return');
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function fieldErrors(): array
    {
        return $this->field === null ? [] : [$this->field => [$this->getMessage()]];
    }
}
