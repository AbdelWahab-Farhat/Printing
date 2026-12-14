<?php

declare(strict_types=1);

namespace App\Support\Exceptions;

/**
 * Names which nested record a 422 domain failure belongs to.
 *
 * Domain code only throws; it never catches. So when a request creates several orders in one go
 * and the third one breaks a rule, the exception knows only its own field keys (`vendor_id`).
 * The caller announces "I am inside orders.2" with {@see enter()} before doing that work, and the
 * single exception renderer in bootstrap/app.php runs the failure's keys through {@see apply()}
 * to get `orders.2.vendor_id`. Registered `scoped`, so the prefix lives for one request or job.
 */
final class FailureScope
{
    private ?string $prefix = null;

    public function enter(string $prefix): void
    {
        $this->prefix = $prefix;
    }

    public function leave(): void
    {
        $this->prefix = null;
    }

    /**
     * @param  array<string, array<int, string>>  $fieldErrors
     * @return array<string, array<int, string>>
     */
    public function apply(string $message, array $fieldErrors): array
    {
        if ($this->prefix === null) {
            return $fieldErrors;
        }

        if ($fieldErrors === []) {
            return [$this->prefix => [$message]];
        }

        $scoped = [];
        foreach ($fieldErrors as $key => $messages) {
            $scoped[$this->prefix.'.'.$key] = $messages;
        }

        return $scoped;
    }
}
