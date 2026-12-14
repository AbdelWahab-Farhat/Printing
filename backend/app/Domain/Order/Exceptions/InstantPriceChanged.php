<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Support\Exceptions\DomainException;
use App\Support\Exceptions\ProvidesApiFailureData;

/**
 * «تغير السعر أثناء إنشاء الطلب» — a line was sent at a price that is no longer the product's
 * (spec §9). Nothing is written. `data` carries every line at the price it would be taken at,
 * and the new subtotal, so the screen can show the change and resend with
 * «اعتماد السعر الجديد».
 */
final class InstantPriceChanged extends DomainException implements ProvidesApiFailureData
{
    /**
     * @param  list<array<string, mixed>>  $lines
     */
    private function __construct(private readonly array $lines, private readonly string $subtotal)
    {
        parent::__construct('تغيّر السعر أثناء إنشاء الطلب');
    }

    /**
     * @param  list<array{index: int, product_id: int, product_variant_id: int, product_name: string, size_label: string, quantity: string, expected_unit_price: ?string, unit_price: string, line_total: string, changed: bool}>  $lines
     */
    public static function make(array $lines, string $subtotal): self
    {
        return new self($lines, $subtotal);
    }

    public function httpStatus(): int
    {
        return 409;
    }

    /**
     * @return array{lines: list<array<string, mixed>>, subtotal: string}
     */
    public function failureData(): array
    {
        return ['lines' => $this->lines, 'subtotal' => $this->subtotal];
    }
}
