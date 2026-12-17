<?php

namespace Database\Factories;

use App\Domain\Order\Models\Order;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<PrintScheduleEntry>
 */
class PrintScheduleEntryFactory extends Factory
{
    /** @var class-string<PrintScheduleEntry> */
    protected $model = PrintScheduleEntry::class;

    /** @return array<string, mixed> */
    public function definition(): array
    {
        return [
            'print_schedule_id' => PrintSchedule::factory(),
            'order_id' => Order::factory(),
            'position' => 1,
        ];
    }
}
