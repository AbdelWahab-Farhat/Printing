<?php

declare(strict_types=1);

namespace Tests\Feature\Followups;

use App\Domain\Followup\Actions\GenerateFollowups;
use App\Domain\Followup\Enums\FollowupCancelReason;
use App\Domain\Followup\Enums\FollowupReason;
use App\Domain\Followup\Enums\FollowupStatus;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Settings\Models\CompanySetting;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

/**
 * The morning run — D1 to D7, D14 and D15 of CUSTOMER-FOLLOWUP-PLAN.md, with the plan's examples.
 * Today is Saturday 2026-11-28.
 *
 * Arrange - Act - Assert throughout.
 */
class FollowupGenerationTest extends FollowupTestCase
{
    // ── D1 — who is lapsed ────────────────────────────────────────────────────────────────────

    public function test_d1_a_customer_is_lapsed_after_sixty_days_and_cancelled_orders_do_not_count(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $this->customer('أحمد', '2026-09-10');              // 79 days
        $this->customer('سارة', '2026-10-20');              // 39 days
        $ali = $this->customer('علي', '2026-08-01');        // 119 days…
        $this->order($ali, '2026-11-15', OrderStatus::Cancelled); // …and a cancelled one since
        $this->customer('منى');                             // never ordered

        // Act
        $this->generate();

        // Assert
        $this->assertEqualsCanonicalizing(['أحمد', 'علي'], $this->namesOn($huda));
    }

    public function test_d1_the_customer_tried_longest_ago_comes_first(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        DB::table('company_settings')->update(['followup_daily_quota' => 1]);
        $this->customer('أحمد', '2026-09-10');               // never contacted
        $khaled = $this->customer('خالد', '2026-05-12');     // 200 days, contacted 40 days ago
        $this->attemptOn($khaled, $huda, '2026-10-19');

        // Act
        $this->generate();

        // Assert
        $this->assertSame(['أحمد'], $this->namesOn($huda));
    }

    // ── D2 — after delivery ───────────────────────────────────────────────────────────────────

    public function test_d2_a_delivery_is_followed_up_two_days_later(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $early = $this->customer('مبكر');
        $this->order($early, '2026-11-20', OrderStatus::Delivered, '2026-11-26');
        $late = $this->customer('متأخر');
        $this->order($late, '2026-11-20', OrderStatus::Delivered, '2026-11-27');

        // Act
        $this->generate();

        // Assert
        $this->assertSame(['مبكر'], $this->namesOn($huda));
        $this->assertSame(FollowupReason::Delivered, $this->openTaskOf($early)->reason);
    }

    public function test_d2_two_deliveries_make_one_task_and_compensation_makes_none(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $twice = $this->customer('مرتين');
        $this->order($twice, '2026-11-20', OrderStatus::Delivered, '2026-11-25');
        $newest = $this->order($twice, '2026-11-21', OrderStatus::Delivered, '2026-11-26');
        $comp = $this->customer('تعويض');
        $this->order($comp, '2026-11-20', OrderStatus::Delivered, '2026-11-26', ['is_compensation' => true]);

        // Act
        $this->generate();

        // Assert
        $this->assertSame(['مرتين'], $this->namesOn($huda));
        $this->assertSame($newest->id, $this->openTaskOf($twice)->order_id);
    }

    public function test_d2_an_undone_delivery_closes_its_task(): void
    {
        // Arrange
        $this->worker('هدى');
        $customer = $this->customer('سارة');
        $order = $this->order($customer, '2026-11-20', OrderStatus::Delivered, '2026-11-26');
        $this->generate();
        $task = $this->openTaskOf($customer);
        $order->forceFill(['delivered_at' => null, 'status' => OrderStatus::OutForDelivery])->save();
        $this->onDay('2026-11-29');

        // Act
        $this->generate();

        // Assert
        $task->refresh();
        $this->assertSame(FollowupStatus::Cancelled, $task->status);
        $this->assertSame(FollowupCancelReason::DeliveryUndone, $task->cancel_reason);
    }

    public function test_d2_a_delivery_after_an_earlier_call_gets_its_own_task_on_time(): void
    {
        // Arrange — delivered Thu 11-19, called Sat 11-21; delivered again Tue 11-24
        $huda = $this->worker('هدى');
        $sara = $this->customer('سارة');
        $this->order($sara, '2026-11-15', OrderStatus::Delivered, '2026-11-19');
        $this->onDay('2026-11-21');
        $this->generate();
        $first = $this->openTaskOf($sara);
        $this->postJson("/api/v1/followups/{$first->id}/attempts", ['outcome' => 'interested'], $this->headersOf($huda))
            ->assertCreated();
        $second = $this->order($sara, '2026-11-22', OrderStatus::Delivered, '2026-11-24');

        // Act — two days after the second delivery, five after the first call
        $this->onDay('2026-11-26');
        $this->generate();

        // Assert
        $task = $this->openTaskOf($sara);
        $this->assertNotNull($task);
        $this->assertSame($second->id, $task->order_id);
        $this->assertSame('2026-11-26', $task->due_on->toDateString());
    }

    public function test_d2_two_close_deliveries_make_one_task_across_two_mornings(): void
    {
        // Arrange — delivered 11-23 and 11-24; the first one's task is made and closed on 11-25.
        // The 3-day cool-down is off, so only D2 can hold the second delivery back.
        $huda = $this->worker('هدى');
        DB::table('company_settings')->update(['followup_delivered_cooldown_days' => 0]);
        $sara = $this->customer('سارة');
        $this->order($sara, '2026-11-20', OrderStatus::Delivered, '2026-11-23');
        $this->order($sara, '2026-11-21', OrderStatus::Delivered, '2026-11-24');
        $this->onDay('2026-11-25');
        $this->generate();
        $task = $this->openTaskOf($sara);
        $this->postJson("/api/v1/followups/{$task->id}/attempts", ['outcome' => 'interested'], $this->headersOf($huda))
            ->assertCreated();

        // Act
        $this->onDay('2026-11-26');
        $this->generate();

        // Assert
        $this->assertNull($this->openTaskOf($sara));
        $this->assertSame(1, CustomerFollowup::query()->where('customer_id', $sara->id)->count());
    }

    // ── D3 — cool-down ────────────────────────────────────────────────────────────────────────

    public function test_d3_a_lapsed_customer_rests_thirty_days_after_any_attempt(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $ahmed = $this->customer('أحمد', '2026-08-01');
        $this->attemptOn($ahmed, $huda, '2026-11-10');

        // Act
        $this->onDay('2026-12-09');
        $this->generate();
        $before = $this->namesOn($huda);
        $this->onDay('2026-12-10');
        $this->generate();

        // Assert
        $this->assertSame([], $before);
        $this->assertSame(['أحمد'], $this->namesOn($huda));
    }

    public function test_d3_not_interested_rests_ninety_days(): void
    {
        // Arrange
        $reem = $this->worker('ريم');
        $khaled = $this->customer('خالد', '2026-05-01');
        $this->attemptOn($khaled, $reem, '2026-11-01', 'not_interested');

        // Act
        $this->onDay('2027-01-27'); // a Wednesday, 87 days later
        $this->generate();
        $before = $this->namesOn($reem);
        $this->onDay('2027-01-30'); // Saturday, the 90th day
        $this->generate();

        // Assert
        $this->assertSame([], $before);
        $this->assertSame(['خالد'], $this->namesOn($reem));
    }

    public function test_d3_a_post_delivery_task_is_skipped_after_a_call_yesterday(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $sara = $this->customer('سارة');
        $this->order($sara, '2026-11-20', OrderStatus::Delivered, '2026-11-26');
        $this->attemptOn($sara, $huda, '2026-11-27');
        $nour = $this->customer('نور');
        $this->order($nour, '2026-11-20', OrderStatus::Delivered, '2026-11-26');
        $this->attemptOn($nour, $huda, '2026-11-20');

        // Act
        $this->generate();

        // Assert
        $this->assertSame(['نور'], $this->namesOn($huda));
    }

    // ── D4 / D5 — skip rules and opt-out ──────────────────────────────────────────────────────

    public function test_d4_open_orders_switched_off_and_opted_out_customers_are_skipped(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $ali = $this->customer('علي', '2026-08-01');
        $this->order($ali, '2026-11-28', OrderStatus::Requested);   // ordered from the app today
        $this->customer('موقوف', '2026-08-01')->forceFill(['is_active' => false])->save();
        $this->customer('رافض', '2026-08-01')->forceFill(['marketing_opt_out_at' => now()])->save();
        $this->customer('أحمد', '2026-08-01');

        // Act
        $this->generate();

        // Assert
        $this->assertSame(['أحمد'], $this->namesOn($huda));
    }

    public function test_d4_a_lapsed_task_closes_when_the_customer_orders_on_their_own(): void
    {
        // Arrange
        $this->worker('هدى');
        $ahmed = $this->customer('أحمد', '2026-08-01');
        $this->generate();
        $task = $this->openTaskOf($ahmed);
        $this->onDay('2026-11-28', '11:00');
        $this->order($ahmed, '2026-11-28', OrderStatus::NoDeposit);

        // Act
        $this->onDay('2026-11-28', '12:00');
        app(GenerateFollowups::class)->sweep();

        // Assert
        $task->refresh();
        $this->assertSame(FollowupStatus::Cancelled, $task->status);
        $this->assertSame(FollowupCancelReason::OrderedOnTheirOwn, $task->cancel_reason);
    }

    public function test_d4_only_a_confirmed_order_closes_the_lapsed_task(): void
    {
        // Arrange — Ahmed is on Huda's list; at 11:00 he asks from the customer app
        $this->worker('هدى');
        $ahmed = $this->customer('أحمد', '2026-08-01');
        $this->generate();
        $task = $this->openTaskOf($ahmed);
        $this->onDay('2026-11-28', '11:00');
        $order = $this->order($ahmed, '2026-11-28', OrderStatus::Requested);
        $sweep = app(GenerateFollowups::class);

        // Act — still «Requested», then accepted as «جديدة», then confirmed «بدون عربون»
        $this->onDay('2026-11-28', '11:30');
        $sweep->sweep();
        $whileRequested = $task->refresh()->status;
        $order->forceFill(['status' => OrderStatus::New])->save();
        $sweep->sweep();
        $whileNew = $task->refresh()->status;
        $order->forceFill(['status' => OrderStatus::NoDeposit])->save();
        $sweep->sweep();

        // Assert
        $this->assertSame(FollowupStatus::Open, $whileRequested);
        $this->assertSame(FollowupStatus::Open, $whileNew);
        $task->refresh();
        $this->assertSame(FollowupStatus::Cancelled, $task->status);
        $this->assertSame(FollowupCancelReason::OrderedOnTheirOwn, $task->cancel_reason);
    }

    public function test_d4_a_refused_app_request_leaves_the_lapsed_task_open(): void
    {
        // Arrange
        $this->worker('هدى');
        $ahmed = $this->customer('أحمد', '2026-08-01');
        $this->generate();
        $task = $this->openTaskOf($ahmed);
        $this->onDay('2026-11-28', '11:00');
        $this->order($ahmed, '2026-11-28', OrderStatus::RequestRejected);

        // Act
        $this->onDay('2026-11-28', '12:00');
        app(GenerateFollowups::class)->sweep();

        // Assert
        $this->assertSame(FollowupStatus::Open, $task->refresh()->status);
    }

    // ── D6 / D7 — sharing and the quota ───────────────────────────────────────────────────────

    public function test_d6_lapsed_customers_are_shared_by_quota_and_go_back_to_their_employee(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $reem = $this->worker('ريم');
        DB::table('company_settings')->update(['followup_daily_quota' => 3]);
        $hers = $this->customer('عميل ريم', '2026-05-01');
        $this->attemptOn($hers, $reem, '2026-09-20'); // 69 days ago: past the cool-down, inside 90
        foreach (['أ', 'ب', 'ج', 'د'] as $name) {
            $this->customer($name, '2026-06-01');
        }

        // Act
        $this->generate();

        // Assert — the four never-tried alternate, then Reem's own customer goes back to her
        $this->assertCount(2, $this->namesOn($huda));
        $this->assertCount(3, $this->namesOn($reem));
        $this->assertContains('عميل ريم', $this->namesOn($reem));
        $this->assertSame(5, CustomerFollowup::query()->open()->distinct()->count('customer_id'));
    }

    public function test_d7_leftover_lapsed_tasks_count_towards_the_next_day(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        foreach (range(1, 9) as $i) {
            $this->customer("عميل {$i}", '2026-06-01');
        }
        $this->generate();
        // She closes three of five on Saturday.
        CustomerFollowup::query()->open()->orderBy('id')->limit(3)->get()
            ->each(fn (CustomerFollowup $task) => $task->forceFill(['status' => FollowupStatus::Done, 'closed_at' => now()])->save());

        // Act
        $this->onDay('2026-11-29');
        $this->generate();

        // Assert — 2 carried + 3 new
        $this->assertCount(5, $this->namesOn($huda));
        $this->assertSame(2, CustomerFollowup::query()->open()->whereDate('due_on', '2026-11-28')->count());
    }

    public function test_d7_no_answer_retries_also_count_towards_the_next_day(): void
    {
        // Arrange — Saturday: 5 lapsed; 3 answered, 2 «لم يرد» (they move to Sunday)
        $huda = $this->worker('هدى');
        foreach (range(1, 12) as $i) {
            $this->customer("عميل {$i}", '2026-06-01');
        }
        $this->generate();
        $tasks = CustomerFollowup::query()->open()->orderBy('id')->get();
        $headers = $this->headersOf($huda);
        foreach ($tasks->take(3) as $task) {
            $this->postJson("/api/v1/followups/{$task->id}/attempts", ['outcome' => 'interested'], $headers)->assertCreated();
        }
        foreach ($tasks->skip(3) as $task) {
            $this->postJson("/api/v1/followups/{$task->id}/attempts", ['outcome' => 'no_answer'], $headers)->assertCreated();
        }

        // Act
        $this->onDay('2026-11-29');
        $this->generate();

        // Assert — 2 retries + 3 new = 5, not 7
        $this->assertCount(5, $this->namesOn($huda));
    }

    public function test_d7_a_list_left_untouched_gets_no_new_lapsed_customers(): void
    {
        // Arrange — Saturday's 5 never worked
        $huda = $this->worker('هدى');
        foreach (range(1, 12) as $i) {
            $this->customer("عميل {$i}", '2026-06-01');
        }
        $this->generate();

        // Act — Sunday and Monday
        $this->onDay('2026-11-29');
        $this->generate();
        $this->onDay('2026-11-30');
        $this->generate();

        // Assert — still the same 5, now two days late; nothing piled on top
        $this->assertCount(5, $this->namesOn($huda));
        $this->assertSame(5, CustomerFollowup::query()->open()->whereDate('due_on', '2026-11-28')->count());
    }

    public function test_d6_the_plans_split_owned_deliveries_first_then_by_balance(): void
    {
        // Arrange — the plan's pool: 3 callbacks (2 set by Huda, 1 by Reem), 4 deliveries (one
        // customer Reem followed lately, 3 new), 10 lapsed. Reem's customer was delivered first,
        // so a split in delivery order would reach him last.
        $huda = $this->worker('هدى');
        $reem = $this->worker('ريم');
        foreach ([[$huda, 'معاودة 1'], [$huda, 'معاودة 2'], [$reem, 'معاودة 3']] as [$worker, $name]) {
            CustomerFollowup::query()->forceCreate([
                'customer_id' => $this->customer($name, '2026-11-01')->id,
                'reason' => FollowupReason::Callback,
                'assignee_id' => $worker->id,
                'due_on' => '2026-11-28',
            ]);
        }
        $hers = $this->customer('عميل ريم');
        $this->attemptOn($hers, $reem, '2026-11-10');
        $this->order($hers, '2026-11-20', OrderStatus::Delivered, '2026-11-26', [
            'delivered_at' => CarbonImmutable::parse('2026-11-26 09:00', self::ZONE)->utc(),
        ]);
        foreach (['تسليم 1', 'تسليم 2', 'تسليم 3'] as $name) {
            $this->order($this->customer($name), '2026-11-20', OrderStatus::Delivered, '2026-11-26');
        }
        foreach (range(1, 10) as $i) {
            $this->customer("منقطع {$i}", '2026-06-01');
        }

        // Act
        $this->generate();

        // Assert
        $count = fn ($worker, FollowupReason $reason) => CustomerFollowup::query()->open()
            ->where('assignee_id', $worker->id)->where('reason', $reason->value)->count();
        $this->assertSame([2, 2, 5], [
            $count($huda, FollowupReason::Callback),
            $count($huda, FollowupReason::Delivered),
            $count($huda, FollowupReason::Lapsed),
        ]);
        $this->assertSame([1, 2, 5], [
            $count($reem, FollowupReason::Callback),
            $count($reem, FollowupReason::Delivered),
            $count($reem, FollowupReason::Lapsed),
        ]);
        $this->assertSame($reem->id, $this->openTaskOf($hers)->assignee_id);
    }

    public function test_d7_a_quota_raised_at_noon_waits_for_tomorrow_though_a_worker_joins(): void
    {
        // Arrange — the morning run hands Huda her 5
        $huda = $this->worker('هدى');
        $manager = $this->manager();
        foreach (range(1, 30) as $i) {
            $this->customer("منقطع {$i}", '2026-06-01');
        }
        $this->generate();

        // Act — at noon the quota goes to 8 and Reem is given the work; she opens her list. The
        // cache is cleared too: the day's settings live in the database, not there.
        $this->onDay('2026-11-28', '12:00');
        $this->putJson('/api/v1/settings/followups', ['daily_quota' => 8], $this->headersOf($manager))->assertOk();
        $reem = $this->worker('ريم');
        Cache::flush();
        $reemsList = $this->getJson('/api/v1/followups/today', $this->headersOf($reem));
        $this->getJson('/api/v1/followups/today', $this->headersOf($huda))->assertOk();
        $noon = [count($this->namesOn($huda)), count($this->namesOn($reem))];
        $this->onDay('2026-11-29');
        $this->generate();

        // Assert — today's 5 for both; tomorrow 8 each (Huda's 5 carried + 3)
        $reemsList->assertOk()->assertJsonCount(5, 'data.tasks');
        $this->assertSame([5, 5], $noon);
        $this->assertSame(8, count($this->namesOn($huda)));
        $this->assertSame(8, count($this->namesOn($reem)));
    }

    public function test_d6_admins_never_get_tasks_and_a_former_workers_tasks_move(): void
    {
        // Arrange
        $admin = $this->admin();
        $huda = $this->worker('هدى');
        $this->customer('أحمد', '2026-08-01');
        $this->generate();
        $reem = $this->worker('ريم');
        $huda->syncRoles([]);

        // Act
        $this->onDay('2026-11-29');
        $result = $this->generate();

        // Assert
        $this->assertSame(1, $result['reassigned']);
        $this->assertSame(['أحمد'], $this->namesOn($reem));
        $this->assertSame([], $this->namesOn($admin));
    }

    // ── D14 / D15 — idempotent, days off ──────────────────────────────────────────────────────

    public function test_d14_a_second_run_makes_nothing_new(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        foreach (range(1, 8) as $i) {
            $this->customer("عميل {$i}", '2026-06-01');
        }
        $this->generate();
        CustomerFollowup::query()->open()->orderBy('id')->limit(2)->get()
            ->each(fn (CustomerFollowup $task) => $task->forceFill(['status' => FollowupStatus::Done, 'closed_at' => now()])->save());

        // Act
        $this->onDay('2026-11-28', '09:00');
        $this->artisan('followups:generate')->assertSuccessful();

        // Assert
        $this->assertSame(5, CustomerFollowup::query()->where('assignee_id', $huda->id)->count());
    }

    public function test_d15_friday_makes_no_tasks_and_saturday_catches_up(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $sara = $this->customer('سارة');
        $this->order($sara, '2026-11-20', OrderStatus::Delivered, '2026-11-25');
        $this->onDay('2026-11-27'); // Friday

        // Act
        $this->generate();
        $friday = $this->namesOn($huda);
        $this->onDay('2026-11-28');
        $this->generate();

        // Assert
        $this->assertSame([], $friday);
        $this->assertSame(['سارة'], $this->namesOn($huda));
    }

    public function test_the_numbers_come_from_the_settings_row(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        CompanySetting::query()->update(['followup_lapsed_days' => 30]);
        $this->customer('سارة', '2026-10-20'); // 39 days: lapsed at 30, not at 60

        // Act
        $this->generate();

        // Assert
        $this->assertSame(['سارة'], $this->namesOn($huda));
    }
}
