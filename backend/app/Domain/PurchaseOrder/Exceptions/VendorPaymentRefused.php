<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Exceptions;

use App\Support\Exceptions\DomainException;

final class VendorPaymentRefused extends DomainException
{
    public function __construct(string $message, private readonly ?string $field = null)
    {
        parent::__construct($message);
    }

    public static function orderOfAnotherVendor(string $code): self
    {
        return new self("أمر الشراء {$code} ليس لهذا المورد", 'purchase_order_id');
    }

    /** A row in one currency on an order in the other — USD-ACCOUNTS.md §٦. */
    public static function notTheOrdersCurrency(string $code, string $currency): self
    {
        return new self("أمر الشراء {$code} بال{$currency} — يُدفع ويُخصم عليه بعملته", 'currency');
    }

    public static function orderCancelled(string $code): self
    {
        return new self("أمر الشراء {$code} ملغى — لا يُدفع عليه", 'purchase_order_id');
    }

    public static function exceedsOrder(string $code, string $remaining): self
    {
        return new self("المتبقي على أمر الشراء {$code} هو {$remaining} — لا يُدفع مقدّماً", 'amount');
    }

    public static function exceedsOwed(string $vendor, string $owed): self
    {
        return new self("المستحق للمورد «{$vendor}» هو {$owed} — لا يُدفع مقدّماً", 'amount');
    }

    /** The cap bites because a vendor still owes the company a refund on an order. */
    public static function refundDueFirst(string $code, string $due): self
    {
        return new self("لنا عند المورد {$due} على أمر الشراء {$code} — سجّل الاسترداد أولاً", 'amount');
    }

    /** The order itself is the one the vendor owes a refund on — paying it is the wrong move. */
    public static function refundDueOnThisOrder(string $code, string $due): self
    {
        return new self("لنا عند المورد {$due} على أمر الشراء {$code} — سجّل الاسترداد بدل الدفع", 'amount');
    }

    public static function refundNeedsOrder(): self
    {
        return new self('الاسترداد يكون على أمر شراء — اختر الأمر الذي رُجعت منه البضاعة', 'purchase_order_id');
    }

    public static function refundExceedsDue(string $code, string $due): self
    {
        return new self("المسترد على أمر الشراء {$code} لا يتجاوز {$due}", 'amount');
    }

    public static function alreadyCounted(string $code): self
    {
        return new self("أمر الشراء {$code} محسوبٌ دينه للمورد من قبل");
    }

    public static function nothingToCount(string $code): self
    {
        return new self("أمر الشراء {$code} ملغى أو بلا تكلفة — لا دَين فيه يُحسب");
    }

    public static function debtAlreadyPaid(string $owed): self
    {
        return new self("المستحق للمورد الآن {$owed} — عكس هذا الدَّين يجعل ما دُفع له مقدّماً. اعكس الدفعات أولاً");
    }

    public static function cannotBeReversed(): self
    {
        return new self('هذه الحركة لا تُعكس — هي عكسٌ لغيرها أو معكوسة من قبل');
    }

    public static function notThisVendors(): self
    {
        return new self('هذه الدفعة ليست لهذا المورد');
    }

    public function fieldErrors(): array
    {
        return $this->field === null ? [] : [$this->field => [$this->getMessage()]];
    }
}
