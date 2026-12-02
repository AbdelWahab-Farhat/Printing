<?php

declare(strict_types=1);

namespace Tests\Unit;

use App\Domain\Catalog\Enums\PricingUnit;
use App\Domain\Order\Support\InstantPriceAlert;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

/**
 * The yellow line above a changed product card (spec §5), and the unit printed under its price.
 *
 * Arrange - Act - Assert.
 */
class InstantPriceAlertTest extends TestCase
{
    /**
     * @return array<string, array{0: bool, 1: bool, 2: int, 3: ?string}>
     */
    public static function changes(): array
    {
        return [
            'nothing changed' => [true, true, 0, null],
            'one price for all, changed' => [true, true, 4, 'تم تحديث السعر'],
            'one size of one' => [true, true, 1, 'تم تحديث السعر'],
            'different prices made one' => [false, true, 3, 'تم توحيد أسعار المقاسات'],
            'one size' => [true, false, 1, 'تم تحديث سعر مقاس واحد'],
            'two sizes' => [false, false, 2, 'تم تحديث أسعار مقاسين'],
            'three sizes' => [false, false, 3, 'تم تحديث أسعار 3 مقاسات'],
            'ten sizes' => [false, false, 10, 'تم تحديث أسعار 10 مقاسات'],
            'eleven sizes' => [false, false, 11, 'تم تحديث أسعار 11 مقاساً'],
        ];
    }

    #[DataProvider('changes')]
    public function test_the_alert_names_the_change(bool $wasUniform, bool $isUniform, int $changed, ?string $expected): void
    {
        // Act
        $alert = InstantPriceAlert::for($wasUniform, $isUniform, $changed);

        // Assert
        $this->assertSame($expected, $alert);
    }

    public function test_the_price_says_what_it_is_per(): void
    {
        // Act
        $labels = [PricingUnit::Kilogram->priceLabel(), PricingUnit::Piece->priceLabel()];

        // Assert
        $this->assertSame(['سعر الكيلو', 'سعر القطعة'], $labels);
    }
}
