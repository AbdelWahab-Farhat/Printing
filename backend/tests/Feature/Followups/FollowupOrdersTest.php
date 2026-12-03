<?php

declare(strict_types=1);

namespace Tests\Feature\Followups;

use App\Domain\Customer\Models\Customer;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Models\CustomerFollowupAttempt;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Enums\OrderType;
use App\Domain\Order\Models\Order;
use Illuminate\Support\Facades\DB;
use Illuminate\Testing\TestResponse;

/**
 * Orders that follow-up earned — D10 to D13 of CUSTOMER-FOLLOWUP-PLAN.md, and the board.
 *
 * Arrange - Act - Assert throughout.
 */
class FollowupOrdersTest extends FollowupTestCase
{
    private function board(string $from, string $to, ?User $reader = null, array $query = []): TestResponse
    {
        $reader ??= $this->manager();

        return $this->getJson('/api/v1/followups/board?'.http_build_query(['from' => $from, 'to' => $to, ...$query]), $this->headersOf($reader));
    }

    private function link(User $worker, Customer $customer, Order $order, string $outcome = 'order_created'): TestResponse
    {
        return $this->postJson("/api/v1/customers/{$customer->id}/followup-attempts", [
            'outcome' => $outcome,
            'order_id' => $order->id,
        ], $this->headersOf($worker));
    }

    // ── D11 — the direct link ─────────────────────────────────────────────────────────────────

    public function test_d11_an_order_is_linked_once_to_its_own_customer_and_only_with_order_created(): void
    {
        // Arrange
        $reem = $this->worker('ريم');
        $huda = $this->worker('هدى');
        $ahmed = $this->customer('أحمد');
        $sara = $this->customer('سارة');
        $order = $this->order($ahmed, '2026-11-28', OrderStatus::NoDeposit);
        $old = $this->order($ahmed, '2026-11-01', OrderStatus::NoDeposit);
        $cancelled = $this->order($ahmed, '2026-11-27', OrderStatus::Cancelled);

        // Act
        $picker = $this->getJson("/api/v1/customers/{$ahmed->id}/followup-orders", $this->headersOf($reem));
        $wrongOutcome = $this->link($reem, $ahmed, $order, 'interested');
        $wrongCustomer = $this->link($reem, $sara, $order);
        $tooOld = $this->link($reem, $ahmed, $old);
        $dead = $this->link($reem, $ahmed, $cancelled);
        $linked = $this->link($reem, $ahmed, $order);
        $twice = $this->link($huda, $ahmed, $order);

        // Assert
        $picker->assertOk()->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', $order->id);
        $wrongOutcome->assertStatus(422);
        $wrongCustomer->assertStatus(422);
        $tooOld->assertStatus(422);
        $dead->assertStatus(422);
        $linked->assertCreated()->assertJsonPath('data.attempt.order.id', $order->id);
        $twice->assertStatus(422);
        $this->assertSame(1, CustomerFollowupAttempt::query()->whereNotNull('order_id')->count());
    }

    public function test_d11_the_new_order_from_a_task_closes_the_task_as_order_created(): void
    {
        // Arrange
        $reem = $this->worker('ريم');
        $ahmed = $this->customer('أحمد', '2026-08-01');
        $this->generate();
        $task = $this->openTaskOf($ahmed);
        $order = $this->order($ahmed, '2026-11-28', OrderStatus::New);

        // Act
        $response = $this->postJson("/api/v1/followups/{$task->id}/attempts", [
            'outcome' => 'order_created',
            'order_id' => $order->id,
        ], $this->headersOf($reem));

        // Assert
        $response->assertCreated()->assertJsonPath('data.open_task', null);
        $this->assertSame('order_created', $task->refresh()->outcome->value);
    }

    // ── D10, D12, D13 — what the board credits ────────────────────────────────────────────────

    public function test_d10_only_confirmed_orders_count_and_a_cancelled_one_drops_out(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $a = $this->customer('جديدة');
        $this->link($huda, $a, $this->order($a, '2026-11-28', OrderStatus::New))->assertCreated();
        $b = $this->customer('بدون عربون');
        $this->link($huda, $b, $this->order($b, '2026-11-28', OrderStatus::NoDeposit))->assertCreated();
        $c = $this->customer('ملغاة');
        $cancelLater = $this->order($c, '2026-11-28', OrderStatus::DepositPaid);
        $this->link($huda, $c, $cancelLater)->assertCreated();
        $d = $this->customer('فوري');
        $this->link($huda, $d, $this->order($d, '2026-11-28', OrderStatus::New, null, ['order_type' => OrderType::Instant]))->assertCreated();
        $cancelLater->forceFill(['status' => OrderStatus::Cancelled])->save();

        // Act
        $response = $this->board('2026-11-01', '2026-11-30');

        // Assert — «بدون عربون» and the instant order; not «جديدة», not the cancelled one
        $response->assertOk()
            ->assertJsonPath('data.totals.orders.direct.count', 2)
            ->assertJsonCount(2, 'data.orders');
    }

    public function test_d12_an_order_within_fourteen_days_of_a_real_contact_counts_after_contact(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $sara = $this->customer('سارة');
        $this->attemptOn($sara, $huda, '2026-11-10', 'interested');
        $this->order($sara, '2026-11-18', OrderStatus::NoDeposit);                 // 8 days: counts
        $nour = $this->customer('نور');
        $this->attemptOn($nour, $huda, '2026-11-10', 'interested');
        $this->order($nour, '2026-11-30', OrderStatus::NoDeposit);                 // 20 days: not
        $ali = $this->customer('علي');
        $this->attemptOn($ali, $huda, '2026-11-10', 'no_answer');
        $this->order($ali, '2026-11-12', OrderStatus::NoDeposit);                  // nobody spoke
        $this->onDay('2026-12-05');

        // Act
        $response = $this->board('2026-11-01', '2026-11-30');

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.totals.orders.after_contact.count', 1)
            ->assertJsonPath('data.totals.orders.direct.count', 0)
            ->assertJsonPath('data.orders.0.customer_name', 'سارة')
            ->assertJsonPath('data.orders.0.kind', 'after_contact');
    }

    public function test_d13_the_latest_contact_wins_and_a_contact_earns_one_order(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $reem = $this->worker('ريم');
        $sara = $this->customer('سارة');
        $this->attemptOn($sara, $huda, '2026-11-05', 'interested');
        $this->attemptOn($sara, $reem, '2026-11-12', 'interested');
        $this->order($sara, '2026-11-15', OrderStatus::NoDeposit);
        $this->order($sara, '2026-11-20', OrderStatus::NoDeposit); // a second order: her own

        // Act
        $response = $this->board('2026-11-01', '2026-11-30');

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.totals.orders.after_contact.count', 1)
            ->assertJsonPath('data.orders.0.user.name', 'ريم');
    }

    public function test_d13_direct_beats_after_contact_and_the_order_counts_once(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $reem = $this->worker('ريم');
        $ahmed = $this->customer('أحمد');
        $this->onDay('2026-11-20');
        $this->postJson("/api/v1/customers/{$ahmed->id}/followup-attempts", ['outcome' => 'interested'], $this->headersOf($huda))
            ->assertCreated();
        $order = $this->order($ahmed, '2026-11-25', OrderStatus::NoDeposit, null, ['grand_total' => '750.00']);
        $this->onDay('2026-11-25', '12:00');
        $this->link($reem, $ahmed, $order)->assertCreated();
        $this->onDay('2026-11-28');

        // Act
        $response = $this->board('2026-11-01', '2026-11-30');

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.totals.orders.direct.count', 1)
            ->assertJsonPath('data.totals.orders.direct.value', '750.00')
            ->assertJsonPath('data.totals.orders.after_contact.count', 0)
            ->assertJsonCount(1, 'data.orders');
        $rows = collect($response->json('data.employees'))->keyBy('user.name');
        $this->assertSame(1, $rows['ريم']['orders']['direct']['count']);
        $this->assertSame(0, $rows['هدى']['orders']['after_contact']['count']);
    }

    // ── the board ─────────────────────────────────────────────────────────────────────────────

    public function test_the_board_counts_tasks_contacts_and_outcomes_per_employee(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $reem = $this->worker('ريم');
        foreach (range(1, 4) as $i) {
            $this->customer("عميل {$i}", '2026-08-01');
        }
        DB::table('company_settings')->update(['followup_daily_quota' => 2]);
        $this->generate();
        $hudas = CustomerFollowup::query()->where('assignee_id', $huda->id)->orderBy('id')->get();
        $this->postJson("/api/v1/followups/{$hudas[0]->id}/attempts", ['outcome' => 'interested'], $this->headersOf($huda))->assertCreated();
        $this->postJson("/api/v1/followups/{$hudas[1]->id}/attempts", ['outcome' => 'no_answer'], $this->headersOf($huda))->assertCreated();
        $this->onDay('2026-11-30'); // Reem's two and Huda's «لم يرد» are late now

        // Act
        $response = $this->board('2026-11-28', '2026-11-30');
        $onlyHuda = $this->board('2026-11-28', '2026-11-30', null, ['user_id' => $huda->id]);

        // Assert
        $rows = collect($response->json('data.employees'))->keyBy('user.name');
        $this->assertSame(['due' => 2, 'done' => 1, 'open' => 1, 'late' => 1], array_intersect_key($rows['هدى'], array_flip(['due', 'done', 'open', 'late'])));
        $this->assertSame(['due' => 2, 'done' => 0, 'open' => 2, 'late' => 2], array_intersect_key($rows['ريم'], array_flip(['due', 'done', 'open', 'late'])));
        $this->assertSame(2, $rows['هدى']['attempts']);
        $this->assertSame(1, $rows['هدى']['contacts']);
        $this->assertSame(1, $rows['هدى']['customers_contacted']);
        $outcomes = collect($rows['هدى']['outcomes'])->pluck('count', 'key');
        $this->assertSame(1, $outcomes['interested']);
        $this->assertSame(1, $outcomes['no_answer']);
        $response->assertJsonPath('data.totals.due', 4)->assertJsonPath('data.totals.late', 3);
        $onlyHuda->assertOk()->assertJsonCount(1, 'data.employees')->assertJsonPath('data.totals.due', 2);
    }

    public function test_d9_a_task_moved_while_late_stays_late_for_the_one_it_sat_with(): void
    {
        // Arrange — two lapsed tasks each on Saturday 11-28. That day, on its due day (not late),
        // one of Reem's goes to Huda. Monday 11-30 Huda is on leave: her three, now late, go to
        // Reem, who closes one of them.
        $huda = $this->worker('هدى');
        $reem = $this->worker('ريم');
        $manager = $this->manager();
        foreach (range(1, 4) as $i) {
            $this->customer("عميل {$i}", '2026-08-01');
        }
        DB::table('company_settings')->update(['followup_daily_quota' => 2]);
        $this->generate();
        $reemsFirst = CustomerFollowup::query()->where('assignee_id', $reem->id)->orderBy('id')->first();
        $this->patchJson("/api/v1/followups/{$reemsFirst->id}/assignee", ['assignee_id' => $huda->id], $this->headersOf($manager))
            ->assertOk();
        $this->onDay('2026-11-30');
        $this->postJson('/api/v1/followups/reassign', ['from_user_id' => $huda->id, 'to_user_id' => $reem->id], $this->headersOf($manager))
            ->assertOk()->assertJsonPath('data.moved', 3);
        $closed = CustomerFollowup::query()->where('assignee_id', $reem->id)->where('id', '!=', $reemsFirst->id)->orderBy('id')->first();
        $this->postJson("/api/v1/followups/{$closed->id}/attempts", ['outcome' => 'interested'], $this->headersOf($reem))
            ->assertCreated();

        // Act
        $response = $this->board('2026-11-28', '2026-11-30');
        $beforeTheMove = $this->board('2026-11-28', '2026-11-29');
        $afterTheMove = $this->board('2026-12-01', '2026-12-01');
        $onlyHuda = $this->board('2026-11-28', '2026-11-30', null, ['user_id' => $huda->id]);

        // Assert — the three count as Huda's late; the one moved on its due day does not count
        // twice for Reem; totals count each task once.
        $figures = fn (TestResponse $board, string $name) => array_intersect_key(
            collect($board->json('data.employees'))->keyBy('user.name')[$name],
            array_flip(['due', 'done', 'open', 'late']),
        );
        $this->assertSame(['due' => 3, 'done' => 0, 'open' => 0, 'late' => 3], $figures($response, 'هدى'));
        $this->assertSame(['due' => 4, 'done' => 1, 'open' => 3, 'late' => 3], $figures($response, 'ريم'));
        $response->assertJsonPath('data.totals.due', 4)
            ->assertJsonPath('data.totals.done', 1)
            ->assertJsonPath('data.totals.open', 3)
            ->assertJsonPath('data.totals.late', 4);
        $this->assertSame(3, $figures($beforeTheMove, 'هدى')['late']);
        $this->assertSame(0, $figures($afterTheMove, 'هدى')['late']);
        $onlyHuda->assertJsonPath('data.totals.due', 3)->assertJsonPath('data.totals.late', 3);
        $this->assertSame(4, DB::table('customer_followup_moves')->where('moved_by', $manager->id)->count());
        $this->assertSame(3, DB::table('customer_followup_moves')->whereColumn('due_on', '<', 'moved_on')->count());
    }

    public function test_the_board_is_for_view_all_or_manage_and_a_year_at_most(): void
    {
        // Arrange
        $huda = $this->worker('هدى');

        // Act / Assert
        $this->board('2026-11-01', '2026-11-30', $huda)->assertForbidden();
        $this->board('2025-01-01', '2026-11-30')->assertStatus(422);
        $this->board('2026-11-30', '2026-11-01')->assertStatus(422);
    }

    // ── the attempts behind a board number ────────────────────────────────────────────────────

    private function boardAttempts(string $from, string $to, array $query = [], ?User $reader = null): TestResponse
    {
        $reader ??= $this->manager();

        return $this->getJson('/api/v1/followups/board/attempts?'.http_build_query(['from' => $from, 'to' => $to, ...$query]), $this->headersOf($reader));
    }

    public function test_each_board_number_opens_the_attempts_it_counted(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $reem = $this->worker('ريم');
        foreach (range(1, 4) as $i) {
            $this->customer("عميل {$i}", '2026-08-01');
        }
        DB::table('company_settings')->update(['followup_daily_quota' => 2]);
        $this->generate();
        $hudas = CustomerFollowup::query()->where('assignee_id', $huda->id)->orderBy('id')->get();
        $reems = CustomerFollowup::query()->where('assignee_id', $reem->id)->orderBy('id')->get();
        $this->postJson("/api/v1/followups/{$hudas[0]->id}/attempts", ['outcome' => 'interested'], $this->headersOf($huda))->assertCreated();
        $this->postJson("/api/v1/followups/{$hudas[1]->id}/attempts", ['outcome' => 'no_answer'], $this->headersOf($huda))->assertCreated();
        $this->onDay('2026-11-28', '09:00');
        $this->postJson("/api/v1/followups/{$reems[0]->id}/attempts", [
            'outcome' => 'complaint',
            'note' => 'الطباعة باهتة',
        ], $this->headersOf($reem))->assertCreated();
        $board = $this->board('2026-11-28', '2026-11-28');

        // Act
        $all = $this->boardAttempts('2026-11-28', '2026-11-28');
        $hudaAttempts = $this->boardAttempts('2026-11-28', '2026-11-28', ['user_id' => $huda->id]);
        $contacts = $this->boardAttempts('2026-11-28', '2026-11-28', ['scope' => 'contacts']);
        $done = $this->boardAttempts('2026-11-28', '2026-11-28', ['scope' => 'done']);
        $complaints = $this->boardAttempts('2026-11-28', '2026-11-28', ['outcome' => 'complaint']);
        $otherDay = $this->boardAttempts('2026-11-29', '2026-11-30');

        // Assert
        $all->assertOk()->assertJsonPath('meta.total', $board->json('data.totals.attempts'));
        $hudaAttempts->assertJsonPath('meta.total', 2);
        $contacts->assertJsonPath('meta.total', $board->json('data.totals.contacts'));
        $done->assertJsonPath('meta.total', $board->json('data.totals.done'));
        $this->assertSame(['complaint', 'interested'], array_column(array_column($done->json('data'), 'outcome'), 'key'));
        $complaints->assertJsonPath('meta.total', 1)
            ->assertJsonPath('data.0.customer.id', $reems[0]->customer_id)
            ->assertJsonPath('data.0.user.name', 'ريم')
            ->assertJsonPath('data.0.note', 'الطباعة باهتة');
        $otherDay->assertJsonPath('meta.total', 0);
    }

    public function test_done_lists_only_the_attempt_that_closed_the_task(): void
    {
        // Arrange
        $huda = $this->worker('هدى');
        $ahmed = $this->customer('أحمد', '2026-08-01');
        $sara = $this->customer('سارة');
        DB::table('company_settings')->update(['followup_no_answer_tries' => 2]);
        $this->generate();
        $task = $this->openTaskOf($ahmed);
        $this->postJson("/api/v1/followups/{$task->id}/attempts", ['outcome' => 'no_answer'], $this->headersOf($huda))->assertCreated();
        $this->onDay('2026-11-29');
        $this->postJson("/api/v1/followups/{$task->id}/attempts", ['outcome' => 'no_answer'], $this->headersOf($huda))->assertCreated();
        // From the customer page, with no task open: an attempt, not a closed task.
        $this->postJson("/api/v1/customers/{$sara->id}/followup-attempts", ['outcome' => 'interested'], $this->headersOf($huda))->assertCreated();

        // Act
        $attempts = $this->boardAttempts('2026-11-28', '2026-11-29');
        $done = $this->boardAttempts('2026-11-28', '2026-11-29', ['scope' => 'done']);

        // Assert
        $attempts->assertJsonPath('meta.total', 3);
        $done->assertJsonPath('meta.total', 1)
            ->assertJsonPath('data.0.followup_id', $task->id)
            ->assertJsonPath('data.0.id', CustomerFollowupAttempt::query()->where('followup_id', $task->id)->max('id'));
        $this->board('2026-11-28', '2026-11-29')->assertJsonPath('data.totals.done', 1);
    }

    public function test_the_attempt_list_is_for_view_all_or_manage(): void
    {
        // Arrange
        $huda = $this->worker('هدى');

        // Act / Assert
        $this->boardAttempts('2026-11-01', '2026-11-30', [], $huda)->assertForbidden();
        $this->boardAttempts('2026-11-01', '2026-11-30', ['scope' => 'everything'])->assertStatus(422);
        $this->boardAttempts('2026-11-01', '2026-11-30', ['outcome' => 'angry'])->assertStatus(422);
        $this->boardAttempts('2025-01-01', '2026-11-30')->assertStatus(422);
    }
}
