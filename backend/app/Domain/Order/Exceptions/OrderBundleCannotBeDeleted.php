<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * A bundle is deleted only while every order in it could still leave it.
 */
final class OrderBundleCannotBeDeleted extends DomainException
{
    /**
     * @param  list<string>  $orderCodes
     */
    public static function make(array $orderCodes): self
    {
        return new self('لا تُحذف المجموعة: الطلبيات '.implode('، ', $orderCodes).' أُغلقت أو هي في طرد عند النورس');
    }
}
