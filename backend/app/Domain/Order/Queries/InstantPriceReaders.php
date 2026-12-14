<?php

declare(strict_types=1);

namespace App\Domain\Order\Queries;

use App\Domain\Catalog\Models\Product;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Actions\RecordInstantPriceRevisions;
use App\Domain\Order\DTOs\InstantPriceReader;
use App\Domain\Order\DTOs\InstantPriceReadership;
use App\Domain\Order\Models\InstantPriceAcknowledgement;
use App\Domain\Order\Models\InstantPriceRevision;
use App\Domain\Order\Support\InstantPriceBaseline;
use App\Domain\Order\Support\InstantPriceComparison;
use Illuminate\Database\Eloquent\Collection;

/**
 * Who has read a product's latest instant-sale price change, and who has not
 * (INSTANT-PRICES-HANDOVER.md §4.9; owner's decision 5 — a placeholder until a real design).
 *
 * The employees are the active users granted `instant_orders.create` by a role or directly — the
 * people a customer asks the price. An administrator holds it only through the gate, sells at no
 * counter and is left out, as anyone without the grant is.
 *
 * Each one stands where their own home screen stands: the same baseline
 * ({@see InstantPriceBaseline}) and the same comparison ({@see InstantPriceComparison}).
 */
final class InstantPriceReaders
{
    public function __construct(
        private readonly RecordInstantPriceRevisions $record,
        private readonly InstantPriceBaseline $baseline,
    ) {}

    public function for(Product $product): InstantPriceReadership
    {
        ($this->record)();

        /** @var Collection<int, InstantPriceRevision> $history */
        $history = InstantPriceRevision::query()
            ->with('changer')
            ->where('product_id', $product->getKey())
            ->orderBy('id')
            ->get();

        $latest = $history->last();

        if ($latest === null) {
            return new InstantPriceReadership(null, null, null, []);
        }

        $before = $history->count() > 1 ? $history->get($history->count() - 2) : null;
        // The first price on record changed nothing; a product switched on later is new.
        $change = InstantPriceComparison::between(
            $before?->prices() ?? ($latest->is_initial ? $latest->prices() : null),
            $latest->prices(),
        );

        $staff = $this->staff();
        $acknowledgements = InstantPriceAcknowledgement::query()
            ->where('product_id', $product->getKey())
            ->whereIn('user_id', $staff->modelKeys())
            ->orderBy('id')
            ->get()
            ->groupBy('user_id');

        $readers = [];

        foreach ($staff as $user) {
            $own = $acknowledgements->get($user->getKey(), new Collection);
            $read = $own->firstWhere('instant_price_revision_id', $latest->getKey());

            if ($read !== null) {
                $readers[] = new InstantPriceReader((int) $user->getKey(), (string) $user->name, InstantPriceReader::SEEN, $read->acknowledged_at);

                continue;
            }

            $seen = $this->baseline->pick($history, $own->isEmpty() ? null : (int) $own->max('instant_price_revision_id'), $user->created_at);
            $waiting = InstantPriceComparison::between($seen?->prices(), $latest->prices())->needsAcknowledgement();

            $readers[] = new InstantPriceReader(
                (int) $user->getKey(),
                (string) $user->name,
                $waiting ? InstantPriceReader::NOT_SEEN : InstantPriceReader::NOT_REQUIRED,
                null,
            );
        }

        return new InstantPriceReadership($latest, $change, $this->summary($change), $readers);
    }

    /**
     * @return Collection<int, User>
     */
    private function staff(): Collection
    {
        $permission = PermissionName::CreateInstantOrders->value;

        return User::query()
            ->where('is_active', true)
            ->where(fn ($query) => $query
                ->whereHas('roles.permissions', fn ($permissions) => $permissions->where('name', $permission))
                ->orWhereHas('permissions', fn ($permissions) => $permissions->where('name', $permission)))
            ->orderBy('name')
            ->orderBy('id')
            ->get();
    }

    private function summary(InstantPriceComparison $change): ?string
    {
        return match (true) {
            $change->alert !== null => $change->alert,
            $change->isNew => 'صنف جديد',
            $change->newSizeIds !== [] => 'مقاس جديد',
            default => null,
        };
    }
}
