<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Customer\Actions\AllocateCustomerIdentifier;
use App\Domain\Order\DTOs\OrderBundleIdentifier;
use Illuminate\Support\Facades\DB;

/**
 * Reserves the next bundle id and builds its code: G1, G2, G3 …
 *
 * The code has to equal 'G' + id, but the id only exists once the row is written. Pulling the
 * next value from the table's own sequence first means the insert carries a final, unique code,
 * so the column stays NOT NULL and two concurrent requests can never collide. A rolled-back
 * transaction leaves its number unused, so codes may skip a number; they are identifiers, not a
 * count.
 *
 * PostgreSQL-specific, like {@see AllocateCustomerIdentifier}.
 */
final class AllocateOrderBundleIdentifier
{
    /** Prefix that turns a numeric id into a bundle code. */
    public const PREFIX = 'G';

    public function __invoke(): OrderBundleIdentifier
    {
        $id = (int) DB::scalar("select nextval(pg_get_serial_sequence('order_bundles', 'id'))");

        return new OrderBundleIdentifier($id, self::PREFIX.$id);
    }
}
