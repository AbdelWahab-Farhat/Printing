<?php

declare(strict_types=1);

namespace App\Domain\Followup\Support;

use App\Domain\Settings\Models\CompanySetting;

/**
 * The follow-up numbers as one value, read once per run from «إعدادات المتابعة».
 *
 * Every number in CUSTOMER-FOLLOWUP-PLAN.md §3 is here and nowhere else; the defaults are the
 * migration's, repeated only for a row that somehow holds a null.
 */
final readonly class FollowupPolicy
{
    /**
     * @param  list<int>  $offDays  ISO weekdays (1 = Monday … 7 = Sunday) with no tasks.
     */
    public function __construct(
        public int $dailyQuota = 5,
        public int $lapsedDays = 60,
        public int $deliveredAfterDays = 2,
        public int $lapsedCooldownDays = 30,
        public int $notInterestedCooldownDays = 90,
        public int $deliveredCooldownDays = 3,
        public int $noAnswerTries = 3,
        public int $ownerDays = 90,
        public array $offDays = [5],
        public int $orderWindowDays = 14,
    ) {}

    /**
     * The column names and the keys the settings screen sends — one list, so the two agree.
     */
    public const COLUMNS = [
        'daily_quota' => 'followup_daily_quota',
        'lapsed_days' => 'followup_lapsed_days',
        'delivered_after_days' => 'followup_delivered_after_days',
        'lapsed_cooldown_days' => 'followup_lapsed_cooldown_days',
        'not_interested_cooldown_days' => 'followup_not_interested_cooldown_days',
        'delivered_cooldown_days' => 'followup_delivered_cooldown_days',
        'no_answer_tries' => 'followup_no_answer_tries',
        'owner_days' => 'followup_owner_days',
        'off_days' => 'followup_off_days',
        'order_window_days' => 'followup_order_window_days',
    ];

    public static function fromSettings(CompanySetting $settings): self
    {
        $offDays = is_array($settings->followup_off_days) ? $settings->followup_off_days : [5];

        return new self(
            dailyQuota: max(0, (int) ($settings->followup_daily_quota ?? 5)),
            lapsedDays: max(1, (int) ($settings->followup_lapsed_days ?? 60)),
            deliveredAfterDays: max(0, (int) ($settings->followup_delivered_after_days ?? 2)),
            lapsedCooldownDays: max(0, (int) ($settings->followup_lapsed_cooldown_days ?? 30)),
            notInterestedCooldownDays: max(0, (int) ($settings->followup_not_interested_cooldown_days ?? 90)),
            deliveredCooldownDays: max(0, (int) ($settings->followup_delivered_cooldown_days ?? 3)),
            noAnswerTries: max(1, (int) ($settings->followup_no_answer_tries ?? 3)),
            ownerDays: max(0, (int) ($settings->followup_owner_days ?? 90)),
            offDays: array_values(array_map('intval', $offDays)),
            orderWindowDays: max(1, (int) ($settings->followup_order_window_days ?? 14)),
        );
    }

    /**
     * Reads back what {@see toArray()} wrote — the settings a day's run was made with (D7).
     *
     * @param  array<string, mixed>  $values
     */
    public static function fromArray(array $values): self
    {
        $defaults = new self;

        return new self(
            dailyQuota: (int) ($values['daily_quota'] ?? $defaults->dailyQuota),
            lapsedDays: (int) ($values['lapsed_days'] ?? $defaults->lapsedDays),
            deliveredAfterDays: (int) ($values['delivered_after_days'] ?? $defaults->deliveredAfterDays),
            lapsedCooldownDays: (int) ($values['lapsed_cooldown_days'] ?? $defaults->lapsedCooldownDays),
            notInterestedCooldownDays: (int) ($values['not_interested_cooldown_days'] ?? $defaults->notInterestedCooldownDays),
            deliveredCooldownDays: (int) ($values['delivered_cooldown_days'] ?? $defaults->deliveredCooldownDays),
            noAnswerTries: (int) ($values['no_answer_tries'] ?? $defaults->noAnswerTries),
            ownerDays: (int) ($values['owner_days'] ?? $defaults->ownerDays),
            offDays: array_values(array_map('intval', (array) ($values['off_days'] ?? $defaults->offDays))),
            orderWindowDays: (int) ($values['order_window_days'] ?? $defaults->orderWindowDays),
        );
    }

    /**
     * @return array<string, int|list<int>>
     */
    public function toArray(): array
    {
        return [
            'daily_quota' => $this->dailyQuota,
            'lapsed_days' => $this->lapsedDays,
            'delivered_after_days' => $this->deliveredAfterDays,
            'lapsed_cooldown_days' => $this->lapsedCooldownDays,
            'not_interested_cooldown_days' => $this->notInterestedCooldownDays,
            'delivered_cooldown_days' => $this->deliveredCooldownDays,
            'no_answer_tries' => $this->noAnswerTries,
            'owner_days' => $this->ownerDays,
            'off_days' => $this->offDays,
            'order_window_days' => $this->orderWindowDays,
        ];
    }
}
