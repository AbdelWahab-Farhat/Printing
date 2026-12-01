<?php

declare(strict_types=1);

namespace Tests\Feature\Followups;

use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\CustomerMessage;
use App\Domain\Order\Enums\OrderStatus;
use Illuminate\Support\Facades\DB;

/**
 * The screens' contract: today's list, the customer log, settings, moving tasks, the messages.
 *
 * Arrange - Act - Assert throughout.
 */
class FollowupApiTest extends FollowupTestCase
{
    public function test_today_runs_the_missed_morning_and_lists_late_then_callback_delivery_lapsed(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $this->customer('منقطع', '2026-08-01');
        $delivered = $this->customer('مستلم');
        $this->order($delivered, '2026-11-20', OrderStatus::Delivered, '2026-11-26');
        $late = $this->customer('متأخر');
        CustomerFollowup::query()->forceCreate([
            'customer_id' => $late->id, 'reason' => 'callback', 'assignee_id' => $huda->id, 'due_on' => '2026-11-25',
        ]);
        $callback = $this->customer('موعد');
        CustomerFollowup::query()->forceCreate([
            'customer_id' => $callback->id, 'reason' => 'callback', 'assignee_id' => $huda->id, 'due_on' => '2026-11-28',
        ]);

        // Act
        $response = $this->getJson('/api/v1/followups/today', $this->headersOf($huda));

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.date', '2026-11-28')
            ->assertJsonPath('data.open_count', 4)
            ->assertJsonPath('data.late_count', 1)
            ->assertJsonPath('data.done_today', 0)
            ->assertJsonPath('data.tasks.0.customer.name', 'متأخر')
            ->assertJsonPath('data.tasks.0.days_late', 3)
            ->assertJsonPath('data.tasks.1.customer.name', 'موعد')
            ->assertJsonPath('data.tasks.2.customer.name', 'مستلم')
            ->assertJsonPath('data.tasks.2.order.id', fn ($id) => $id !== null)
            ->assertJsonPath('data.tasks.3.customer.name', 'منقطع')
            ->assertJsonPath('data.tasks.3.reason.label', 'عميل منقطع');
        $this->assertStringContainsString('منقطع', (string) $response->json('data.tasks.3.message'));
        $this->assertStringNotContainsString(CustomerMessage::CUSTOMER_NAME_PLACEHOLDER, (string) $response->json('data.tasks.3.message'));
    }

    public function test_an_employee_given_the_work_after_the_days_run_gets_a_list_on_first_open(): void
    {
        // Arrange — the owner opens the screen first, while nobody holds the work yet
        $admin = $this->admin();
        $this->customer('أحمد', '2026-08-01');
        $this->getJson('/api/v1/followups/today', $this->headersOf($admin))->assertOk()->assertJsonPath('data.open_count', 0);
        $huda = $this->worker('هدى');

        // Act
        $this->onDay('2026-11-28', '12:00');
        $response = $this->getJson('/api/v1/followups/today', $this->headersOf($huda));

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.open_count', 1)
            ->assertJsonPath('data.tasks.0.customer.name', 'أحمد');
    }

    public function test_today_also_lists_what_was_done_today_with_its_outcome(): void
    {
        // Arrange — two lapsed tasks; one answered «مهتم» with a note
        $huda = $this->worker('هدى');
        $manager = $this->manager();
        $this->customer('أحمد', '2026-08-01');
        $this->customer('سارة', '2026-08-01');
        $this->generate();
        $first = CustomerFollowup::query()->where('assignee_id', $huda->id)->orderBy('id')->first();
        $this->onDay('2026-11-28', '10:30');
        $this->postJson("/api/v1/followups/{$first->id}/attempts", [
            'outcome' => 'interested',
            'note' => 'يريد عرض سعر',
        ], $this->headersOf($huda))->assertCreated();

        // Act
        $mine = $this->getJson('/api/v1/followups/today', $this->headersOf($huda));
        $byManager = $this->getJson("/api/v1/followups/today?assignee_id={$huda->id}", $this->headersOf($manager));

        // Assert
        $mine->assertOk()
            ->assertJsonPath('data.open_count', 1)
            ->assertJsonPath('data.done_today', 1)
            ->assertJsonCount(1, 'data.done')
            ->assertJsonPath('data.done.0.id', $first->id)
            ->assertJsonPath('data.done.0.status.key', 'done')
            ->assertJsonPath('data.done.0.outcome.label', 'مهتم')
            ->assertJsonPath('data.done.0.last_attempt.note', 'يريد عرض سعر')
            ->assertJsonPath('data.done.0.closed_at', fn ($at) => is_string($at) && $at !== '');
        $byManager->assertOk()->assertJsonCount(1, 'data.done');
    }

    public function test_a_done_card_shows_the_attempt_that_closed_it_not_a_later_one(): void
    {
        // Arrange — Huda closes Ahmed's task «مهتم» at 10:30, then reaches him again from his
        // page at noon with a complaint.
        $huda = $this->worker('هدى');
        $ahmed = $this->customer('أحمد', '2026-08-01');
        $this->generate();
        $task = $this->openTaskOf($ahmed);
        $this->onDay('2026-11-28', '10:30');
        $this->postJson("/api/v1/followups/{$task->id}/attempts", [
            'outcome' => 'interested',
            'note' => 'يريد عرض سعر',
        ], $this->headersOf($huda))->assertCreated();
        $this->onDay('2026-11-28', '12:00');
        $this->postJson("/api/v1/customers/{$ahmed->id}/followup-attempts", [
            'outcome' => 'complaint',
            'note' => 'تأخر التوصيل',
        ], $this->headersOf($huda))->assertCreated();

        // Act
        $response = $this->getJson('/api/v1/followups/today', $this->headersOf($huda));

        // Assert
        $response->assertOk()
            ->assertJsonCount(1, 'data.done')
            ->assertJsonPath('data.done.0.id', $task->id)
            ->assertJsonPath('data.done.0.last_attempt.outcome.key', 'interested')
            ->assertJsonPath('data.done.0.last_attempt.note', 'يريد عرض سعر')
            ->assertJsonPath('data.done.0.last_attempt.followup_id', $task->id);
    }

    public function test_a_colleagues_list_needs_view_all(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $reem = $this->worker('ريم');
        $manager = $this->manager();

        // Act
        $byReem = $this->getJson("/api/v1/followups/today?assignee_id={$huda->id}", $this->headersOf($reem));
        $byManager = $this->getJson("/api/v1/followups/today?assignee_id={$huda->id}", $this->headersOf($manager));
        $ownWithoutWork = $this->getJson('/api/v1/followups/today', $this->headersOf($manager));

        // Assert
        $byReem->assertForbidden();
        $byManager->assertOk();
        $ownWithoutWork->assertForbidden();
    }

    public function test_the_customer_log_shows_every_attempt_and_the_next_callback(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $sara = $this->customer('سارة');
        $this->postJson("/api/v1/customers/{$sara->id}/followup-attempts", ['outcome' => 'no_answer'], $this->headersOf($huda));
        $this->onDay('2026-11-28', '12:00');
        $this->postJson("/api/v1/customers/{$sara->id}/followup-attempts", [
            'outcome' => 'interested', 'note' => 'تتصل بعد العيد', 'callback_on' => '2026-12-06',
        ], $this->headersOf($huda));

        // Act
        $response = $this->getJson("/api/v1/customers/{$sara->id}/followups", $this->headersOf($huda));

        // Assert
        $response->assertOk()
            ->assertJsonCount(2, 'data.attempts')
            ->assertJsonPath('data.attempts.0.outcome.label', 'مهتم')
            ->assertJsonPath('data.attempts.0.note', 'تتصل بعد العيد')
            ->assertJsonPath('data.attempts.0.callback_on', '2026-12-06')
            ->assertJsonPath('data.attempts.0.reason', null)
            ->assertJsonPath('data.attempts.1.outcome.key', 'no_answer')
            ->assertJsonPath('data.open_task.reason.key', 'callback')
            ->assertJsonPath('data.open_task.due_on', '2026-12-06')
            ->assertJsonPath('data.marketing_opt_out', false);
    }

    public function test_the_log_is_closed_to_employees_without_a_follow_up_grant(): void
    {
        // Arrange
        $sara = $this->customer('سارة');
        $outsider = User::factory()->create();

        // Act / Assert
        $this->getJson("/api/v1/customers/{$sara->id}/followups", $this->headersOf($outsider))->assertForbidden();
    }

    public function test_the_manager_reads_and_changes_the_numbers(): void
    {
        // Arrange
        $manager = $this->manager();
        $headers = $this->headersOf($manager);

        // Act
        $before = $this->getJson('/api/v1/settings/followups', $headers);
        $saved = $this->putJson('/api/v1/settings/followups', ['daily_quota' => 8, 'off_days' => [5, 6]], $headers);
        $tooMany = $this->putJson('/api/v1/settings/followups', ['daily_quota' => 500], $headers);
        $everyDay = $this->putJson('/api/v1/settings/followups', ['off_days' => [1, 2, 3, 4, 5, 6, 7]], $headers);

        // Assert
        $before->assertOk()
            ->assertJsonPath('data.daily_quota', 5)
            ->assertJsonPath('data.lapsed_days', 60)
            ->assertJsonPath('data.delivered_after_days', 2)
            ->assertJsonPath('data.lapsed_cooldown_days', 30)
            ->assertJsonPath('data.not_interested_cooldown_days', 90)
            ->assertJsonPath('data.delivered_cooldown_days', 3)
            ->assertJsonPath('data.no_answer_tries', 3)
            ->assertJsonPath('data.owner_days', 90)
            ->assertJsonPath('data.order_window_days', 14)
            ->assertJsonPath('data.off_days', [5]);
        $saved->assertOk()->assertJsonPath('data.daily_quota', 8)->assertJsonPath('data.off_days', [5, 6]);
        $tooMany->assertStatus(422);
        $everyDay->assertStatus(422);
    }

    public function test_settings_are_closed_to_workers(): void
    {
        // Arrange
        $huda = $this->worker('هدى');

        // Act / Assert
        $this->putJson('/api/v1/settings/followups', ['daily_quota' => 8], $this->headersOf($huda))->assertForbidden();
    }

    public function test_the_manager_moves_one_task_or_all_of_them_but_only_to_a_worker(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $reem = $this->worker('ريم');
        $manager = $this->manager();
        foreach (range(1, 4) as $i) {
            $this->customer("عميل {$i}", '2026-08-01');
        }
        DB::table('company_settings')->update(['followup_daily_quota' => 2]);
        $this->generate();
        $headers = $this->headersOf($manager);
        $hudasFirst = CustomerFollowup::query()->where('assignee_id', $huda->id)->orderBy('id')->first();

        // Act
        $toManager = $this->patchJson("/api/v1/followups/{$hudasFirst->id}/assignee", ['assignee_id' => $manager->id], $headers);
        $all = $this->postJson('/api/v1/followups/reassign', ['from_user_id' => $huda->id, 'to_user_id' => $reem->id], $headers);
        $workers = $this->getJson('/api/v1/followups/workers', $headers);

        // Assert
        $toManager->assertStatus(422);
        $all->assertOk()->assertJsonPath('data.moved', 2);
        $this->assertCount(4, $this->namesOn($reem));
        $workers->assertOk()->assertJsonCount(2, 'data');
    }

    public function test_the_manager_lists_an_employees_open_tasks_and_moves_only_the_chosen_ones(): void
    {
        // Arrange — Huda: two lapsed tasks today and a callback ahead; Reem: one of her own
        $huda = $this->worker('هدى');
        $reem = $this->worker('ريم');
        $manager = $this->manager();
        DB::table('company_settings')->update(['followup_daily_quota' => 1]);
        foreach (range(1, 3) as $i) {
            $this->customer("عميل {$i}", '2026-08-01');
        }
        $this->generate();
        $hudas = CustomerFollowup::query()->where('assignee_id', $huda->id)->get();
        $callbackCustomer = $this->customer('موعد');
        $callback = CustomerFollowup::query()->forceCreate([
            'customer_id' => $callbackCustomer->id, 'reason' => 'callback', 'assignee_id' => $huda->id, 'due_on' => '2026-12-03',
        ]);
        $reemsOwn = CustomerFollowup::query()->where('assignee_id', $reem->id)->sole();
        $headers = $this->headersOf($manager);

        // Act
        $open = $this->getJson("/api/v1/followups/open/{$huda->id}", $headers);
        $moved = $this->postJson('/api/v1/followups/reassign', [
            'from_user_id' => $huda->id,
            'to_user_id' => $reem->id,
            // The callback, plus one of Reem's own — which is not Huda's and must not count.
            'followup_ids' => [$callback->id, $reemsOwn->id],
        ], $headers);
        $empty = $this->postJson('/api/v1/followups/reassign', [
            'from_user_id' => $huda->id, 'to_user_id' => $reem->id, 'followup_ids' => [],
        ], $headers);
        $byWorker = $this->getJson("/api/v1/followups/open/{$huda->id}", $this->headersOf($reem));

        // Assert
        $open->assertOk()->assertJsonCount($hudas->count() + 1, 'data')->assertJsonPath('data.'.$hudas->count().'.reason.key', 'callback');
        $moved->assertOk()->assertJsonPath('data.moved', 1);
        $this->assertSame($reem->id, $callback->refresh()->assignee_id);
        $this->assertTrue($hudas->every(fn (CustomerFollowup $task) => $task->refresh()->assignee_id === $huda->id));
        $empty->assertStatus(422);
        $byWorker->assertForbidden();
    }

    public function test_the_follow_up_employees_list_counts_open_late_and_done_today(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $this->worker('ريم');
        $viewer = User::factory()->create();
        $viewer->givePermissionTo(PermissionName::ViewAllCustomerFollowups->value);
        foreach (range(1, 3) as $i) {
            $this->customer("عميل {$i}", '2026-08-01');
        }
        DB::table('company_settings')->update(['followup_daily_quota' => 2]);
        $this->generate();
        $first = CustomerFollowup::query()->where('assignee_id', $huda->id)->orderBy('id')->first();
        $this->onDay('2026-11-29');
        $this->postJson("/api/v1/followups/{$first->id}/attempts", ['outcome' => 'interested'], $this->headersOf($huda))
            ->assertCreated();

        // Act
        $response = $this->getJson('/api/v1/followups/workers', $this->headersOf($viewer));
        $byWorker = $this->getJson('/api/v1/followups/workers', $this->headersOf($huda));

        // Assert — Huda had 2 from Saturday: one done today, one late; Reem had 1, late
        $rows = collect($response->assertOk()->json('data'))->keyBy('name');
        $this->assertSame([1, 1, 1], [$rows['هدى']['open_followups'], $rows['هدى']['late_followups'], $rows['هدى']['done_today']]);
        $this->assertSame([1, 1, 0], [$rows['ريم']['open_followups'], $rows['ريم']['late_followups'], $rows['ريم']['done_today']]);
        $byWorker->assertForbidden();
    }

    public function test_the_three_follow_up_texts_join_the_message_settings(): void
    {
        // Arrange
        $admin = $this->admin();

        // Act
        $response = $this->getJson('/api/v1/settings/customer-messages', $this->headersOf($admin));

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.messages.6.key', 'followup_lapsed')
            ->assertJsonPath('data.messages.7.key', 'followup_delivered')
            ->assertJsonPath('data.messages.8.key', 'followup_callback')
            ->assertJsonPath('data.messages.6.placeholders', [CustomerMessage::CUSTOMER_NAME_PLACEHOLDER]);
    }
}
