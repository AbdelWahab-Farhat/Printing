<?php

declare(strict_types=1);

namespace App\Domain\Followup\Actions;

use App\Domain\Customer\Models\Customer;
use App\Domain\Followup\Enums\FollowupCancelReason;
use App\Domain\Followup\Enums\FollowupStatus;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Identity\Models\User;
use Illuminate\Support\Facades\DB;

/**
 * «لا يرغب بالتواصل» on or off (D5).
 *
 * On: stamped with who and when, and every open task of the customer closes — a callback too.
 * Off: the customer is back in the pool from the next morning; the cool-down still runs from
 * their last attempt. Orders and their messages are untouched either way.
 */
final class SetMarketingOptOut
{
    public function __invoke(Customer $customer, bool $optOut, ?User $actor): Customer
    {
        return DB::transaction(function () use ($customer, $optOut, $actor): Customer {
            if ($optOut === $customer->hasOptedOutOfMarketing()) {
                return $customer;
            }

            $customer->forceFill([
                'marketing_opt_out_at' => $optOut ? now() : null,
                'marketing_opt_out_by' => $optOut ? $actor?->id : null,
            ])->save();

            if ($optOut) {
                CustomerFollowup::query()->open()
                    ->where('customer_id', $customer->id)
                    ->update([
                        'status' => FollowupStatus::Cancelled->value,
                        'cancel_reason' => FollowupCancelReason::OptedOut->value,
                        'closed_at' => now(),
                        'closed_by' => $actor?->id,
                        'updated_at' => now(),
                    ]);
            }

            return $customer;
        });
    }
}
