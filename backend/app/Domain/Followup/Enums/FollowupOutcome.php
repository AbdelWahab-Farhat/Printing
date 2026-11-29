<?php

declare(strict_types=1);

namespace App\Domain\Followup\Enums;

/**
 * What came of one contact attempt — the seven answers the request lists, in its order.
 */
enum FollowupOutcome: string
{
    case NoAnswer = 'no_answer';
    case Interested = 'interested';
    case FollowUpLater = 'follow_up_later';
    case OrderCreated = 'order_created';
    case Complaint = 'complaint';
    case NotInterested = 'not_interested';
    case DoNotContact = 'do_not_contact';

    public function label(): string
    {
        return match ($this) {
            self::NoAnswer => 'لم يرد',
            self::Interested => 'مهتم',
            self::FollowUpLater => 'متابعة لاحقاً',
            self::OrderCreated => 'تم إنشاء طلب',
            self::Complaint => 'لديه شكوى',
            self::NotInterested => 'غير مهتم',
            self::DoNotContact => 'لا يرغب بالتواصل',
        };
    }

    /** «متابعة لاحقاً» means nothing without the day. */
    public function requiresCallback(): bool
    {
        return $this === self::FollowUpLater;
    }

    /**
     * Whether a next contact date may be set with this answer.
     *
     * Not on «لم يرد» (the task comes back tomorrow by itself, D8), and never against the
     * customer's word: «غير مهتم» and «لا يرغب بالتواصل».
     */
    public function allowsCallback(): bool
    {
        return ! in_array($this, [self::NoAnswer, self::NotInterested, self::DoNotContact], true);
    }

    /**
     * Whether somebody actually spoke to the customer. «لم يرد» is an attempt, not a contact —
     * it does not count as a contact on the board or for an order's credit (D12).
     */
    public function isContact(): bool
    {
        return $this !== self::NoAnswer;
    }
}
