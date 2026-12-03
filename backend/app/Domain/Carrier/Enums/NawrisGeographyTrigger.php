<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Enums;

/**
 * What started a geography sync run.
 */
enum NawrisGeographyTrigger: string
{
    case Schedule = 'schedule';
    case Manual = 'manual';
    case Console = 'console';
}
