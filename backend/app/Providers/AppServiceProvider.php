<?php

namespace App\Providers;

use App\Application\Realtime\Listeners\BroadcastDesignConversationChange;
use App\Application\Realtime\Listeners\BroadcastInternalTicketChange;
use App\Application\Realtime\Listeners\BroadcastPrintScheduleChange;
use App\Application\Realtime\Listeners\BroadcastScheduledOrderChange;
use App\Application\Realtime\Listeners\BroadcastTicketChange;
use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Carrier\Actions\BuildNawrisPayload;
use App\Domain\Carrier\Actions\ResolveNawrisDestination;
use App\Domain\Carrier\Events\NawrisGeographyChanged;
use App\Domain\Carrier\Support\NawrisClient;
use App\Domain\Catalog\Events\CatalogueChanged;
use App\Domain\Customer\Queries\CustomerOrderActivity;
use App\Domain\Delivery\DeliveryService;
use App\Domain\DesignTicket\Events\DesignConversationChanged;
use App\Domain\DesignTicket\Events\DesignTicketAssigned;
use App\Domain\DesignTicket\Events\DesignTicketProgressed;
use App\Domain\EmployeeWallet\Events\EmployeeWalletMoved;
use App\Domain\EmployeeWallet\Events\SalariesPosted;
use App\Domain\EmployeeWallet\Events\WithdrawalDecided;
use App\Domain\EmployeeWallet\Events\WithdrawalRequested;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\InternalTicket\Events\InternalTicketChanged;
use App\Domain\InternalTicket\Events\InternalTicketClosedForSilence;
use App\Domain\InternalTicket\Events\InternalTicketReplyOverdue;
use App\Domain\Inventory\Events\StockCreditedBack;
use App\Domain\Investor\Listeners\PostCompensationCoverWhenDeliveryMoves;
use App\Domain\Investor\Listeners\PostEarningsWhenOrderIsFinalised;
use App\Domain\Investor\Listeners\PostFundProceedsWhenPaymentsMove;
use App\Domain\Investor\Listeners\PostPurchasesWhenStockLeaves;
use App\Domain\Investor\Listeners\PostPurchaseWhenScrapIsDrawn;
use App\Domain\Investor\Listeners\PostPurchaseWhenStockIsRedrawn;
use App\Domain\Investor\Listeners\ReleaseProfitWhenBothGatesOpen;
use App\Domain\Investor\Listeners\ReturnExpenseChargesWhenStockComesBack;
use App\Domain\Investor\Listeners\ReversePurchaseWhenScrapIsReversed;
use App\Domain\Investor\Listeners\UnwindEarningsWhenDeliveryIsUndone;
use App\Domain\Investor\Listeners\UnwindEarningsWhenOrderIsDeleted;
use App\Domain\Notification\Channels\CustomerPushChannel;
use App\Domain\Notification\Channels\PushChannel;
use App\Domain\Notification\Listeners\NotifyCustomerWhenOrderStageChanges;
use App\Domain\Notification\Listeners\NotifyCustomerWhenSupportReplies;
use App\Domain\Notification\Listeners\NotifyCustomerWhenWalletToppedUp;
use App\Domain\Notification\Listeners\NotifyEmployeeWhenWalletMoves;
use App\Domain\Notification\Listeners\NotifyEmployeeWhenWithdrawalDecided;
use App\Domain\Notification\Listeners\NotifyOnInternalTicketActivity;
use App\Domain\Notification\Listeners\NotifyWhenCustomerWritesToSupport;
use App\Domain\Notification\Listeners\NotifyWhenDesignTicketIsAssigned;
use App\Domain\Notification\Listeners\NotifyWhenDesignTicketMessageIsPosted;
use App\Domain\Notification\Listeners\NotifyWhenDesignTicketProgresses;
use App\Domain\Notification\Listeners\NotifyWhenInstantPricesChange;
use App\Domain\Notification\Listeners\NotifyWhenInternalTicketClosesForSilence;
use App\Domain\Notification\Listeners\NotifyWhenInternalTicketReplyIsOverdue;
use App\Domain\Notification\Listeners\NotifyWhenNawrisGeographyChanges;
use App\Domain\Notification\Listeners\NotifyWhenOrderDepositIsChosen;
use App\Domain\Notification\Listeners\NotifyWhenOrderEntersShortage;
use App\Domain\Notification\Listeners\NotifyWhenOrderIsRequested;
use App\Domain\Notification\Listeners\NotifyWhenOrderStatusChanges;
use App\Domain\Notification\Listeners\NotifyWhenOrderStatusIsUndone;
use App\Domain\Notification\Listeners\NotifyWhenSalariesPosted;
use App\Domain\Notification\Listeners\NotifyWhenShortageIsAssigned;
use App\Domain\Notification\Listeners\NotifyWhenWithdrawalRequested;
use App\Domain\Notification\Support\FcmClient;
use App\Domain\Notification\Support\GoogleServiceAccountToken;
use App\Domain\OnlinePayment\Events\WalletToppedUpOnline;
use App\Domain\OnlinePayment\Gateway\EzonePay\EzonePayClient;
use App\Domain\OnlinePayment\Gateway\EzonePay\EzonePayGateway;
use App\Domain\OnlinePayment\Gateway\Fake\FakeEzonePayGateway;
use App\Domain\OnlinePayment\Gateway\OnlinePaymentGateway;
use App\Domain\Order\Events\InstantPricesChanged;
use App\Domain\Order\Events\OrderDeliveryUndone;
use App\Domain\Order\Events\OrderDepositChosen;
use App\Domain\Order\Events\OrderEnteredShortage;
use App\Domain\Order\Events\OrderPaymentsRecalculated;
use App\Domain\Order\Events\OrderProfitFinalised;
use App\Domain\Order\Events\OrderProfitUnwound;
use App\Domain\Order\Events\OrderRequested;
use App\Domain\Order\Events\OrderScrapDrawn;
use App\Domain\Order\Events\OrderScrapReversed;
use App\Domain\Order\Events\OrderShortagesRecorded;
use App\Domain\Order\Events\OrderStatusChanged;
use App\Domain\Order\Events\OrderStatusUndone;
use App\Domain\Order\Events\OrderStockDrawn;
use App\Domain\Order\Events\OrderStockRedrawn;
use App\Domain\Order\Listeners\RecordInstantPricesWhenCatalogueChanges;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Queries\OrderCustomerActivity;
use App\Domain\Order\Support\CustomerMessageTexts;
use App\Domain\PrintSchedule\Events\PrintScheduleChanged;
use App\Domain\Shortage\Events\ShortageAssigned;
use App\Domain\Shortage\Listeners\CloseShortagesWhenOrderEnds;
use App\Domain\Shortage\Listeners\ReopenShortagesWhenOrderIsRestored;
use App\Domain\Shortage\Listeners\SyncWhenOrderShortagesChange;
use App\Domain\Support\Events\TicketChanged;
use App\Support\Exceptions\FailureScope;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        // **باب كل سياق نسخةٌ واحدة في الطلب أو المهمّة.** بدون هذا كان كل مستمع لحدث يبني شجرة
        // الخدمات كلها من جديد: ١٣٧ ألف كائن لتسوية طلبية واحدة، و٠٫٦ ثانية لا استعلام فيها — فدفعة
        // من خمسمئة طلبية كانت خمس دقائق وحساب النورس مقفول. الأبواب والأفعال بلا حالة، و`scoped`
        // لا `singleton` كي لا تعيش نسخة عبر مهام عامل الطابور.
        foreach (glob(app_path('Domain/*/*Service.php')) ?: [] as $path) {
            $this->app->scoped('App\\Domain\\'.basename(dirname($path)).'\\'.basename($path, '.php'));
        }

        // The customer list asks about orders — who has never placed one, who has not placed one
        // for longest — through a port it declares itself, so the Customer module can be sorted
        // by the orders without depending on them. `Order` already points at `Customer`; the two
        // pointing at each other would be a cycle. This line is the only place the two meet.
        $this->app->bind(CustomerOrderActivity::class, OrderCustomerActivity::class);

        // Holds the admin's customer-message wording for one request, so a page of orders reads
        // the settings row once rather than once per row. Scoped, so a queue worker never
        // carries yesterday's wording into the next job.
        $this->app->scoped(CustomerMessageTexts::class);

        // The prefix a nested record announces so a 422 names its field as `orders.2.vendor_id`.
        // Scoped, so a queue worker never carries one job's prefix into the next.
        $this->app->scoped(FailureScope::class);

        // The carrier client takes its whole configuration as one array, so nothing inside it
        // reaches for `config()` — which is what lets a test hand it a different base URL or a
        // dry-run flag without touching global state.
        // The three carrier classes that need configuration take it as one array, so nothing
        // inside them reaches for `config()` — which is what lets a test hand them a different
        // base URL, a different fallback phone or a dry-run flag without touching global state.
        // EzonePay, behind the gateway interface — CUSTOMER-WALLET §٥. Read from config on each
        // resolve, so a test that flips `ezone_pay.enabled` is seen.
        $this->app->bind(
            EzonePayClient::class,
            fn ($app) => new EzonePayClient((array) $app['config']->get('ezone_pay', [])),
        );
        // `EZONE_PAY_DRIVER=fake` pretends to be EzonePay for an emulator — **never in production**,
        // whatever `.env` says: there a forgotten setting must not fake real money.
        // The real one by its own name as well: the `ezone:*` commands talk to EzonePay itself —
        // the smoke test, the webhook subscription — whatever the driver says.
        $this->app->bind(
            EzonePayGateway::class,
            fn ($app) => new EzonePayGateway($app->make(EzonePayClient::class), (array) $app['config']->get('ezone_pay', [])),
        );
        $this->app->bind(
            OnlinePaymentGateway::class,
            fn ($app) => $app['config']->get('ezone_pay.driver') === 'fake' && ! $app->isProduction()
                ? new FakeEzonePayGateway((array) $app['config']->get('ezone_pay', []))
                : $app->make(EzonePayGateway::class),
        );

        $this->app->singleton(
            NawrisClient::class,
            fn ($app) => new NawrisClient((array) $app['config']->get('services.nawris', [])),
        );

        $this->app->bind(
            BuildNawrisPayload::class,
            fn ($app) => new BuildNawrisPayload((array) $app['config']->get('services.nawris', [])),
        );

        // The delivery module beside the configuration, because "which of our carriers is this
        // parcel filed under" is a question the setting answers first and the business's own
        // default answers when it is blank — see the action.
        $this->app->bind(
            ResolveNawrisDestination::class,
            fn ($app) => new ResolveNawrisDestination(
                (array) $app['config']->get('services.nawris', []),
                $app->make(DeliveryService::class),
            ),
        );

        // The push side takes its configuration the same way and for the same reason: nothing
        // inside reaches for `config()`, so a test can hand it a dry-run flag or an empty
        // project without touching global state.
        //
        // The token is a singleton because it caches Google's access token — one exchange per
        // process rather than one per device on an announcement going to thirty phones.
        $this->app->singleton(
            GoogleServiceAccountToken::class,
            fn ($app) => new GoogleServiceAccountToken((array) $app['config']->get('services.fcm', [])),
        );

        $this->app->bind(
            FcmClient::class,
            fn ($app) => new FcmClient(
                (array) $app['config']->get('services.fcm', []),
                $app->make(GoogleServiceAccountToken::class),
            ),
        );

        $this->app->bind(
            PushChannel::class,
            fn ($app) => new PushChannel((array) $app['config']->get('services.fcm', [])),
        );

        // ونظيرُه لهواتف العملاء، بالإعدادات نفسها: مشروعُ Firebase واحدٌ للتطبيقين.
        $this->app->bind(
            CustomerPushChannel::class,
            fn ($app) => new CustomerPushChannel((array) $app['config']->get('services.fcm', [])),
        );
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // Polymorphic columns store a short alias — 'product' — instead of a PHP class name.
        // Registered before anything else because it changes how Eloquent both writes *and*
        // matches every morph column in the schema: the audit trail's subject and causer,
        // Sanctum's tokenable, and Spatie's model_has_roles. See AuditSubject for why, and the
        // migration that rewrote the rows written before it.
        AuditSubject::register();

        // **Orders announces, Investment listens.** The dependency runs one way — Investment
        // reads Orders through its Service and Orders knows nothing about investors — so the
        // moment a sale's profit becomes final is an event rather than a call. A direct call
        // would be a loop the container cannot build: ChangeOrderStatus → InvestorService →
        // OrderService → ChangeOrderStatus. Synchronous on purpose: it runs inside the
        // transaction that moved the status, so the money and the status land together or not
        // at all.
        Event::listen(OrderProfitFinalised::class, PostEarningsWhenOrderIsFinalised::class);
        // A compensation order collects nothing, so its fund cash — the goods back at cost,
        // paid by the company — follows delivery rather than payments. Before the release below,
        // for the reason the payments listener is. ORDER-COMPENSATION.md §5.
        Event::listen(OrderProfitFinalised::class, PostCompensationCoverWhenDeliveryMoves::class);
        Event::listen(OrderDeliveryUndone::class, PostCompensationCoverWhenDeliveryMoves::class);
        Event::listen(OrderProfitUnwound::class, PostCompensationCoverWhenDeliveryMoves::class);
        Event::listen(OrderStockRedrawn::class, PostCompensationCoverWhenDeliveryMoves::class);
        // **والبابُ نفسُه على هذا الحدث كذلك.** طلبيةٌ دُفعت سلفاً يكتمل شرطاها لحظةَ التسليم،
        // فلا حدثَ تحصيلٍ يأتي بعدها — ولولا هذا السطر لانتظر مالُ صاحبها كنسةَ الكرون.
        Event::listen(OrderProfitFinalised::class, ReleaseProfitWhenBothGatesOpen::class);
        Event::listen(OrderPaymentsRecalculated::class, PostFundProceedsWhenPaymentsMove::class);
        // **بعده لا قبله.** ذاك يُدخل النقدَ إلى الخزينة، وهذا يُخرج الربحَ منها — فالترتيبُ
        // يجعل المالَ موجوداً لحظةَ الإفراج عنه لا بعدها بسطر.
        Event::listen(OrderPaymentsRecalculated::class, ReleaseProfitWhenBothGatesOpen::class);

        // **And its counterpart, for an order that leaves the books altogether.** A delete
        // archives the row, so `ProfitAndLossSummaryQuery` stops counting the sale — while the
        // `profit` rows it posted at «تم الاستلام» would go on standing in three wallets.
        // Re-dispatching the event above cannot serve: `PostDealEarningsForOrder` reads the order
        // through a soft-delete-scoped query and returns early on an archived one, having
        // reversed nothing. See §٢٫١ of Docs/orders/ORDER-DELETE-AND-ARCHIVE.md.
        Event::listen(OrderProfitUnwound::class, UnwindEarningsWhenOrderIsDeleted::class);

        // **And for a delivery taken back.** The order is alive and will be delivered again, when
        // the event above posts its profit afresh; until then, what the mistaken delivery credited
        // comes back off. Not `OrderProfitUnwound`: that one also closes the order's shortages.
        Event::listen(OrderDeliveryUndone::class, UnwindEarningsWhenDeliveryIsUndone::class);
        Event::listen(OrderStockDrawn::class, PostPurchasesWhenStockLeaves::class);
        Event::listen(OrderScrapDrawn::class, PostPurchaseWhenScrapIsDrawn::class);
        // And its mirror: a scrap entered by mistake and taken back (ORDER-STATUS-UNDO.md ١٤).
        Event::listen(OrderScrapReversed::class, ReversePurchaseWhenScrapIsReversed::class);

        // **A draw beside a settled one, not a correction of it** — which is why a restore has
        // an event of its own rather than a second dispatch of `OrderStockDrawn`: its fresh draw
        // is paid against the movement, so the payment the *first* draw earned is left standing.
        // That first sale really completed: the delete handed its priced layers to the company
        // at what it paid, not back to the deal. See {@see OrderStockRedrawn}. Synchronous like
        // the ones above, and for the same reason.
        Event::listen(OrderStockRedrawn::class, PostPurchaseWhenStockIsRedrawn::class);
        // وحداتٌ رجعت إلى طبقاتٍ رفع مصروفٌ على البضاعة تكلفتَها — حصتُها على الطلبية تُردّ
        // (Docs/investor-deals/FUND-EXPENSE-ON-GOODS.md §٤.٥). متزامنٌ داخل معاملة الحركة.
        Event::listen(StockCreditedBack::class, ReturnExpenseChargesWhenStockComesBack::class);

        // **Orders announces, the notification centre listens** — the same one-way dependency,
        // for a different reason: Notification reads Orders to build its sentence, and Orders
        // must never learn that notifications exist.
        //
        // **But this listener is queued and deferred to after commit, unlike the three above.**
        // Those are synchronous inside the transaction on purpose, because they move money and
        // must land with the status or not at all. Telling people is the opposite bargain: a
        // failed push must not roll back an order, and an announcement about a transaction that
        // then rolled back cannot be un-sent. See NotifyWhenOrderEntersShortage.
        Event::listen(OrderEnteredShortage::class, NotifyWhenOrderEntersShortage::class);

        // **Catalog announces, Order listens** — the same one-way rule as above. A saved price
        // reaches the instant sale's history at once, in its author's name; then the counter is
        // told, queued after commit like every bell (INSTANT-PRICES-HANDOVER.md §4.3, §4.8).
        Event::listen(CatalogueChanged::class, RecordInstantPricesWhenCatalogueChanges::class);
        Event::listen(InstantPricesChanged::class, NotifyWhenInstantPricesChange::class);
        Event::listen(NawrisGeographyChanged::class, NotifyWhenNawrisGeographyChanges::class);

        // Fired by every transition, not only the interesting ones — the listener holds the list
        // of what is worth a bell, so a second listener can want a different subset without
        // touching Orders. Same queued, after-commit bargain as the line above.
        Event::listen(OrderStatusChanged::class, NotifyWhenOrderStatusChanges::class);
        // «تراجع عن الحالة» — staff only, the same queued, after-commit bargain.
        Event::listen(OrderStatusUndone::class, NotifyWhenOrderStatusIsUndone::class);

        // وولادةُ الطلبية من التطبيق ليست انتقالاً يسمعه السطرُ أعلاه — تولد «بانتظار المراجعة»
        // ولا تنتقل إليها — فلها حدثُها. البرنامجُ نفسه: مُدرَجٌ وبعد الإيداع.
        Event::listen(OrderRequested::class, NotifyWhenOrderIsRequested::class);

        // واختيارُ العميل عربونَ طلبيةٍ قُبلت بعد المراجعة — حركتُه هو، والانتقالان صامتان أعلاه.
        Event::listen(OrderDepositChosen::class, NotifyWhenOrderDepositIsChosen::class);

        // **والحدثُ نفسه يسمعه العميلُ أيضاً**، بمستمِعٍ ثانٍ لا بتعديلٍ في الطلبيات — وهذا ما
        // يعنيه «المستمِعُ صاحبُ الرأي»: يريد مجموعةً أخرى من الانتقالات، بلغة المراحل لا الحالات.
        // دفعٌ فقط، بلا جرس. مُدرَجٌ وبعد الإيداع كجيرانه. انظر NotifyCustomerWhenOrderStageChanges.
        Event::listen(OrderStatusChanged::class, NotifyCustomerWhenOrderStageChanges::class);

        /*
         * **Orders announces, the shortages section mirrors** — the same one-way dependency once
         * more, and the reason `Domain/Order` gained exactly one line for this whole feature:
         * `SetOrderShortages` is the only writer of `shortage_quantity`, so its single event
         * covers declaring a shortage, receiving against it, and correcting it from the order
         * screen alike.
         *
         * Queued and after commit, the bargain the two lines above make rather than the one the
         * money listeners make. A mirror of a transaction that then rolled back would put a
         * shortage on the board that nobody is short of — and because the reconciliation is
         * declarative, running it a moment late costs nothing and running it twice changes
         * nothing. See Docs/shortages/SHORTAGES-DESIGN.md §٣.
         */
        Event::listen(OrderShortagesRecorded::class, SyncWhenOrderShortagesChange::class);

        /*
         * **An order that ends stops being chased**, whether it ended by cancellation or by
         * delete — a distinction that matters a great deal to the order and not at all to a sack
         * nobody is going to buy now. Two events into one listener, because the reaction is one
         * reaction.
         *
         * Neither reverses a purchase already made against a shortage: the cash left the till and
         * the goods exist. §٧٫٣ of the design document, and `CloseShortagesForOrder`.
         */
        Event::listen(OrderStatusChanged::class, [CloseShortagesWhenOrderEnds::class, 'handleCancellation']);
        Event::listen(OrderProfitUnwound::class, [CloseShortagesWhenOrderEnds::class, 'handleDeletion']);

        // And the restore puts them back, by re-running the same reconciliation over lines that
        // still carry the quantities they were archived with.
        Event::listen(OrderStockRedrawn::class, ReopenShortagesWhenOrderIsRestored::class);

        // An audience of one, unlike every other notification here — the work now belongs to a
        // named person. See ShortageAssignedToYou.
        Event::listen(ShortageAssigned::class, NotifyWhenShortageIsAssigned::class);

        // Design tickets, and both of theirs. The first is work arriving — addressed to one
        // designer, or to every holder of `design_tickets.accept` when it is left in the shared
        // pool. The second tells whichever side of the conversation is now being waited on, and
        // which side that is depends on the status; see DesignTicketReachedStatus.
        Event::listen(DesignTicketAssigned::class, NotifyWhenDesignTicketIsAssigned::class);
        Event::listen(DesignTicketProgressed::class, NotifyWhenDesignTicketProgresses::class);

        // **ومحادثةُ التذكرة بترتيب التذاكر الداخلية** (DESIGN-TICKET-CHAT §٥): السياقُ يُعلن،
        // والبثُّ ينقل إلى المحادثة، والجرسُ يصغي للرسالة الجديدة وحدها. كانت ملاحظاتٍ تُعلن
        // `CommentPosted`؛ والملاحظاتُ اليوم لا يُعلن عنها شيء. مُدرَجٌ وبعد الإيداع كجيرانه.
        Event::listen(DesignConversationChanged::class, BroadcastDesignConversationChange::class);
        Event::listen(DesignConversationChanged::class, NotifyWhenDesignTicketMessageIsPosted::class);

        /*
         * **الدعمُ يُعلن، والبثُّ الحيّ ينقل** — الاتجاه نفسه مرةً أخرى: سياقُ Support لا يعرف أن
         * هناك مقابس، وطبقةُ النقل تقرأ التذكرة بعد التغيير وتُشكّلها لكل جمهورٍ بموارده.
         *
         * **متزامنٌ لكنه لا يُبطئ أحداً ولا يُسقطه.** يُؤجَّل البثُّ إلى ما بعد إرسال الرد
         * (`defer`)، ولا ينتظر عاملَ طوابير — فعاملُ الطوابير نفسُه لم يُتحقَّق منه على أي خادم
         * بعد (NOTIFICATIONS-BACKEND-CHANGES §١٠٫١)، وردٌّ حيٌّ يصل بعد دقيقة ليس حيّاً. وإن كان
         * Reverb نائماً سُجّل الخطأ ومضى الردُّ سليماً. انظر BroadcastTicketChange.
         */
        Event::listen(TicketChanged::class, BroadcastTicketChange::class);

        // **والحدثُ نفسه يُصغي إليه الجرسُ أيضاً** (2026-09-25): رسالةُ العميل تصل إلى مَن على
        // المكتب، أو إلى كلّ مَن يستطيع الردّ. مستمِعٌ ثانٍ لا حدثٌ ثانٍ، مُدرَجٌ وبعد الإيداع
        // كجيرانه في الإشعارات. انظر NotifyWhenCustomerWritesToSupport.
        Event::listen(TicketChanged::class, NotifyWhenCustomerWritesToSupport::class);

        // وردُّ المحل يصل إلى هاتف العميل — المستمِعُ الثالث على الحدث نفسه، وهو الذي كان جرسُ
        // الموظفين يتركه له («ردُّ المحل خبرٌ للعميل»). انظر NotifyCustomerWhenSupportReplies.
        Event::listen(TicketChanged::class, NotifyCustomerWhenSupportReplies::class);

        // **والتذاكرُ الداخلية بالترتيب نفسه** (INTERNAL-TICKETS-DESIGN §٥): السياقُ يُعلن، والبثُّ
        // ينقل إلى المحادثة وقناةِ كل طرف، والجرسُ يصغي — تذكرةٌ جديدة لمن وُجّهت إليه، ورسالةٌ
        // للطرف الآخر، والتذكيرُ كل ساعة لمن تأخّر ردّه.
        Event::listen(InternalTicketChanged::class, BroadcastInternalTicketChange::class);
        Event::listen(InternalTicketChanged::class, NotifyOnInternalTicketActivity::class);
        Event::listen(InternalTicketReplyOverdue::class, NotifyWhenInternalTicketReplyIsOverdue::class);
        Event::listen(InternalTicketClosedForSilence::class, NotifyWhenInternalTicketClosesForSilence::class);

        // Print schedule screens: a schedule write, and any change to an order inside the active
        // schedule, become one signal on `print-schedule`. The order side is wired here by event
        // name so the Order domain never learns about PrintSchedule.
        $this->app->scoped(BroadcastScheduledOrderChange::class);
        Event::listen(PrintScheduleChanged::class, BroadcastPrintScheduleChange::class);
        Event::listen(OrderStatusChanged::class, [BroadcastScheduledOrderChange::class, 'handleStatusChanged']);
        Event::listen(OrderStatusUndone::class, [BroadcastScheduledOrderChange::class, 'handleStatusChanged']);
        Event::listen('eloquent.deleted: '.Order::class, [BroadcastScheduledOrderChange::class, 'handleOrder']);
        Event::listen('eloquent.restored: '.Order::class, [BroadcastScheduledOrderChange::class, 'handleOrder']);
        Event::listen('eloquent.saved: '.OrderItem::class, [BroadcastScheduledOrderChange::class, 'handleLine']);
        Event::listen('eloquent.deleted: '.OrderItem::class, [BroadcastScheduledOrderChange::class, 'handleLine']);

        // «تم شحن محفظتك» — CUSTOMER-WALLET §٥.
        Event::listen(WalletToppedUpOnline::class, NotifyCustomerWhenWalletToppedUp::class);

        // تحرّكت محفظة موظف، فيعرف صاحبها — EMPLOYEE-WALLET-DESIGN §١٠.
        Event::listen(EmployeeWalletMoved::class, NotifyEmployeeWhenWalletMoves::class);

        // The monthly salary run posted salaries — EMPLOYEE-WALLET-DESIGN §١٤.
        Event::listen(SalariesPosted::class, NotifyWhenSalariesPosted::class);

        // An employee asked for money from their wallet, and the answer — EMPLOYEE-WALLET-DESIGN §١٦.
        Event::listen(WithdrawalRequested::class, NotifyWhenWithdrawalRequested::class);
        Event::listen(WithdrawalDecided::class, NotifyEmployeeWhenWithdrawalDecided::class);

        // قنواتُ البثّ الحيّ ومن يدخلها. من هنا لا من `withRouting` — routes/channels.php يقول لماذا.
        require base_path('routes/channels.php');

        // Turns three silent classes of bug into loud exceptions everywhere except
        // production: lazy-loaded relations (N+1), reading an attribute that was never
        // selected, and assigning an attribute the model does not have. Off in production so
        // a newly-introduced N+1 degrades performance rather than returning a 500.
        Model::shouldBeStrict(! $this->app->isProduction());

        // An administrator passes every authorization check, always — no permission has to be
        // granted to them and none can be forgotten.
        //
        // `null` rather than `false` for everyone else: returning false here would be a final
        // verdict that short-circuits the real policies and permission checks. Returning null
        // means "no opinion", letting the normal rules decide.
        Gate::before(fn (User $user) => $user->isAdmin() ? true : null);

        // Creating a staff account is the administrator's alone — **for now**.
        //
        // A Gate ability rather than a {@see PermissionName} case, and that is the entire point:
        // a permission is a tick box on the roles screen, so "administrators only" would last
        // exactly until somebody ticked it onto «محاسب». Nothing can grant this one. It is not
        // in the catalogue, so it never appears on that screen, and the rule is here in the one
        // file that already says what an administrator is.
        //
        // Delegating it later is one deliberate edit: delete this line and add a case to
        // PermissionName. The route does not change — it already reads `can:users.create`, the
        // same as every other guarded route in api.php, and starts meaning the permission.
        Gate::define('users.create', fn (User $user) => $user->isAdmin());

        // Resetting somebody else's password — the administrator's alone, and a Gate for the
        // same reason as the line above rather than a weaker version of it.
        //
        // **This one is a takeover, not an edit.** Whoever sets a colleague's password can sign
        // in as them and act under their name in the audit trail, so it must not be a tick box
        // on the roles screen that somebody grants «to save the manager a phone call». Changing
        // one's *own* password is a different endpoint with a different guard: it asks for the
        // current password, because the account holder knows it and a stolen unlocked phone is
        // the risk there.
        Gate::define('users.password', fn (User $user) => $user->isAdmin());

        // Reading the print schedule: either of its two permissions is enough. A Gate ability
        // rather than a {@see PermissionName} case because it is derived, not ticked onto a
        // role. Spatie's gate hook returns null for a name it does not know, so this answers.
        Gate::define('print_schedule.read', fn (User $user) => $user->can(PermissionName::ViewPrintSchedule->value)
            || $user->can(PermissionName::ManagePrintSchedule->value));
    }
}
