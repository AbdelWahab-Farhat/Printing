<?php

declare(strict_types=1);

namespace App\Domain\Order\Support;

/**
 * The yellow line above a product card when its prices changed since the employee last looked
 * (spec §5; INSTANT-PRICES-HANDOVER.md §4.5).
 */
final class InstantPriceAlert
{
    /**
     * @param  bool  $wasUniform  every size had one price before
     * @param  bool  $isUniform  every size has one price now
     * @param  int  $changed  how many sizes changed price
     */
    public static function for(bool $wasUniform, bool $isUniform, int $changed): ?string
    {
        if ($changed === 0) {
            return null;
        }

        if ($isUniform) {
            return $wasUniform ? 'تم تحديث السعر' : 'تم توحيد أسعار المقاسات';
        }

        return match (true) {
            $changed === 1 => 'تم تحديث سعر مقاس واحد',
            $changed === 2 => 'تم تحديث أسعار مقاسين',
            $changed <= 10 => "تم تحديث أسعار {$changed} مقاسات",
            default => "تم تحديث أسعار {$changed} مقاساً",
        };
    }
}
