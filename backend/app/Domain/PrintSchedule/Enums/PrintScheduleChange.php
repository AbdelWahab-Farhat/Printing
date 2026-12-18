<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Enums;

use App\Domain\PrintSchedule\Events\PrintScheduleChanged;

/**
 * What happened to a schedule, carried by {@see PrintScheduleChanged}
 * so a listener can tell the apps why to reload without sending the schedule itself.
 */
enum PrintScheduleChange: string
{
    case Created = 'created';
    case OrdersAdded = 'orders_added';
    case OrderRemoved = 'order_removed';
    case Reordered = 'reordered';
    case RolledOver = 'rolled_over';
    case Closed = 'closed';
    case OrderChanged = 'order_changed';
}
