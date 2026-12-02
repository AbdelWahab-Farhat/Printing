<?php

declare(strict_types=1);

namespace App\Domain\Order\Support;

/**
 * What changed between the prices someone last saw and the prices now — the one comparison
 * behind the home screen's card, the notification and the admin's "seen / not seen" list
 * (INSTANT-PRICES-HANDOVER.md §4.5; spec §5).
 *
 * - A size changed when it was seen at another price. Only those sizes carry a previous price.
 * - A size is new when it was not in what was seen; a whole product is new when nothing was.
 * - `previous` is the range of the seen prices of today's sizes, given only when a price changed.
 * - A price back to what was seen is no change at all.
 */
final readonly class InstantPriceComparison
{
    /**
     * @param  array{min: string, max: string}  $price
     * @param  array{min: string, max: string}|null  $previous
     * @param  array<int, array{previous_price: ?string, is_new: bool}>  $sizes  by size id
     * @param  list<int>  $changedSizeIds
     * @param  list<int>  $newSizeIds
     */
    private function __construct(
        public bool $isNew,
        public array $price,
        public ?array $previous,
        public ?string $alert,
        public array $sizes,
        public array $changedSizeIds,
        public array $newSizeIds,
    ) {}

    public static function between(?InstantPriceSnapshot $seen, InstantPriceSnapshot $current): self
    {
        $isNew = $seen === null;
        $sizes = [];
        $before = [];
        $changed = [];
        $added = [];

        foreach ($current->sizes as $size) {
            $seenPrice = $seen?->priceOf($size['id']);
            $previousPrice = $seenPrice !== null && bccomp($seenPrice, $size['price'], 3) !== 0 ? $seenPrice : null;
            $sizeIsNew = ! $isNew && $seenPrice === null;

            if ($seenPrice !== null) {
                $before[] = $seenPrice;
            }

            if ($previousPrice !== null) {
                $changed[] = $size['id'];
            }

            if ($sizeIsNew) {
                $added[] = $size['id'];
            }

            $sizes[$size['id']] = ['previous_price' => $previousPrice, 'is_new' => $sizeIsNew];
        }

        $now = array_column($current->sizes, 'price');

        return new self(
            $isNew,
            self::range($now),
            $changed === [] ? null : self::range($before),
            InstantPriceAlert::for(self::allEqual($before), self::allEqual($now), count($changed)),
            $sizes,
            $changed,
            $added,
        );
    }

    /** Something the employee has not seen: a price, a size or the whole product. */
    public function needsAcknowledgement(): bool
    {
        return $this->isNew || $this->changedSizeIds !== [] || $this->newSizeIds !== [];
    }

    public function isUniform(): bool
    {
        return bccomp($this->price['min'], $this->price['max'], 3) === 0;
    }

    /**
     * @param  list<string>  $prices  never empty
     * @return array{min: string, max: string}
     */
    private static function range(array $prices): array
    {
        usort($prices, fn (string $a, string $b): int => bccomp($a, $b, 3));

        return ['min' => $prices[0], 'max' => $prices[count($prices) - 1]];
    }

    /**
     * @param  list<string>  $prices
     */
    private static function allEqual(array $prices): bool
    {
        return count(array_unique($prices)) <= 1;
    }
}
