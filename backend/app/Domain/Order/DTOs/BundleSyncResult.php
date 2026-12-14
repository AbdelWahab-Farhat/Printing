<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

/**
 * What copying one order's delivery details did to the rest of its bundle.
 *
 * `updated` names the orders that took at least one field; `skipped` names those that kept at
 * least one, with why. An order may be in both: it took the new name and kept its frozen address.
 */
final readonly class BundleSyncResult
{
    /**
     * @param  list<string>  $updated  order codes
     * @param  list<array{code: string, reason: string}>  $skipped
     */
    public function __construct(
        public string $bundleCode,
        public array $updated,
        public array $skipped,
    ) {}

    public function isEmpty(): bool
    {
        return $this->updated === [] && $this->skipped === [];
    }

    /**
     * @return array{bundle_code: string, updated: list<string>, skipped: list<array{code: string, reason: string}>}
     */
    public function toArray(): array
    {
        return [
            'bundle_code' => $this->bundleCode,
            'updated' => $this->updated,
            'skipped' => $this->skipped,
        ];
    }
}
