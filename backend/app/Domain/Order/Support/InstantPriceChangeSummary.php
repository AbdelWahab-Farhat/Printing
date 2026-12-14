<?php

declare(strict_types=1);

namespace App\Domain\Order\Support;

use App\Domain\Catalog\Enums\PricingUnit;
use App\Support\DecimalText;

/**
 * One line saying what a price change was, for a notification (spec §6: the product, the size
 * when it matters, the old and the new price, and the unit).
 *
 * - one price for every size, changed: «أكياس شحن سادة: 32 ← 36 د.ل للكيلو»
 * - one size changed: «أكياس شحن سادة — إكسترا: 36 ← 40 د.ل للكيلو»
 * - more: «أكياس شحن سادة: تم تحديث أسعار 3 مقاسات»
 * - a new product: «أكياس يد داخلية: صنف جديد — 45 د.ل للكيلو»
 * - a new size: «أكياس شحن سادة: مقاس جديد — جامبو»
 *
 * Null when there is nothing anyone needs to read — a size taken off sale, a price put back.
 */
final class InstantPriceChangeSummary
{
    public static function sentence(string $productName, InstantPriceSnapshot $current, InstantPriceComparison $change): ?string
    {
        $unit = PricingUnit::from($current->unit);
        $per = 'د.ل '.self::per($unit);

        if ($change->isNew) {
            $price = $change->isUniform()
                ? DecimalText::trim($change->price['min'])
                : DecimalText::trim($change->price['min']).'–'.DecimalText::trim($change->price['max']);

            return "{$productName}: صنف جديد — {$price} {$per}";
        }

        if ($change->changedSizeIds === []) {
            if ($change->newSizeIds === []) {
                return null;
            }

            $labels = array_map(
                fn (array $size): string => $size['label'],
                array_values(array_filter($current->sizes, fn (array $size): bool => in_array($size['id'], $change->newSizeIds, true))),
            );

            return count($labels) === 1
                ? "{$productName}: مقاس جديد — {$labels[0]}"
                : "{$productName}: مقاسات جديدة — ".implode('، ', $labels);
        }

        // One price before, one price now.
        if ($change->previous !== null && $change->isUniform()
            && bccomp($change->previous['min'], $change->previous['max'], 3) === 0) {
            return "{$productName}: ".DecimalText::trim($change->previous['min']).' ← '.DecimalText::trim($change->price['min'])." {$per}";
        }

        if (count($change->changedSizeIds) === 1 && $change->isUniform() === false) {
            $id = $change->changedSizeIds[0];
            $size = array_values(array_filter($current->sizes, fn (array $size): bool => $size['id'] === $id))[0];
            $old = (string) $change->sizes[$id]['previous_price'];

            return "{$productName} — {$size['label']}: ".DecimalText::trim($old).' ← '.DecimalText::trim($size['price'])." {$per}";
        }

        return "{$productName}: {$change->alert}";
    }

    private static function per(PricingUnit $unit): string
    {
        return match ($unit) {
            PricingUnit::Kilogram => 'للكيلو',
            PricingUnit::Piece => 'للقطعة',
        };
    }
}
