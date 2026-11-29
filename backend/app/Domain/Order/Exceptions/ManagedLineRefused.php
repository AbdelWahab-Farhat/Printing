<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Domain\Order\Support\ManageLineFields;
use App\Support\Exceptions\DomainException;

/**
 * One or more boxes on "Manage order lines" refused — each under its own key (`lines.12.quantity`),
 * so the app draws the sentence under the box it belongs to, whichever line that is.
 *
 * Thrown by the action when {@see ManageLineFields::refusals()} finds something against the order
 * as it stands under the lock, and when a save would change nothing at all.
 */
final class ManagedLineRefused extends DomainException
{
    /**
     * @param  array<string, string>  $refusals  field key => why
     */
    private function __construct(string $message, private readonly array $refusals)
    {
        parent::__construct($message);
    }

    /**
     * @param  array<string, string>  $refusals
     */
    public static function make(array $refusals): self
    {
        return new self((string) reset($refusals), $refusals);
    }

    public static function nothingChanged(): self
    {
        return new self('لم يتغيّر شيء في البنود', ['lines' => 'لم يتغيّر شيء في البنود']);
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function fieldErrors(): array
    {
        return array_map(fn (string $message): array => [$message], $this->refusals);
    }
}
