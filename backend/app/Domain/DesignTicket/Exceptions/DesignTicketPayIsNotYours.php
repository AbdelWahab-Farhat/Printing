<?php

declare(strict_types=1);

namespace App\Domain\DesignTicket\Exceptions;

use App\Support\Exceptions\DomainException;

/** A pay written by someone without `design_tickets.set_pay`. See `DesignTicket::mayWritePay()`. */
final class DesignTicketPayIsNotYours extends DomainException
{
    public static function make(): self
    {
        return new self('لا يمكنك تعديل أجر هذه التذكرة');
    }

    public function httpStatus(): int
    {
        return 403;
    }
}
