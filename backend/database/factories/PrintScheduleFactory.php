<?php

namespace Database\Factories;

use App\Domain\Identity\Models\User;
use App\Domain\PrintSchedule\Enums\PrintScheduleStatus;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<PrintSchedule>
 */
class PrintScheduleFactory extends Factory
{
    /** @var class-string<PrintSchedule> */
    protected $model = PrintSchedule::class;

    /** @return array<string, mixed> */
    public function definition(): array
    {
        return [
            'number' => $this->faker->unique()->numberBetween(1, 900000),
            'status' => PrintScheduleStatus::Active,
            'version' => 1,
            'opened_by' => User::factory(),
            'opened_at' => now(),
        ];
    }

    public function closed(): static
    {
        return $this->state(fn () => [
            'status' => PrintScheduleStatus::Closed,
            'closed_by' => User::factory(),
            'closed_at' => now(),
        ]);
    }
}
