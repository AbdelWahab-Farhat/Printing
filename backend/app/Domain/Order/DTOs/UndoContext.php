<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

/**
 * Facts about an order that «تراجع عن الحالة» needs and `Order` may not look up itself.
 *
 * Carriers and shortages both depend on Orders (RULES §3), so the controller asks them and passes
 * the answers in — the same seam `refuseIfCarrierReportedDelivery()` already uses.
 */
final readonly class UndoContext
{
    public function __construct(
        /** Nawris's last word on the order is «تم التسليم» — decision ١٨: allowed, with a warning. */
        public bool $carrierReportedDelivery = false,
        /**
         * A Nawris parcel for the order is still open. Undoing «جاري التوصيل» then takes the parcel
         * off the road too — decision ٩ as revised on 2026-12-06.
         */
        public bool $parcelOnTheRoad = false,
        /** That parcel's code at Nawris, for the sentences that name it. */
        public ?string $parcelCode = null,
        /** Nawris already deleted that parcel, so it is only unlinked here, with no call to them. */
        public bool $parcelGoneAtCarrier = false,
        /**
         * Other orders in that parcel. Deleting it would pull them off the road too, so the undo
         * is refused rather than done behind their backs.
         *
         * @var list<int>
         */
        public array $parcelSharedWith = [],
        /** Money was spent on the order's shortages — undoing the move into «نواقص» is refused. */
        public bool $shortagePurchasesRecorded = false,
    ) {}
}
