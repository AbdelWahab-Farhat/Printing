<?php

declare(strict_types=1);

namespace App\Domain\Followup\Queries;

use App\Domain\Followup\Enums\FollowupOutcome;
use App\Domain\Followup\Models\CustomerFollowupAttempt;
use App\Domain\Followup\Support\FollowupCalendar;
use App\Domain\Order\Models\Order;
use Carbon\CarbonImmutable;

/**
 * Which confirmed orders follow-up earned, and for whom — CUSTOMER-FOLLOWUP-PLAN.md D10–D13.
 *
 * - **Direct** (D11): the order a «تم إنشاء طلب» named.
 * - **After contact** (D12): the customer's first confirmed order placed within the window after
 *   a real contact (anything but «لم يرد»), when no attempt named it.
 * - **Once** (D13): an order goes to one contact at most. Direct wins; otherwise the latest contact
 *   before the order. A contact earns one order at most, so a second order inside the same window
 *   is the customer's own.
 *
 * Worked out when asked, never stored: an order cancelled later simply stops being confirmed and
 * drops out of every figure (D10). An order counts in the period it was **placed** in.
 *
 * Orders placed up to one window before the period are walked too (and reported nowhere), so a
 * contact whose first order fell just before the period cannot earn a second one inside it.
 */
final class FollowupAttribution
{
    public const DIRECT = 'direct';

    public const AFTER_CONTACT = 'after_contact';

    /**
     * @return list<array{order: Order, user_id: int, kind: string, attempt_id: int}>
     */
    public function credits(string $from, string $to, int $windowDays): array
    {
        $periodStart = FollowupCalendar::startOf($from);
        $periodEnd = FollowupCalendar::startOf(FollowupCalendar::addDays($to, 1));
        $walkStart = FollowupCalendar::startOf(FollowupCalendar::addDays($from, -$windowDays));

        $orders = FollowupOrders::confirmed(Order::query())
            ->where('placed_at', '>=', $walkStart)
            ->where('placed_at', '<', $periodEnd)
            ->whereIn('customer_id', CustomerFollowupAttempt::query()->select('customer_id'))
            ->with('customer:id,name')
            ->orderBy('placed_at')
            ->orderBy('id')
            ->get(['id', 'code', 'customer_id', 'placed_at', 'grand_total']);

        if ($orders->isEmpty()) {
            return [];
        }

        $direct = CustomerFollowupAttempt::query()
            ->whereIn('order_id', $orders->modelKeys())
            ->get(['id', 'user_id', 'order_id'])
            ->keyBy('order_id');

        /** @var array<int, list<CustomerFollowupAttempt>> $contacts customer id => contacts, oldest first */
        $contacts = [];

        CustomerFollowupAttempt::query()
            ->whereIn('customer_id', $orders->pluck('customer_id')->unique()->values()->all())
            ->where('outcome', '!=', FollowupOutcome::NoAnswer->value)
            ->where('contacted_at', '>=', FollowupCalendar::startOf(FollowupCalendar::addDays($from, -2 * $windowDays)))
            ->where('contacted_at', '<', $periodEnd)
            ->orderBy('contacted_at')
            ->orderBy('id')
            ->get(['id', 'customer_id', 'user_id', 'contacted_at', 'order_id'])
            ->each(function (CustomerFollowupAttempt $attempt) use (&$contacts): void {
                $contacts[(int) $attempt->customer_id][] = $attempt;
            });

        // A contact that named an order directly has earned its one order already.
        $used = array_fill_keys($direct->pluck('id')->map(fn ($id) => (int) $id)->all(), true);
        $credits = [];

        foreach ($orders as $order) {
            $placedAt = CarbonImmutable::parse($order->placed_at);
            $credit = null;

            // Every unused contact this order falls inside the window of. This order is the first
            // after each of them, so all of them are spent by it — whoever gets the credit.
            $eligible = [];

            foreach ($contacts[(int) $order->customer_id] ?? [] as $contact) {
                $at = CarbonImmutable::parse($contact->contacted_at);

                if ($at->greaterThan($placedAt)) {
                    break;
                }

                if (! isset($used[(int) $contact->id]) && $placedAt->lessThan($at->addDays($windowDays))) {
                    $eligible[] = $contact;
                }
            }

            if (isset($direct[$order->id])) {
                $attempt = $direct[$order->id];
                $credit = ['user_id' => (int) $attempt->user_id, 'kind' => self::DIRECT, 'attempt_id' => (int) $attempt->id];
            } elseif ($eligible !== []) {
                $latest = $eligible[array_key_last($eligible)];
                $credit = ['user_id' => (int) $latest->user_id, 'kind' => self::AFTER_CONTACT, 'attempt_id' => (int) $latest->id];
            }

            foreach ($eligible as $contact) {
                $used[(int) $contact->id] = true;
            }

            if ($credit !== null && $placedAt->greaterThanOrEqualTo($periodStart)) {
                $credits[] = ['order' => $order, ...$credit];
            }
        }

        return $credits;
    }
}
