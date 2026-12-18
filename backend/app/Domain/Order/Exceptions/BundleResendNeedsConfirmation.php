<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Domain\Order\Models\Order;
use App\Support\Exceptions\DomainException;
use App\Support\Exceptions\ProvidesApiFailureData;

/**
 * A change to a bundle's address that would move orders waiting at the counter to «إعادة إرسال»,
 * sent without the yes that says the clerk knows.
 *
 * Refused before anything is written. The app shows the orders named in `data.orders` and sends
 * the same request again with `confirm_bundle_resend: true`.
 */
final class BundleResendNeedsConfirmation extends DomainException implements ProvidesApiFailureData
{
    /** The stable reason the app switches on; the Arabic text may be reworded, this may not. */
    public const REASON = 'bundle_resend_needs_confirmation';

    /**
     * @param  list<array{id: int, code: string}>  $orders
     */
    private function __construct(string $message, private readonly array $orders)
    {
        parent::__construct($message);
    }

    /**
     * @param  list<Order>  $orders
     */
    public static function make(array $orders): self
    {
        $codes = implode('، ', array_map(fn (Order $order): string => (string) $order->code, $orders));

        return new self(
            "تغيير العنوان سينقل هذه الطلبيات من «استلام مكتب» إلى «إعادة إرسال»: {$codes}",
            array_map(fn (Order $order): array => ['id' => (int) $order->getKey(), 'code' => (string) $order->code], $orders),
        );
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function fieldErrors(): array
    {
        return ['confirm_bundle_resend' => [$this->getMessage()]];
    }

    /**
     * @return array{reason: string, orders: list<array{id: int, code: string}>}
     */
    public function failureData(): array
    {
        return ['reason' => self::REASON, 'orders' => $this->orders];
    }
}
