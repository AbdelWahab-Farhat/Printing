<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Enums;

/**
 * What the nightly sync found different between Nawris's lists and ours.
 *
 * Six kinds are safe to apply without asking: a name or number that moved while the other half
 * of the pair still identifies the row, or an exact name match on a row that was never linked.
 * The rest change what an admin may be relying on, so they wait for a decision.
 */
enum NawrisGeographyChangeKind: string
{
    case CityRenamed = 'city_renamed';
    case RegionRenamed = 'region_renamed';
    case CityRenumbered = 'city_renumbered';
    case RegionRenumbered = 'region_renumbered';
    case CityLinked = 'city_linked';
    case RegionLinked = 'region_linked';
    case CityProposed = 'city_proposed';
    case RegionProposed = 'region_proposed';
    case CityMissing = 'city_missing';
    case RegionMissing = 'region_missing';
    case AreaNew = 'area_new';

    /** Applied on the spot, with the change kept only as a record of what happened. */
    public function isAutomatic(): bool
    {
        return match ($this) {
            self::CityRenamed,
            self::RegionRenamed,
            self::CityRenumbered,
            self::RegionRenumbered,
            self::CityLinked,
            self::RegionLinked => true,
            default => false,
        };
    }

    public function label(): string
    {
        return match ($this) {
            self::CityRenamed => 'تغيّر اسم مدينة لدى نورس',
            self::RegionRenamed => 'تغيّر اسم منطقة لدى نورس',
            self::CityRenumbered => 'تغيّر رقم مدينة لدى نورس',
            self::RegionRenumbered => 'تغيّر رقم منطقة لدى نورس',
            self::CityLinked => 'رُبطت مدينة بنورس',
            self::RegionLinked => 'رُبطت منطقة بنورس',
            self::CityProposed => 'ربط مقترح لمدينة',
            self::RegionProposed => 'ربط مقترح لمنطقة',
            self::CityMissing => 'مدينة اختفت من قائمة نورس',
            self::RegionMissing => 'منطقة اختفت من قائمة نورس',
            self::AreaNew => 'منطقة جديدة لدى نورس',
        };
    }
}
