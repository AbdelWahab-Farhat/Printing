<?php

declare(strict_types=1);

namespace App\Domain\Catalog\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * Someone tried to archive a product that records still point at.
 *
 * Archiving is for a product that should never have been entered — a duplicate, a typo, a
 * trial. One that has been sold, or that a shortage, a deal, a billboard or a cost rate names,
 * is part of the history, and screens across the app read it through the ordinary relation
 * that hides archived rows. Deactivating is what retires such a product: it leaves the
 * catalogue and the pickers, and everything that refers to it keeps working.
 *
 * The message names what holds the product back, so the person can tell a mistake on their
 * side from one in the data.
 */
final class ProductIsInUse extends DomainException
{
    /**
     * @param  list<string>  $holders  What still points at the product, already in Arabic.
     */
    public static function make(string $name, array $holders): self
    {
        $list = implode('، ', $holders);

        return new self(
            "لا يمكن حذف «{$name}» لارتباطه بـ: {$list}. أوقفه بدل حذفه ليختفي من الكتالوج.",
        );
    }
}
