<?php

declare(strict_types=1);

namespace Tests\Feature\PrintSchedule;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Defer\DeferredCallbackCollection;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class PrintScheduleCandidatesTest extends TestCase
{
    use PrintScheduleTestHelpers, RefreshDatabase;

    private const URL = '/api/v1/print-schedules/candidates';

    protected function setUp(): void
    {
        parent::setUp();

        $this->seedPermissions();
    }

    /** @return array<string, string> */
    private function manager(): array
    {
        return $this->as([PermissionName::ManagePrintSchedule]);
    }

    public function test_lists_both_statuses_unscheduled_only(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $ready = $this->orderWith(OrderStatus::ReadyToPrint, [['10']]);
        $printing = $this->orderWith(OrderStatus::Printing, [['10']]);
        $scheduledReady = $this->orderWith(OrderStatus::ReadyToPrint, [['10']]);
        $scheduledPrinting = $this->orderWith(OrderStatus::Printing, [['10']]);
        $this->orderWith(OrderStatus::Ready, [['10']]);
        $this->orderWith(OrderStatus::ReadyToPrint, [['10']])->delete();
        $this->entryFor($schedule, $scheduledReady, 1);
        $this->entryFor($schedule, $scheduledPrinting, 2);

        $response = $this->getJson(self::URL, $this->manager())->assertOk();

        $this->assertEqualsCanonicalizing([$ready->id, $printing->id], $response->json('data.*.id'));
        $this->assertSame(2, $response->json('meta.total'));
    }

    public function test_an_order_in_a_closed_schedule_is_a_candidate_again(): void
    {
        $order = $this->orderWith(OrderStatus::ReadyToPrint, [['10']]);
        $this->entryFor(PrintSchedule::factory()->closed()->create(), $order, 1);

        $this->getJson(self::URL, $this->manager())->assertOk()->assertJsonPath('data.0.id', $order->id);
    }

    public function test_the_longest_waiting_comes_first(): void
    {
        $newer = $this->orderWith(OrderStatus::ReadyToPrint);
        $older = $this->orderWith(OrderStatus::Printing);
        $older->forceFill(['updated_at' => now()->subDays(2)])->saveQuietly();

        $this->getJson(self::URL, $this->manager())
            ->assertJsonPath('data.0.id', $older->id)
            ->assertJsonPath('data.1.id', $newer->id);
    }

    public function test_status_filter_narrows_and_unknown_values_are_dropped(): void
    {
        $ready = $this->orderWith(OrderStatus::ReadyToPrint);
        $printing = $this->orderWith(OrderStatus::Printing);
        $this->orderWith(OrderStatus::Ready);
        $headers = $this->manager();

        $this->assertSame([$printing->id], $this->getJson(self::URL.'?status=printing', $headers)->json('data.*.id'));
        $this->assertSame([$ready->id], $this->getJson(self::URL.'?status[]=ready_to_print', $headers)->json('data.*.id'));

        // A status that may not be scheduled, or is no status at all, is dropped; nothing left
        // means both eligible ones.
        $this->assertEqualsCanonicalizing(
            [$ready->id, $printing->id],
            $this->getJson(self::URL.'?status[]=ready&status[]=nonsense', $headers)->json('data.*.id'),
        );
        $this->assertSame(
            [$printing->id],
            $this->getJson(self::URL.'?status[]=printing&status[]=ready', $headers)->json('data.*.id'),
        );
    }

    public function test_search_matches_the_code_and_the_customer(): void
    {
        $a = $this->orderWith(OrderStatus::ReadyToPrint);
        $b = $this->orderWith(OrderStatus::ReadyToPrint);
        $headers = $this->manager();

        $this->assertSame([$a->id], $this->getJson(self::URL.'?search='.urlencode($a->code), $headers)->json('data.*.id'));
        $this->assertSame(
            [$b->id],
            $this->getJson(self::URL.'?search='.urlencode($b->customer->name), $headers)->json('data.*.id'),
        );
    }

    public function test_each_candidate_carries_its_print_bags_and_kilos(): void
    {
        $order = $this->orderWith(OrderStatus::ReadyToPrint, [
            ['10'],
            ['4', 'piece', false],
            ['2.500', 'kilogram'],
            ['3.000', 'kilogram', false],
        ]);
        $order->items()->where('quantity', '10')->update(['shortage_quantity' => '3']);
        $bare = $this->orderWith(OrderStatus::Printing, [['7', 'piece', false]]);

        $response = $this->getJson(self::URL, $this->manager())->assertOk();
        $rows = collect($response->json('data'))->keyBy('id');

        $this->assertSame('7.000', $rows[$order->id]['print_bags']);
        $this->assertSame('2.500', $rows[$order->id]['print_kilos']);
        $this->assertSame('0.000', $rows[$bare->id]['print_bags']);
        $this->assertSame('0.000', $rows[$bare->id]['print_kilos']);
    }

    public function test_the_candidates_cost_a_fixed_number_of_queries(): void
    {
        $this->freezeTime();
        $headers = $this->manager();
        $count = function () use ($headers): int {
            DB::flushQueryLog();
            DB::enableQueryLog();
            $this->getJson(self::URL, $headers)->assertOk();

            return count(DB::getQueryLog());
        };

        foreach (range(1, 2) as $ignored) {
            $this->orderWith(OrderStatus::Printing, [['10'], ['5', 'kilogram']]);
        }
        $count(); // warms the permission cache
        $few = $count();

        foreach (range(3, 10) as $ignored) {
            $this->orderWith(OrderStatus::Printing, [['10'], ['5', 'kilogram']]);
        }
        // Arranging lines queued a live-update flush; run it now so its query is not counted.
        app(DeferredCallbackCollection::class)->invoke();
        $many = $count();

        $this->assertSame($few, $many);
    }

    public function test_it_needs_manage(): void
    {
        $this->getJson(self::URL, $this->as([PermissionName::ViewPrintSchedule]))->assertForbidden();
    }
}
