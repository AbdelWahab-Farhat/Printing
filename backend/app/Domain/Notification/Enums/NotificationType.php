<?php

declare(strict_types=1);

namespace App\Domain\Notification\Enums;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Notification\Contracts\NotificationDefinition;
use App\Domain\Notification\Definitions\CustomerChoseDeposit;
use App\Domain\Notification\Definitions\CustomerWroteToSupport;
use App\Domain\Notification\Definitions\DesignTicketAssignedToYou;
use App\Domain\Notification\Definitions\DesignTicketCommentPosted;
use App\Domain\Notification\Definitions\DesignTicketReachedStatus;
use App\Domain\Notification\Definitions\EmployeeWalletMovedForYou;
use App\Domain\Notification\Definitions\InstantPriceWasUpdated;
use App\Domain\Notification\Definitions\InternalTicketAwaitsYourReply;
use App\Domain\Notification\Definitions\InternalTicketClosedAfterSilence;
use App\Domain\Notification\Definitions\InternalTicketMessagePosted;
use App\Domain\Notification\Definitions\InternalTicketOpenedForYou;
use App\Domain\Notification\Definitions\ManualAnnouncement;
use App\Domain\Notification\Definitions\NawrisGeographyNeedsReview;
use App\Domain\Notification\Definitions\OrderAwaitsReview;
use App\Domain\Notification\Definitions\OrderDesignFeeFilledFromPay;
use App\Domain\Notification\Definitions\OrderReachedShortage;
use App\Domain\Notification\Definitions\OrderReachedStatus;
use App\Domain\Notification\Definitions\OrderStatusWasUndone;
use App\Domain\Notification\Definitions\SalariesPostedSummary;
use App\Domain\Notification\Definitions\ShortageAssignedToYou;
use App\Domain\Notification\Definitions\WithdrawalApprovedForYou;
use App\Domain\Notification\Definitions\WithdrawalRejectedForYou;
use App\Domain\Notification\Definitions\WithdrawalRequestAwaitsYou;

/**
 * Every kind of notification the system can send — the catalogue.
 *
 * **Adding one is a case here plus a class in `Definitions/`, and nothing else.** No migration,
 * no endpoint, no client release: the app renders whatever `title`, `body`, `icon` and `route`
 * the server hands it, so a type shipped today appears in a build that was compiled last month.
 * That property is the whole design, and the moment something outside this context branches on
 * a `NotificationType` it is gone.
 *
 * The value is *published* — it is written to `notifications.type` and returned by the API — so
 * it is a stable dotted string that must not move when a class is renamed, exactly as
 * {@see AuditSubject} is for morphs.
 */
enum NotificationType: string
{
    /** An order could not be fulfilled from the shelf and is waiting on a person. */
    case OrderShortage = 'order.shortage';

    /**
     * An order reached a status the shop needs to know about — one type for every milestone.
     *
     * Not fifteen types, one per status: they share an audience, a route and a sentence, and the
     * status itself rides in the payload. See {@see OrderReachedStatus}.
     */
    case OrderStatusChanged = 'order.status';

    /**
     * «تراجع عن الحالة» took an order one step back — staff only, never the customer
     * (ORDER-STATUS-UNDO.md, decision ٤). Its own type rather than a scope of the one above: an
     * undo is not a status reached, and muting «جاهزة» must not hide that «جاهزة» was taken back.
     * See {@see OrderStatusWasUndone}.
     */
    case OrderStatusUndone = 'order.status_undone';

    /**
     * طلبيةٌ وصلت من تطبيق العميل، وتنتظر مَن يقبلها أو يرفضها.
     *
     * **ليس حالةً من حالات {@see OrderStatusChanged}**: الطلبيةُ تولد «بانتظار المراجعة» ولا تنتقل
     * إليها، والجمهورُ غير جمهوره — مَن يراجع (`orders.manage`) لا كلُّ مَن يقرأ. انظر
     * {@see OrderAwaitsReview}.
     */
    case OrderRequested = 'order.requested';

    /**
     * A shortage is now somebody's to chase.
     *
     * The one type whose audience is a single named person rather than everybody holding a
     * permission — see {@see ShortageAssignedToYou}.
     */
    /**
     * The customer chose the عربون of an order the shop accepted after review — at the office,
     * or paid from the wallet. {@see CustomerChoseDeposit}.
     */
    case OrderDepositChosen = 'order.deposit_chosen';

    case OrderDesignFeeFilled = 'order.design_fee_filled';

    case ShortageAssigned = 'shortage.assigned';

    /**
     * There is artwork to draw — addressed to one designer, or to all of them.
     *
     * The one type whose audience changes shape with its payload: a named designer, or everybody
     * who could take a pool ticket. See {@see DesignTicketAssignedToYou}.
     */
    case DesignTicketAssigned = 'design_ticket.assigned';

    /**
     * A design ticket moved and the other side has not heard.
     *
     * Not five types, one per move: they share an audience of one, a route and a sentence, and
     * the status itself rides in the payload — the same judgement {@see OrderReachedStatus}
     * makes for fifteen order statuses.
     */
    case DesignTicketStatus = 'design_ticket.status';

    /**
     * كُتب ردٌّ داخل تذكرة تصميم، والطرفُ الآخر لم يره.
     *
     * **النوعُ الوحيد الذي يُخاطِب شخصَين معاً** — طالبَ التذكرة والمصمّم — لا واحداً ولا صفةً
     * يحملها جمع. ومَن كتب يخرج من الاثنين، فيصل الردُّ إلى الطرف الآخر وحده؛ وتعليقُ ثالثٍ من
     * خارجهما — مديرٌ يقرأ التذاكر كلَّها — يصل إليهما معاً. انظر {@see DesignTicketCommentPosted}.
     */
    case DesignTicketComment = 'design_ticket.comment';

    /**
     * كتب عميلٌ إلى الدعم — تذكرةٌ جديدة، أو رسالةٌ في تذكرةٍ قائمة.
     *
     * **نوعٌ واحد للاثنين**: جمهورٌ واحد ووجهةٌ واحدة، والفرقُ جملةُ العنوان وحدها، وهي تُقرأ من
     * الحمولة. انظر {@see CustomerWroteToSupport}.
     */
    case SupportCustomerMessage = 'support.customer_message';

    /** زميلٌ فتح تذكرةً داخلية إليك — {@see InternalTicketOpenedForYou}. */
    case InternalTicketOpened = 'internal_ticket.opened';

    /**
     * رسالةٌ جديدة في تذكرةٍ داخلية، إلى الطرف الآخر وحده — {@see InternalTicketMessagePosted}.
     * تعديلُ الرسالة وسحبُها لا جرس عليهما، كبريمولا: بثٌّ حيٌّ فقط.
     */
    case InternalTicketMessage = 'internal_ticket.message';

    /**
     * تذكيرٌ كل ساعة لمن يُنتظر ردّه، حتى ٢٤ مرة — {@see InternalTicketAwaitsYourReply}.
     */
    case InternalTicketReminder = 'internal_ticket.reminder';

    /**
     * أُغلقت تذكرةٌ داخلية لأن أحداً من طرفيها لم يكتب ثلاثة أيام، إلى الطرفين معاً —
     * {@see InternalTicketClosedAfterSilence}.
     */
    case InternalTicketClosedForSilence = 'internal_ticket.closed_for_silence';

    /** تحرّكت محفظتك — لصاحبها وحده. انظر {@see EmployeeWalletMovedForYou}. */
    case EmployeeWalletMoved = 'employee_wallet.moved';

    /** The monthly run posted salaries — one summary. See {@see SalariesPostedSummary}. */
    case SalariesPosted = 'employee_wallet.salaries_posted';

    /** An employee asked for their money — for whoever decides. See {@see WithdrawalRequestAwaitsYou}. */
    case EmployeeWithdrawalRequested = 'employee_wallet.withdrawal_requested';

    /** And the answer, to the one who asked. See {@see WithdrawalApprovedForYou}. */
    case EmployeeWithdrawalApproved = 'employee_wallet.withdrawal_approved';
    case EmployeeWithdrawalRejected = 'employee_wallet.withdrawal_rejected';

    /**
     * What the counter sells at changed — to everybody who takes instant orders
     * (INSTANT-PRICES-HANDOVER.md §4.8). See {@see InstantPriceWasUpdated}.
     */
    case InstantPriceChanged = 'instant_sale.price_changed';

    /**
     * The Nawris sync applied changes or raised some for review — to whoever manages delivery
     * locations. See {@see NawrisGeographyNeedsReview}.
     */
    case NawrisGeographyChanged = 'carrier.geography_changed';

    /** Somebody wrote a message and sent it to staff. The only one a human composes. */
    case Announcement = 'announcement.manual';

    /**
     * The class that knows what this type is about, who hears it and how it reads.
     *
     * A `match` rather than a property on the case, because a definition is resolved from the
     * container — it may need a Service to build its payload — and an enum case cannot hold a
     * constructed object.
     *
     * @return class-string<NotificationDefinition>
     */
    public function definition(): string
    {
        return match ($this) {
            self::OrderShortage => OrderReachedShortage::class,
            self::OrderStatusChanged => OrderReachedStatus::class,
            self::OrderStatusUndone => OrderStatusWasUndone::class,
            self::OrderRequested => OrderAwaitsReview::class,
            self::OrderDepositChosen => CustomerChoseDeposit::class,
            self::OrderDesignFeeFilled => OrderDesignFeeFilledFromPay::class,
            self::ShortageAssigned => ShortageAssignedToYou::class,
            self::DesignTicketAssigned => DesignTicketAssignedToYou::class,
            self::DesignTicketStatus => DesignTicketReachedStatus::class,
            self::DesignTicketComment => DesignTicketCommentPosted::class,
            self::SupportCustomerMessage => CustomerWroteToSupport::class,
            self::InternalTicketOpened => InternalTicketOpenedForYou::class,
            self::InternalTicketMessage => InternalTicketMessagePosted::class,
            self::InternalTicketReminder => InternalTicketAwaitsYourReply::class,
            self::InternalTicketClosedForSilence => InternalTicketClosedAfterSilence::class,
            self::EmployeeWalletMoved => EmployeeWalletMovedForYou::class,
            self::SalariesPosted => SalariesPostedSummary::class,
            self::EmployeeWithdrawalRequested => WithdrawalRequestAwaitsYou::class,
            self::EmployeeWithdrawalApproved => WithdrawalApprovedForYou::class,
            self::EmployeeWithdrawalRejected => WithdrawalRejectedForYou::class,
            self::InstantPriceChanged => InstantPriceWasUpdated::class,
            self::NawrisGeographyChanged => NawrisGeographyNeedsReview::class,
            self::Announcement => ManualAnnouncement::class,
        };
    }

    /**
     * The icon key the app draws, from a small vocabulary it knows.
     *
     * **A key, never an icon name from any particular toolkit.** The app maps these to whatever
     * its platform draws and falls back to a plain bell on anything it does not recognise, which
     * is what lets a new type ship without the app knowing it exists.
     */
    public function icon(): string
    {
        return match ($this) {
            self::OrderShortage => 'warning',
            self::OrderStatusChanged => 'order',
            self::OrderStatusUndone => 'warning',
            // المفتاحُ نفسه: طلبيةٌ هي الخبر، والتطبيقُ يعرف رسمها منذ أول نسخة.
            self::OrderRequested => 'order',
            self::OrderDepositChosen => 'order',
            self::OrderDesignFeeFilled => 'order',
            // Not 'warning': a shortage landing in somebody's queue is work arriving, not an
            // alarm — and the app falls back to a plain bell on a key it does not know, so a
            // build compiled last month degrades gracefully rather than drawing the wrong thing.
            self::ShortageAssigned => 'task',
            // Work arriving, like a shortage landing in somebody's queue — not an alarm. And the
            // app falls back to a plain bell on a key it does not know, so a build compiled last
            // month degrades gracefully rather than drawing the wrong thing.
            self::DesignTicketAssigned => 'task',
            self::DesignTicketStatus => 'design',
            // مفتاحٌ جديد على الخادم، وجرسٌ عاديٌّ في نسخةٍ قديمة من التطبيق حتى تُحدَّث — وهو
            // بالضبط ما يجعل نوعاً يُشحن اليوم يظهر في بناءٍ جُمّع الشهر الماضي.
            self::DesignTicketComment => 'comment',
            // مفتاحٌ يعرفه التطبيقُ أصلاً — فقاعةُ كلام — فيظهر النوعُ الجديد في نسخةٍ جُمّعت
            // قبله بلا تعديل.
            self::SupportCustomerMessage => 'comment',
            // مفاتيحُ يعرفها التطبيق أصلاً: التذكرةُ الجديدة عملٌ وصل، والرسالةُ والتذكيرُ كلام.
            self::InternalTicketOpened => 'task',
            self::InternalTicketMessage => 'comment',
            self::InternalTicketReminder => 'comment',
            self::InternalTicketClosedForSilence => 'task',
            // مفتاحٌ جديد، وجرسٌ عاديٌّ في نسخةٍ لا تعرفه — القاعدة التي فوق.
            self::EmployeeWalletMoved => 'wallet',
            self::SalariesPosted => 'wallet',
            self::EmployeeWithdrawalRequested => 'wallet',
            self::EmployeeWithdrawalApproved => 'wallet',
            self::EmployeeWithdrawalRejected => 'wallet',
            self::InstantPriceChanged => 'announcement',
            self::NawrisGeographyChanged => 'warning',
            self::Announcement => 'announcement',
        };
    }

    /**
     * What this kind of notification is called, for a screen that groups or filters them.
     */
    public function label(): string
    {
        return match ($this) {
            self::OrderShortage => 'نواقص طلبية',
            self::OrderStatusChanged => 'حالة طلبية',
            self::OrderStatusUndone => 'تراجع عن حالة طلبية',
            self::OrderRequested => 'طلبية من التطبيق',
            self::OrderDepositChosen => 'عربون اختاره العميل',
            self::OrderDesignFeeFilled => 'أجرة تصميم تلقائية',
            self::ShortageAssigned => 'نقص مُسنَد',
            self::DesignTicketAssigned => 'طلب تصميم',
            self::DesignTicketStatus => 'حالة طلب تصميم',
            self::DesignTicketComment => 'تعليق على طلب تصميم',
            self::SupportCustomerMessage => 'رسالة دعم من عميل',
            self::InternalTicketOpened => 'تذكرة داخلية جديدة',
            self::InternalTicketMessage => 'رسالة في تذكرة داخلية',
            self::InternalTicketReminder => 'تذكير بتذكرة داخلية',
            self::InternalTicketClosedForSilence => 'تذكرة داخلية أُغلقت لعدم الرد',
            self::EmployeeWalletMoved => 'حركة على محفظتك',
            self::SalariesPosted => 'رواتب الشهر',
            self::EmployeeWithdrawalRequested => 'طلبات سحب الموظفين',
            self::EmployeeWithdrawalApproved => 'صُرف طلب سحبك',
            self::EmployeeWithdrawalRejected => 'لم يُقبل طلب سحبك',
            self::InstantPriceChanged => 'تحديث سعر البيع الفوري',
            self::NawrisGeographyChanged => 'تحديث مناطق نورس',
            self::Announcement => 'إشعار عام',
        };
    }

    /**
     * @return array<int, string>
     */
    public static function values(): array
    {
        return array_map(fn (self $type) => $type->value, self::cases());
    }
}
