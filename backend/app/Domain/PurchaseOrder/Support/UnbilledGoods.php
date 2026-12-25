<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Support;

use App\Domain\PurchaseOrder\Models\PurchaseOrder;

/**
 * What arrived beyond the vendor's bill and has not gone back yet — goods a return brings no
 * money for. PURCHASE-ORDER-RETURNS.md §4, "The vendor sent more than was ordered".
 *
 * **Two limits, and both hold.** A line's own surplus says which units may be free: returning
 * billed goods is refunded even while another line is over-shipped. The order's surplus says how
 * much of that is really free: 15 extra of one size against 15 missing of another at the same
 * price is a swap the bill paid for, so nothing there is unbilled.
 *
 * Worked out from the standing returns alone, so undoing a return gives its units back their place.
 */
final readonly class UnbilledGoods
{
    /**
     * @param  string  $value  Two places, in the order's currency.
     * @param  array<int, string>  $quantities  Every line's own surplus still here, by line id.
     */
    private function __construct(
        public string $value,
        public array $quantities,
    ) {}

    public static function leftOn(PurchaseOrder $order): self
    {
        $surplusValue = '0';
        $returnedValue = '0';
        $quantities = [];

        foreach ($order->items()->with('standingReturnItems')->get() as $item) {
            $price = $item->billedUnitPrice();
            $surplus = bcsub((string) $item->quantity_received, (string) $item->quantity_ordered, 3);
            // Signed on purpose: a short line takes off what a surplus one adds.
            $surplusValue = bcadd($surplusValue, bcmul($surplus, $price, 11), 11);

            $own = bccomp($surplus, '0', 3) > 0 ? $surplus : '0';
            $returned = '0';

            foreach ($item->standingReturnItems as $line) {
                $returned = bcadd($returned, (string) $line->quantity, 3);
            }

            $free = self::least($returned, $own);
            $returnedValue = bcadd($returnedValue, bcmul($free, $price, 11), 11);
            $quantities[(int) $item->getKey()] = bcsub($own, $free, 3);
        }

        $left = bcsub($surplusValue, $returnedValue, 11);

        return new self(bccomp($left, '0', 11) > 0 ? Money::round($left) : '0.00', $quantities);
    }

    /**
     * How much of each returned line is unbilled, in money. What the app's preview works out too.
     *
     * @param  array<int, array{quantity: string, unit_price: string}>  $lines  By line id.
     * @return array<int, string>
     */
    public function within(array $lines): array
    {
        $worth = [];

        foreach ($lines as $itemId => $line) {
            $free = self::least($line['quantity'], $this->quantities[$itemId] ?? '0');
            $worth[$itemId] = Money::round(bcmul($free, $line['unit_price'], 11));
        }

        if (bccomp(Money::sum(...array_values($worth)), $this->value, 2) <= 0) {
            return $worth;
        }

        return LargestRemainder::splitMoney($this->value, $worth);
    }

    private static function least(string $a, string $b): string
    {
        return bccomp($a, $b, 3) <= 0 ? $a : $b;
    }
}
