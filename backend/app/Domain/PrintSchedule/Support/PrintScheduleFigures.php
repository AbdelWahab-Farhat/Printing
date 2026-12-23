<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Support;

use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use Illuminate\Support\Collection;

/**
 * The two progress figures of a schedule: orders and bags, plus the kilos beside them.
 *
 * Live while the schedule is active (computed from the orders as they are now, so an undone
 * "Ready" lowers them on the next read) and frozen into columns when it closes. Percentages
 * carry one decimal, are 0 when the total is 0, and stop at 99.9 while anything is left, so a
 * bar never shows 100% for unfinished work.
 */
final readonly class PrintScheduleFigures
{
    public function __construct(
        public int $ordersTotal,
        public int $ordersCompleted,
        public string $bagsTotal,
        public string $bagsPrinted,
        public string $kilosTotal,
        public string $kilosPrinted,
        public int $carriedOver,
    ) {}

    /**
     * @param  Collection<int, PrintScheduleEntry>  $entries  with `order.items…` loaded
     */
    public static function live(Collection $entries): self
    {
        $completed = $entries->filter(fn (PrintScheduleEntry $entry): bool => $entry->isCompleted());

        return new self(
            ordersTotal: $entries->count(),
            ordersCompleted: $completed->count(),
            bagsTotal: self::sum($entries, fn (PrintScheduleEntry $e): string => $e->liveBags()),
            bagsPrinted: self::sum($completed, fn (PrintScheduleEntry $e): string => $e->liveBags()),
            kilosTotal: self::sum($entries, fn (PrintScheduleEntry $e): string => $e->liveKilos()),
            kilosPrinted: self::sum($completed, fn (PrintScheduleEntry $e): string => $e->liveKilos()),
            // Nothing is carried out of a schedule that is still open.
            carriedOver: 0,
        );
    }

    public static function frozen(PrintSchedule $schedule): self
    {
        return new self(
            ordersTotal: (int) $schedule->orders_total,
            ordersCompleted: (int) $schedule->orders_completed,
            bagsTotal: self::decimal($schedule->bags_total),
            bagsPrinted: self::decimal($schedule->bags_printed),
            kilosTotal: self::decimal($schedule->kilos_total),
            kilosPrinted: self::decimal($schedule->kilos_printed),
            carriedOver: (int) $schedule->carried_over_count,
        );
    }

    public function ordersRemaining(): int
    {
        return max($this->ordersTotal - $this->ordersCompleted, 0);
    }

    public function ordersPercent(): float
    {
        return self::percent((string) $this->ordersCompleted, (string) $this->ordersTotal);
    }

    public function bagsRemaining(): string
    {
        $left = bcsub($this->bagsTotal, $this->bagsPrinted, 3);

        return bccomp($left, '0', 3) < 0 ? '0.000' : $left;
    }

    public function bagsPercent(): float
    {
        return self::percent($this->bagsPrinted, $this->bagsTotal);
    }

    /** @return array<string, int|float|string> */
    public function toArray(): array
    {
        return [
            'orders_total' => $this->ordersTotal,
            'orders_completed' => $this->ordersCompleted,
            'orders_remaining' => $this->ordersRemaining(),
            'orders_percent' => $this->ordersPercent(),
            'bags_total' => $this->bagsTotal,
            'bags_printed' => $this->bagsPrinted,
            'bags_remaining' => $this->bagsRemaining(),
            'bags_percent' => $this->bagsPercent(),
            'kilos_total' => $this->kilosTotal,
            'kilos_printed' => $this->kilosPrinted,
            'carried_over' => $this->carriedOver,
        ];
    }

    /**
     * @param  Collection<int, PrintScheduleEntry>  $entries
     * @param  callable(PrintScheduleEntry): string  $of
     */
    private static function sum(Collection $entries, callable $of): string
    {
        return $entries->reduce(fn (string $sum, PrintScheduleEntry $e): string => bcadd($sum, $of($e), 3), '0.000');
    }

    /** [$done] of [$total] as a percentage rounded half up to one decimal. */
    private static function percent(string $done, string $total): float
    {
        if (bccomp($total, '0', 3) <= 0) {
            return 0.0;
        }

        // Counted in tenths. Adding half of the divisor before scale 0 truncates rounds half up.
        $tenths = (int) bcdiv(
            bcadd(bcmul($done, '2000', 3), $total, 3),
            bcmul($total, '2', 3),
            0,
        );

        if (bccomp($done, $total, 3) < 0) {
            $tenths = min($tenths, 999);
        }

        return $tenths / 10;
    }

    private static function decimal(mixed $value): string
    {
        return bcadd((string) ($value ?? '0'), '0', 3);
    }
}
