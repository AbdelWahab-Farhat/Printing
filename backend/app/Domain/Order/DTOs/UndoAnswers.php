<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

use App\Domain\Order\Support\UndoQuestion;

/**
 * What the person answered in the undo dialog — ORDER-STATUS-UNDO.md decisions ١٢، ١٣، ١٤، ١٩.
 *
 * Keys match {@see UndoQuestion::$key}: `printed.{itemId}`,
 * `scrap.{entryId}`, `payment` and `still_has_printed`.
 */
final readonly class UndoAnswers
{
    public const KEEP = 'keep';

    public const REVERSE = 'reverse';

    /**
     * @param  array<string, mixed>  $values  question key → answer
     */
    public function __construct(private array $values = []) {}

    /** @param  array<string, mixed>|null  $answers */
    public static function fromArray(?array $answers): self
    {
        $flat = [];

        foreach ($answers ?? [] as $key => $value) {
            // `printed` and `scrap` may arrive nested ({"printed": {"12": 40}}) or flat.
            if (is_array($value)) {
                foreach ($value as $id => $inner) {
                    $flat["{$key}.{$id}"] = $inner;
                }

                continue;
            }

            $flat[(string) $key] = $value;
        }

        return new self($flat);
    }

    public function has(string $key): bool
    {
        return array_key_exists($key, $this->values)
            && $this->values[$key] !== null
            && $this->values[$key] !== '';
    }

    public function get(string $key): mixed
    {
        return $this->values[$key] ?? null;
    }

    public function printed(int $itemId): string
    {
        return $this->has("printed.{$itemId}") ? (string) $this->get("printed.{$itemId}") : '0';
    }

    public function reversesScrap(int $entryId): bool
    {
        return $this->get("scrap.{$entryId}") === self::REVERSE;
    }

    public function reversesPayment(): bool
    {
        return $this->get('payment') === self::REVERSE;
    }

    public function stillHasPrintedBags(): bool
    {
        return filter_var($this->get('still_has_printed'), FILTER_VALIDATE_BOOLEAN);
    }
}
