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
