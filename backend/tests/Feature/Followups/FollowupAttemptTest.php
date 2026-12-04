<?php

declare(strict_types=1);

namespace Tests\Feature\Followups;

use App\Domain\Followup\Enums\FollowupCancelReason;
use App\Domain\Followup\Enums\FollowupOutcome;
use App\Domain\Followup\Enums\FollowupReason;
use App\Domain\Followup\Enums\FollowupStatus;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Models\CustomerFollowupAttempt;
use App\Domain\Identity\Models\User;
use Illuminate\Database\UniqueConstraintViolationException;

/**
 * Recording what happened (R4, R6) — D5, D8, D15 and the callback rules.
 *
 * Arrange - Act - Assert throughout.
 */
class FollowupAttemptTest extends FollowupTestCase
{
    public function test_an_outcome_closes_the_task_and_lands_in_the_log(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $ahmed = $this->customer('أحمد', '2026-08-01');
        $this->generate();
        $task = $this->openTaskOf($ahmed);

        // Act
        $response = $this->postJson("/api/v1/followups/{$task->id}/attempts", [
            'outcome' => 'interested',
            'note' => 'يريد عرض سعر لـ 1000 كيس',
        ], $this->headersOf($huda));

        // Assert
        $response->assertCreated()
            ->assertJsonPath('data.attempt.outcome.key', 'interested')
            ->assertJsonPath('data.attempt.reason.key', 'lapsed')
            ->assertJsonPath('data.attempt.user.name', 'هدى')
            ->assertJsonPath('data.open_task', null);
        $task->refresh();
        $this->assertSame(FollowupStatus::Done, $task->status);
        $this->assertSame(FollowupOutcome::Interested, $task->outcome);
        $this->assertSame($huda->id, $task->closed_by);
    }

    public function test_d8_no_answer_comes_back_tomorrow_and_closes_on_the_third_try(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $ahmed = $this->customer('أحمد', '2026-08-01');
        $this->generate();
        $task = $this->openTaskOf($ahmed);
        $headers = $this->headersOf($huda);

        // Act — Saturday, Sunday, Monday
        $this->postJson("/api/v1/followups/{$task->id}/attempts", ['outcome' => 'no_answer'], $headers)->assertCreated();
        $afterFirst = $task->refresh()->due_on->toDateString();
        $this->onDay('2026-11-29');
        $this->postJson("/api/v1/followups/{$task->id}/attempts", ['outcome' => 'no_answer'], $headers)->assertCreated();
        $this->onDay('2026-11-30');
        $this->postJson("/api/v1/followups/{$task->id}/attempts", ['outcome' => 'no_answer'], $headers)->assertCreated();

        // Assert
        $this->assertSame('2026-11-29', $afterFirst);
        $task->refresh();
        $this->assertSame(FollowupStatus::Done, $task->status);
        $this->assertSame(FollowupOutcome::NoAnswer, $task->outcome);
        $this->assertSame(3, $task->no_answer_count);
    }

    public function test_d8_no_answer_on_thursday_skips_friday(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $this->onDay('2026-11-26'); // Thursday
        $ahmed = $this->customer('أحمد', '2026-08-01');
        $this->generate();
        $task = $this->openTaskOf($ahmed);

        // Act
        $this->postJson("/api/v1/followups/{$task->id}/attempts", ['outcome' => 'no_answer'], $this->headersOf($huda));

        // Assert
        $this->assertSame('2026-11-28', $task->refresh()->due_on->toDateString());
    }

    public function test_follow_up_later_makes_a_callback_and_a_friday_one_shows_on_saturday(): void
    {
        // Arrange
        $reem = $this->worker('ريم');
        $sara = $this->customer('سارة', '2026-08-01');
        $this->generate();
        $task = $this->openTaskOf($sara);

        // Act — the customer asked for Friday 2026-12-04
        $this->postJson("/api/v1/followups/{$task->id}/attempts", [
            'outcome' => 'follow_up_later',
            'callback_on' => '2026-12-04',
        ], $this->headersOf($reem))->assertCreated();

        // Assert
        $callback = $this->openTaskOf($sara);
        $this->assertSame(FollowupReason::Callback, $callback->reason);
        $this->assertSame($reem->id, $callback->assignee_id);
        $this->assertSame('2026-12-05', $callback->due_on->toDateString());
        $this->assertSame('2026-12-04', $callback->agreed_on->toDateString());
    }

    public function test_the_callback_shows_on_its_day_and_not_before(): void
    {
        // Arrange
        $reem = $this->worker('ريم');
        $sara = $this->customer('سارة');
        $this->postJson("/api/v1/customers/{$sara->id}/followup-attempts", [
            'outcome' => 'follow_up_later',
            'callback_on' => '2026-12-01',
        ], $this->headersOf($reem))->assertCreated();
        $headers = $this->headersOf($reem);

        // Act
        $this->onDay('2026-11-30');
        $before = $this->getJson('/api/v1/followups/today', $headers)->json('data.tasks');
        $this->onDay('2026-12-01');
        $on = $this->getJson('/api/v1/followups/today', $headers)->json('data.tasks');

        // Assert
        $this->assertSame([], $before);
        $this->assertCount(1, $on);
        $this->assertSame('callback', $on[0]['reason']['key']);
    }

    public function test_follow_up_later_needs_a_day_and_not_interested_refuses_one(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $sara = $this->customer('سارة');
        $headers = $this->headersOf($huda);

        // Act
        $missing = $this->postJson("/api/v1/customers/{$sara->id}/followup-attempts", ['outcome' => 'follow_up_later'], $headers);
        $refused = $this->postJson("/api/v1/customers/{$sara->id}/followup-attempts", [
            'outcome' => 'not_interested',
            'callback_on' => '2026-12-10',
        ], $headers);
        $past = $this->postJson("/api/v1/customers/{$sara->id}/followup-attempts", [
            'outcome' => 'interested',
            'callback_on' => '2026-11-28',
        ], $headers);
        $unknown = $this->postJson("/api/v1/customers/{$sara->id}/followup-attempts", ['outcome' => 'maybe'], $headers);

        // Assert
        $missing->assertStatus(422)->assertJsonPath('message', 'حدّد موعد المتابعة');
        $refused->assertStatus(422)->assertJsonPath('message', 'لا يُحدَّد موعد متابعة مع هذه النتيجة');
        $past->assertStatus(422);
        $unknown->assertStatus(422);
        $this->assertSame(0, CustomerFollowupAttempt::query()->count());
    }

    public function test_d5_do_not_contact_opts_the_customer_out_and_no_task_comes_again(): void
    {
        // Arrange
        $reem = $this->worker('ريم');
        $khaled = $this->customer('خالد', '2026-08-01');
        $this->generate();
        $task = $this->openTaskOf($khaled);

        // Act
        $this->postJson("/api/v1/followups/{$task->id}/attempts", ['outcome' => 'do_not_contact'], $this->headersOf($reem))
            ->assertCreated()
            ->assertJsonPath('data.marketing_opt_out', true);
        $this->onDay('2027-03-01');
        $this->generate();

        // Assert
        $this->assertNotNull($khaled->refresh()->marketing_opt_out_at);
        $this->assertSame($reem->id, $khaled->marketing_opt_out_by);
        $this->assertNull($this->openTaskOf($khaled));
    }

    public function test_d5_the_manager_switches_opt_out_and_it_cancels_a_callback(): void
    {
        // Arrange
        $reem = $this->worker('ريم');
        $manager = $this->manager();
        $khaled = $this->customer('خالد');
        $this->postJson("/api/v1/customers/{$khaled->id}/followup-attempts", [
            'outcome' => 'interested',
            'callback_on' => '2026-12-05',
        ], $this->headersOf($reem))->assertCreated();
        $callback = $this->openTaskOf($khaled);

        // Act
        $on = $this->patchJson("/api/v1/customers/{$khaled->id}/marketing-opt-out", ['opt_out' => true], $this->headersOf($manager));
        $byWorker = $this->patchJson("/api/v1/customers/{$khaled->id}/marketing-opt-out", ['opt_out' => false], $this->headersOf($reem));

        // Assert
        $on->assertOk()->assertJsonPath('data.marketing_opt_out', true);
        $byWorker->assertForbidden();
        $callback->refresh();
        $this->assertSame(FollowupStatus::Cancelled, $callback->status);
        $this->assertSame(FollowupCancelReason::OptedOut, $callback->cancel_reason);
    }

    public function test_from_the_customer_page_the_attempt_lands_on_the_open_task(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $reem = $this->worker('ريم');
        $ahmed = $this->customer('أحمد', '2026-08-01');
        $this->generate();
        $task = $this->openTaskOf($ahmed);

        // Act — Reem reaches him from his page, though the task is Huda's
        $this->postJson("/api/v1/customers/{$ahmed->id}/followup-attempts", ['outcome' => 'complaint', 'note' => 'تأخر التوصيل'], $this->headersOf($reem))
            ->assertCreated();

        // Assert
        $this->assertSame($huda->id, $task->assignee_id);
        $this->assertSame(FollowupStatus::Done, $task->refresh()->status);
        $attempt = CustomerFollowupAttempt::query()->sole();
        $this->assertSame($task->id, $attempt->followup_id);
        $this->assertSame($reem->id, $attempt->user_id);
    }

    public function test_a_closed_task_refuses_another_attempt_and_workers_only_may_record(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $ahmed = $this->customer('أحمد', '2026-08-01');
        $this->generate();
        $task = $this->openTaskOf($ahmed);
        $this->postJson("/api/v1/followups/{$task->id}/attempts", ['outcome' => 'interested'], $this->headersOf($huda));
        $outsider = User::factory()->create();

        // Act
        $again = $this->postJson("/api/v1/followups/{$task->id}/attempts", ['outcome' => 'interested'], $this->headersOf($huda));
        $forbidden = $this->postJson("/api/v1/customers/{$ahmed->id}/followup-attempts", ['outcome' => 'interested'], $this->headersOf($outsider));

        // Assert
        $again->assertStatus(422);
        $forbidden->assertForbidden();
        $this->assertSame(1, CustomerFollowupAttempt::query()->count());
    }

    public function test_one_open_task_per_customer_is_enforced_by_the_database(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $ahmed = $this->customer('أحمد', '2026-08-01');
        $this->generate();

        // Act / Assert
        $this->expectException(UniqueConstraintViolationException::class);
        CustomerFollowup::query()->forceCreate([
            'customer_id' => $ahmed->id,
            'reason' => FollowupReason::Callback,
            'assignee_id' => $huda->id,
            'due_on' => '2026-12-01',
        ]);
    }
}
