<?php

declare(strict_types=1);

namespace Tests\Feature\PrintSchedule;

use App\Domain\Order\Enums\OrderStatus;
use App\Domain\PrintSchedule\Support\PrintCompletion;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * The completion rule walks every OrderStatus case, so a new status fails the build until
 * somebody decides which side of the rule it falls on.
 */
class PrintCompletionTest extends TestCase
{
    private const COMPLETED = [
        'ready', 'office_pickup', 'out_for_delivery', 'returned_courier', 'returned_carrier',
        'returned_office', 'resend', 'delivered', 'settled',
    ];

    /** @return iterable<string, array{OrderStatus}> */
    public static function everyStatus(): iterable
    {
        foreach (OrderStatus::cases() as $status) {
            yield $status->value => [$status];
        }
    }

    #[DataProvider('everyStatus')]
    public function test_completed_statuses(OrderStatus $status): void
    {
        $this->assertSame(
            in_array($status->value, self::COMPLETED, true),
            PrintCompletion::countsAsPrinted($status),
        );
    }

    #[DataProvider('everyStatus')]
    public function test_only_the_press_queue_is_schedulable(OrderStatus $status): void
    {
        $this->assertSame(
            in_array($status, [OrderStatus::ReadyToPrint, OrderStatus::Printing], true),
            PrintCompletion::isSchedulable($status),
        );
    }
}
