<?php

use App\Application\Api\V1\Controllers\ActivityLogController;
use App\Application\Api\V1\Controllers\AuthController;
use App\Application\Api\V1\Controllers\BillboardController;
use App\Application\Api\V1\Controllers\BranchController;
use App\Application\Api\V1\Controllers\BusinessFieldController;
use App\Application\Api\V1\Controllers\CarrierController;
use App\Application\Api\V1\Controllers\CityController;
use App\Application\Api\V1\Controllers\CompanySettingController;
use App\Application\Api\V1\Controllers\CustomerCommentController;
use App\Application\Api\V1\Controllers\CustomerController;
use App\Application\Api\V1\Controllers\CustomerDesignController;
use App\Application\Api\V1\Controllers\CustomerMessageController;
use App\Application\Api\V1\Controllers\CustomerWalletController;
use App\Application\Api\V1\Controllers\DesignTicketCommentController;
use App\Application\Api\V1\Controllers\DesignTicketController;
use App\Application\Api\V1\Controllers\DesignTicketMessageController;
use App\Application\Api\V1\Controllers\EmployeeWalletController;
use App\Application\Api\V1\Controllers\EmployeeWithdrawalRequestController;
use App\Application\Api\V1\Controllers\ExpenseCategoryController;
use App\Application\Api\V1\Controllers\EzonePayWebhookController;
use App\Application\Api\V1\Controllers\FakeEzonePayController;
use App\Application\Api\V1\Controllers\FollowupController;
use App\Application\Api\V1\Controllers\FundBreakdownController;
use App\Application\Api\V1\Controllers\HealthController;
use App\Application\Api\V1\Controllers\HomeController;
use App\Application\Api\V1\Controllers\InstantOrderController;
use App\Application\Api\V1\Controllers\InstantPriceController;
use App\Application\Api\V1\Controllers\InternalTicketController;
use App\Application\Api\V1\Controllers\InvestmentFundController;
use App\Application\Api\V1\Controllers\InvestorController;
use App\Application\Api\V1\Controllers\InvestorDealController;
use App\Application\Api\V1\Controllers\InvestorPortalController;
use App\Application\Api\V1\Controllers\ManufacturingCostRateController;
use App\Application\Api\V1\Controllers\MyBankAccountController;
use App\Application\Api\V1\Controllers\MyWalletController;
use App\Application\Api\V1\Controllers\MyWithdrawalRequestController;
use App\Application\Api\V1\Controllers\NawrisGeographyController;
use App\Application\Api\V1\Controllers\NawrisSettlementImportController;
use App\Application\Api\V1\Controllers\NawrisWebhookController;
use App\Application\Api\V1\Controllers\NotificationController;
use App\Application\Api\V1\Controllers\NotificationPreferenceController;
use App\Application\Api\V1\Controllers\OnlinePaymentController;
use App\Application\Api\V1\Controllers\OrderBundleController;
use App\Application\Api\V1\Controllers\OrderController;
use App\Application\Api\V1\Controllers\OrderPaymentController;
use App\Application\Api\V1\Controllers\OrderPaymentFilterController;
use App\Application\Api\V1\Controllers\OrderPaymentReviewController;
use App\Application\Api\V1\Controllers\OrderPaymentSettlementController;
use App\Application\Api\V1\Controllers\OrderStatusUndoController;
use App\Application\Api\V1\Controllers\OrderTicketController;
use App\Application\Api\V1\Controllers\PermissionController;
use App\Application\Api\V1\Controllers\PreviewMockupController;
use App\Application\Api\V1\Controllers\PrintScheduleController;
use App\Application\Api\V1\Controllers\ProductCategoryController;
use App\Application\Api\V1\Controllers\ProductController;
use App\Application\Api\V1\Controllers\ProductImageController;
use App\Application\Api\V1\Controllers\ProfitAndLossController;
use App\Application\Api\V1\Controllers\PurchaseOrderController;
use App\Application\Api\V1\Controllers\PurchaseOrderCostRefundController;
use App\Application\Api\V1\Controllers\PurchaseOrderReturnController;
use App\Application\Api\V1\Controllers\RealtimeAuthController;
use App\Application\Api\V1\Controllers\RegionController;
use App\Application\Api\V1\Controllers\RoleController;
use App\Application\Api\V1\Controllers\SalesStatisticsController;
use App\Application\Api\V1\Controllers\ShippingCompanyController;
use App\Application\Api\V1\Controllers\ShortageController;
use App\Application\Api\V1\Controllers\StockArrivalController;
use App\Application\Api\V1\Controllers\StockBatchController;
use App\Application\Api\V1\Controllers\StockItemController;
use App\Application\Api\V1\Controllers\StockItemGroupController;
use App\Application\Api\V1\Controllers\StockMovementController;
use App\Application\Api\V1\Controllers\SupportTicketController;
use App\Application\Api\V1\Controllers\TreasuryAccountController;
use App\Application\Api\V1\Controllers\TreasuryExpenseController;
use App\Application\Api\V1\Controllers\TreasuryOperationController;
use App\Application\Api\V1\Controllers\TreasuryOverviewController;
use App\Application\Api\V1\Controllers\TreasurySettingsController;
use App\Application\Api\V1\Controllers\UserController;
use App\Application\Api\V1\Controllers\VendorCommentController;
use App\Application\Api\V1\Controllers\VendorController;
use App\Application\Api\V1\Controllers\VendorPaymentController;
use App\Application\Api\V1\Controllers\WarehouseController;
use App\Application\Api\V1\Controllers\WarehouseStockController;
use App\Application\Api\V1\Middleware\ArchivedOrderShortagesNeedTheArchiveGrant;
use App\Application\Api\V1\Middleware\ArchivedOrdersNeedTheArchiveGrant;
use App\Application\Api\V1\Middleware\VerifyEzonePaySignature;
use App\Application\Api\V1\Middleware\VerifyNawrisWebhook;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API routes — v1
|--------------------------------------------------------------------------
| Everything is versioned. A published contract is never changed in place;
| breaking changes go into a new `v2` group instead.
|
| These routes are the input to the OpenAPI spec at /docs/api.json — adding a
| route here makes it show up in the docs UI automatically.
*/

Route::prefix('v1')->group(function (): void {
    Route::get('health', HealthController::class)->name('health');

    /*
     * The carrier's webhook. Outside `auth:sanctum` because Nawris holds no token of ours — it is
     * guarded instead by a shared secret compared in constant time *and* an IP allowlist, both in
     * `VerifyNawrisWebhook`. The contract this integration was built from records a system where
     * the allowlist was written and never attached; here it is on the route.
     *
     * Throttled as well: an endpoint that moves orders and writes to the ledger should not be a
     * free retry loop for anyone holding the token.
     */
    Route::post('webhooks/nawris', NawrisWebhookController::class)
        ->middleware([VerifyNawrisWebhook::class, 'throttle:120,1,nawris-webhook'])
        ->name('webhooks.nawris');

    // EzonePay's webhook — CUSTOMER-WALLET §٥. Outside `auth:sanctum` like Nawris's; guarded by
    // the signature over the raw body, failing closed without a secret. Throttled the same way.
    Route::post('webhooks/ezonepay', EzonePayWebhookController::class)
        ->middleware([VerifyEzonePaySignature::class, 'throttle:120,1,ezonepay-webhook'])
        ->name('webhooks.ezonepay');

    // The pretend card page of `EZONE_PAY_DRIVER=fake` — never registered in production, and
    // answering 404 wherever the real gateway is bound.
    if (! app()->isProduction()) {
        Route::get('fake-ezone/pay/{link}', [FakeEzonePayController::class, 'show'])
            ->whereNumber('link')->name('fake-ezone.show');
        Route::post('fake-ezone/pay/{link}', [FakeEzonePayController::class, 'pay'])
            ->whereNumber('link')->middleware('throttle:30,1,fake-ezone')->name('fake-ezone.pay');
    }

    Route::prefix('auth')->name('auth.')->group(function (): void {
        // Throttled: unauthenticated and worth brute-forcing.
        //
        // **Every limit in this file has its own counter** (the third argument). Laravel keys
        // `throttle:N,1` by the user — or, signed out, the IP — and not by the route, so two
        // limits without one share a count: sixty realtime sign-ins a minute used up the six
        // announcements, and an office behind one IP shared its logins with its registrations.
        Route::post('register', [AuthController::class, 'register'])
            ->middleware('throttle:6,1,staff-register')
            ->name('register');

        Route::post('login', [AuthController::class, 'login'])
            ->middleware('throttle:6,1,staff-login')
            ->name('login');

        Route::middleware('auth:sanctum')->group(function (): void {
            Route::get('me', [AuthController::class, 'me'])->name('me');

            // Your own profile photo. No `can:` — every employee may change their own face.
            Route::post('me/photo', [AuthController::class, 'setPhoto'])->name('me.photo.set');
            Route::delete('me/photo', [AuthController::class, 'removePhoto'])->name('me.photo.remove');
            Route::post('logout', [AuthController::class, 'logout'])->name('logout');
            Route::post('logout-all', [AuthController::class, 'logoutAll'])->name('logout-all');
        });
    });

    Route::middleware('auth:sanctum')->group(function (): void {
        /*
         * Access is declared here with `can:` rather than checked inside controllers, so the
         * permission a route needs sits next to the route itself — there is no endpoint whose
         * guard you have to open a controller to discover.
         *
         * An administrator satisfies all of these by rule (Gate::before), so none of them ever
         * needs granting to that role.
         */

        // ── the home screen ─────────────────────────────────────────────────────────────
        // The one endpoint in this file with no `can:` beside it. See HomeController: it is the
        // landing screen, and a permission here would show a blank front door to somebody whose
        // job is a single status transition.
        Route::get('home/summary', [HomeController::class, 'summary'])->name('home.summary');

        // ── البثّ الحيّ ──────────────────────────────────────────────────────────────────
        // التوقيعُ الذي تدخل به الشاشةُ قناةً خاصة على Reverb. **بلا `can:` هنا أيضاً، عن
        // قصد**: الإذن يختلف باختلاف القناة، فمكانه القناةُ نفسها في routes/channels.php — قناةُ
        // المكتب تسأل `support.view`. ومُقيَّد، لأن كل عودةٍ للاتصال تطرق هذا الباب من جديد.
        Route::post('broadcasting/auth', RealtimeAuthController::class)
            ->middleware('throttle:60,1,staff-realtime')->name('broadcasting.auth');

        // ── access management ───────────────────────────────────────────────────────────
        Route::get('permissions', [PermissionController::class, 'index'])
            ->middleware('can:roles.manage')->name('permissions.index');

        Route::apiResource('roles', RoleController::class)
            ->middleware('can:roles.manage');

        Route::get('users', [UserController::class, 'index'])
            ->middleware('can:users.view')->name('users.index');

        // `users.create` is deliberately **not** a PermissionName case — it is a gate ability
        // defined in AppServiceProvider, so it cannot be ticked onto a role from the roles
        // screen and only an administrator satisfies it. Reads like every other guard on this
        // page precisely so that delegating it later changes nothing here.
        Route::post('users', [UserController::class, 'store'])
            ->middleware('can:users.create')->name('users.store');

        Route::get('users/{user}', [UserController::class, 'show'])
            ->middleware('can:users.view')->name('users.show');

        Route::put('users/{user}', [UserController::class, 'update'])
            ->middleware('can:users.manage')->name('users.update');

        Route::patch('users/{user}/roles', [UserController::class, 'syncRoles'])
            ->middleware('can:users.manage')->name('users.roles');

        // Resetting somebody else's password. `users.password` is a gate ability like
        // `users.create` above and for a sharper reason: whoever sets a colleague's password
        // can sign in as them and act under their name in the audit trail.
        Route::patch('users/{user}/password', [UserController::class, 'setPassword'])
            ->middleware('can:users.password')->name('users.password');

        // A wage is guarded apart from the rest of an employee's record: assigning somebody a
        // role and knowing what everyone is paid are different jobs.
        Route::patch('users/{user}/salary', [UserController::class, 'setSalary'])
            ->middleware('can:users.salary')->name('users.salary');
        Route::patch('users/{user}/auto-salary', [UserController::class, 'setAutoSalary'])
            ->middleware('can:users.salary')->name('users.auto-salary');

        // «خدمات الموظفين» — السعر المقترح من جنس الراتب، فخلف صلاحيته.
        Route::put('users/{user}/services/{service}', [UserController::class, 'setServicePrice'])
            ->middleware('can:users.salary')->name('users.services.update');
        Route::get('users/{user}/services/{service}/logs', [UserController::class, 'serviceLogs'])
            ->middleware('can:users.salary')->name('users.services.logs');

        // No destroy route, for the same reason customers and products have none: an account is
        // stopped, never deleted, so everything it recorded keeps naming somebody who exists.
        Route::patch('users/{user}/activation', [UserController::class, 'setActivation'])
            ->middleware('can:users.manage')->name('users.activation');

        // A colleague's profile photo. Multipart, so POST rather than PUT, as the category image.
        Route::post('users/{user}/photo', [UserController::class, 'setPhoto'])
            ->middleware('can:users.manage')->name('users.photo.set');
        Route::delete('users/{user}/photo', [UserController::class, 'removePhoto'])
            ->middleware('can:users.manage')->name('users.photo.remove');

        // Which group notifications wake this employee's phone — the administrator decides, not
        // the employee. Docs/notifications/PUSH-PREFERENCES.md.
        Route::get('users/{user}/notification-preferences', [NotificationPreferenceController::class, 'show'])
            ->middleware('can:users.manage')->name('users.notification-preferences.show');
        Route::put('users/{user}/notification-preferences', [NotificationPreferenceController::class, 'update'])
            ->middleware('can:users.manage')->name('users.notification-preferences.update');

        // ── «محفظة الموظف» ──────────────────────────────────────────────────────────────
        // EMPLOYEE-WALLET-DESIGN §٧. ستُّ صلاحيات، لأن استلام مالٍ ووعدَ موظفٍ بمالٍ وصرفَه له ثلاثُ
        // درجات ثقة. وقاعدةُ «لا تحرّك محفظتك بنفسك» في الخدمة لا هنا: الصلاحيةُ تُسأل عن المحافظ
        // كلها، وتلك عن هذه المحفظة.
        Route::get('users/{user}/wallet', [EmployeeWalletController::class, 'show'])
            ->middleware('can:users.wallet.view')->name('users.wallet.show');
        Route::get('users/{user}/wallet/entries', [EmployeeWalletController::class, 'entries'])
            ->middleware('can:users.wallet.view')->name('users.wallet.entries');
        Route::post('users/{user}/wallet/deposits', [EmployeeWalletController::class, 'deposit'])
            ->middleware('can:users.wallet.deposit')->name('users.wallet.deposit');
        Route::post('users/{user}/wallet/credits', [EmployeeWalletController::class, 'credit'])
            ->middleware('can:users.wallet.credit')->name('users.wallet.credit');
        Route::post('users/{user}/wallet/withdrawals', [EmployeeWalletController::class, 'withdraw'])
            ->middleware('can:users.wallet.withdraw')->name('users.wallet.withdraw');
        Route::post('users/{user}/wallet/adjustments', [EmployeeWalletController::class, 'adjust'])
            ->middleware('can:users.wallet.adjust')->name('users.wallet.adjust');
        // «حركات محافظ الموظفين» — كل المحافظ في صفحة.
        Route::get('employee-wallet-entries', [EmployeeWalletController::class, 'index'])
            ->middleware('can:users.wallet.view')->name('employee-wallet-entries.index');
        Route::post('employee-wallet-entries/{entry}/reverse', [EmployeeWalletController::class, 'reverse'])
            ->middleware('can:users.wallet.reverse')->name('employee-wallet-entries.reverse');

        // «محفظتي» — بلا صلاحية: كلُّ موظفٍ يقرأ محفظته هو، كما يقرأ حسابه في الخزينة.
        Route::get('my-wallet', [MyWalletController::class, 'show'])->name('my-wallet.show');
        Route::get('my-wallet/entries', [MyWalletController::class, 'entries'])->name('my-wallet.entries');

        // Asking for that money, and the account to send it to. No permission either, and nothing in
        // the path names another employee; somebody else's request is a 404.
        Route::get('my-wallet/withdrawal-requests', [MyWithdrawalRequestController::class, 'index'])
            ->name('my-wallet.withdrawal-requests.index');
        Route::post('my-wallet/withdrawal-requests', [MyWithdrawalRequestController::class, 'store'])
            ->name('my-wallet.withdrawal-requests.store');
        Route::post('my-wallet/withdrawal-requests/{withdrawal}/cancel', [MyWithdrawalRequestController::class, 'cancel'])
            ->name('my-wallet.withdrawal-requests.cancel');
        Route::put('my-wallet/bank-account', [MyBankAccountController::class, 'update'])
            ->name('my-wallet.bank-account.update');
        Route::delete('my-wallet/bank-account', [MyBankAccountController::class, 'destroy'])
            ->name('my-wallet.bank-account.destroy');

        // Finance's side of it. The queue opens for either of two permissions, which `can:` cannot
        // say, so the controller asks. Deciding is its own permission, not `users.wallet.withdraw`.
        Route::get('employee-withdrawal-requests', [EmployeeWithdrawalRequestController::class, 'index'])
            ->name('employee-withdrawal-requests.index');
        Route::post('employee-withdrawal-requests/{withdrawal}/approve', [EmployeeWithdrawalRequestController::class, 'approve'])
            ->middleware('can:users.wallet.approve_withdrawal')->name('employee-withdrawal-requests.approve');
        Route::post('employee-withdrawal-requests/{withdrawal}/reject', [EmployeeWithdrawalRequestController::class, 'reject'])
            ->middleware('can:users.wallet.approve_withdrawal')->name('employee-withdrawal-requests.reject');

        // ── customers ───────────────────────────────────────────────────────────────────
        // No destroy route on purpose: a customer is deactivated, never deleted, so orders
        // and history keep pointing at a row that still exists.
        Route::apiResource('customers', CustomerController::class)
            ->only(['index', 'show'])
            ->middleware('can:customers.view');

        Route::apiResource('customers', CustomerController::class)
            ->only(['store', 'update'])
            ->middleware('can:customers.manage');

        Route::patch('customers/{customer}/activation', [CustomerController::class, 'setActivation'])
            ->middleware('can:customers.manage')->name('customers.activation');

        // «محفظة الزبون» — Docs/payments/CUSTOMER-WALLET.md. Topped up and spent, never paid out;
        // four grants because seeing, adding, correcting and undoing are four trusts.
        Route::get('customers/{customer}/wallet', [CustomerWalletController::class, 'show'])
            ->middleware('can:customers.wallet.view')->name('customers.wallet.show');
        Route::get('customers/{customer}/wallet/entries', [CustomerWalletController::class, 'entries'])
            ->middleware('can:customers.wallet.view')->name('customers.wallet.entries');
        Route::post('customers/{customer}/wallet/top-ups', [CustomerWalletController::class, 'topUp'])
            ->middleware('can:customers.wallet.topup')->name('customers.wallet.top-up');
        Route::post('customers/{customer}/wallet/adjustments', [CustomerWalletController::class, 'adjust'])
            ->middleware('can:customers.wallet.adjust')->name('customers.wallet.adjust');
        // «المعاملات المالية» — every wallet on one page.
        Route::get('wallet-entries', [CustomerWalletController::class, 'index'])
            ->middleware('can:customers.wallet.view')->name('wallet-entries.index');
        Route::post('wallet-entries/{entry}/reverse', [CustomerWalletController::class, 'reverse'])
            ->middleware('can:customers.wallet.reverse')->name('wallet-entries.reverse');

        // «المدفوعات الإلكترونية» — CUSTOMER-WALLET §٥. «تحويل Ezone إلى المصرف» is a transfer like
        // any other, behind `treasury.record`.
        Route::get('online-payments', [OnlinePaymentController::class, 'index'])
            ->middleware('can:payments.online.view')->name('online-payments.index');
        Route::post('online-payments/{intent}/recheck', [OnlinePaymentController::class, 'recheck'])
            ->middleware('can:payments.online.reconcile')->name('online-payments.recheck');
        Route::get('online-payment-methods', [OnlinePaymentController::class, 'methods'])
            ->middleware('can:payments.online.view')->name('online-payment-methods.index');
        Route::patch('online-payment-methods/{method}', [OnlinePaymentController::class, 'updateMethod'])
            ->middleware('can:payments.online.manage')->name('online-payment-methods.update');
        Route::post('ezone-payouts', [OnlinePaymentController::class, 'payout'])
            ->middleware('can:treasury.record')->name('ezone-payouts.store');

        // A customer's artwork. `scoped()` makes {design} resolve *within* {customer}, so
        // another customer's design id is a 404 by construction rather than by a check somebody
        // has to remember — the same shape products.images and cities.regions already use.
        //
        // No `show`: the list carries every field, and a design is only ever met in a list.
        // No route replaces a file — see CustomerDesignController.
        Route::apiResource('customers.designs', CustomerDesignController::class)
            ->only(['index'])
            ->middleware('can:customers.view')
            ->scoped();

        Route::apiResource('customers.designs', CustomerDesignController::class)
            ->only(['store', 'update', 'destroy'])
            ->middleware('can:customers.manage')
            ->scoped();

        // A customer's notes — what staff write to each other about them.
        //
        // The whole set sits behind `customers.view`, including the writes, and that is the
        // decision: a note is a working tool, not a privilege, and anyone who may look a
        // customer up may leave the next person a sentence about them. Who may change *this*
        // note is a per-row question — its author, or a moderator — so it is answered in the
        // controller rather than by a middleware that can only see the route.
        //
        // No `show`: the list carries every field, and a note is only ever met in a list.
        Route::apiResource('customers.comments', CustomerCommentController::class)
            ->only(['index', 'store', 'update', 'destroy'])
            ->middleware('can:customers.view')
            ->scoped();

        // ── لوحة الإعلانات ──────────────────────────────────────────────────────────────
        // The banners on the customer app's home screen. **One permission rather than the usual
        // view/manage pair**: nobody reads this list except to change it — the app has its own
        // unguarded endpoint, and staff have no screen that merely displays posters.
        //
        // A destroy route exists, unlike customers and products, for the reason cities have one:
        // nothing points at a poster, so a wrong one comes down rather than being lived with.
        Route::apiResource('billboards', BillboardController::class)
            ->only(['index', 'store', 'update', 'destroy'])
            ->middleware('can:billboards.manage');

        // ── Preview mockups ──────────────────────────────────────────────────────────────
        // The products the design preview tool draws artwork on. **Reading the active list needs
        // no permission** — the tool itself has none — while every management route sits behind
        // `preview_mockups.manage`.
        //
        // **The order matters:** `all` and `order` are declared before the `{mockup}` routes so
        // they are never read as an id.
        Route::get('preview-mockups', [PreviewMockupController::class, 'index'])
            ->name('preview-mockups.index');

        Route::middleware('can:preview_mockups.manage')->group(function () {
            Route::get('preview-mockups/all', [PreviewMockupController::class, 'all'])
                ->name('preview-mockups.all');
            Route::patch('preview-mockups/order', [PreviewMockupController::class, 'reorder'])
                ->name('preview-mockups.reorder');
            Route::post('preview-mockups', [PreviewMockupController::class, 'store'])
                ->name('preview-mockups.store');
            Route::patch('preview-mockups/{mockup}', [PreviewMockupController::class, 'update'])
                ->name('preview-mockups.update');
            // POST because it is multipart, the same split as `product-categories/{…}/image`.
            Route::post('preview-mockups/{mockup}/image', [PreviewMockupController::class, 'replaceImage'])
                ->name('preview-mockups.image');
            Route::delete('preview-mockups/{mockup}', [PreviewMockupController::class, 'destroy'])
                ->name('preview-mockups.destroy');
        });

        // ── تذاكر الدعم ─────────────────────────────────────────────────────────────────
        // What customers are asking, and the answers. **A view/manage pair**, unlike the
        // billboard above: reading the queue is something a whole shift may need, while
        // answering and closing is a job.
        //
        // No `store` — a ticket is a customer starting a conversation, and the shop opening one
        // on their behalf would be a thread they never asked for.
        Route::get('support/tickets', [SupportTicketController::class, 'index'])
            ->middleware('can:support.view')->name('support.tickets.index');

        Route::get('support/tickets/{ticket}', [SupportTicketController::class, 'show'])
            ->whereNumber('ticket')->middleware('can:support.view')->name('support.tickets.show');

        Route::post('support/tickets/{ticket}/messages', [SupportTicketController::class, 'reply'])
            ->whereNumber('ticket')->middleware('can:support.manage')->name('support.tickets.messages.store');

        Route::patch('support/tickets/{ticket}/assignment', [SupportTicketController::class, 'assign'])
            ->whereNumber('ticket')->middleware('can:support.manage')->name('support.tickets.assignment');

        Route::post('support/tickets/{ticket}/close', [SupportTicketController::class, 'close'])
            ->whereNumber('ticket')->middleware('can:support.manage')->name('support.tickets.close');

        // الموظفُ لا يكتب في تذكرةٍ مغلقة، فهذا طريقُه إليها: يفتحها عن قصد ثم يكتب.
        Route::post('support/tickets/{ticket}/reopen', [SupportTicketController::class, 'reopen'])
            ->whereNumber('ticket')->middleware('can:support.manage')->name('support.tickets.reopen');

        // ── متابعة العملاء ──────────────────────────────────────────────────────────────
        // Daily call lists and the customer's follow-up log — CUSTOMER-FOLLOWUP-PLAN.md. `today`
        // and `log` check their grants inside: a worker reads her own list, a holder of
        // `view_all` or `manage` may read a colleague's.
        Route::get('followups/today', [FollowupController::class, 'today'])->name('followups.today');
        // «موظفو المتابعة» — view_all or manage, checked inside.
        Route::get('followups/workers', [FollowupController::class, 'workers'])->name('followups.workers');
        // «لوحة المتابعة» — view_all or manage, checked inside.
        Route::get('followups/board', [FollowupController::class, 'board'])->name('followups.board');
        Route::get('followups/board/attempts', [FollowupController::class, 'boardAttempts'])->name('followups.board.attempts');
        Route::get('customers/{customer}/followup-orders', [FollowupController::class, 'linkableOrders'])
            ->middleware('can:customer_followups.work')->name('customers.followup-orders');
        Route::post('followups/reassign', [FollowupController::class, 'reassignAll'])
            ->middleware('can:customer_followups.manage')->name('followups.reassign-all');
        Route::get('followups/open/{user}', [FollowupController::class, 'openTasks'])
            ->whereNumber('user')
            ->middleware('can:customer_followups.manage')->name('followups.open');
        Route::post('followups/{followup}/attempts', [FollowupController::class, 'recordOnTask'])
            ->whereNumber('followup')
            ->middleware('can:customer_followups.work')->name('followups.attempts.store');
        Route::patch('followups/{followup}/assignee', [FollowupController::class, 'reassign'])
            ->whereNumber('followup')
            ->middleware('can:customer_followups.manage')->name('followups.assignee');
        Route::get('customers/{customer}/followups', [FollowupController::class, 'log'])
            ->name('customers.followups.index');
        Route::post('customers/{customer}/followup-attempts', [FollowupController::class, 'recordOnCustomer'])
            ->middleware('can:customer_followups.work')->name('customers.followup-attempts.store');
        Route::patch('customers/{customer}/marketing-opt-out', [FollowupController::class, 'setOptOut'])
            ->middleware('can:customer_followups.manage')->name('customers.marketing-opt-out');
        Route::get('settings/followups', [FollowupController::class, 'settings'])
            ->middleware('can:customer_followups.manage')->name('settings.followups.show');
        Route::put('settings/followups', [FollowupController::class, 'updateSettings'])
            ->middleware('can:customer_followups.manage')->name('settings.followups.update');

        // ── التذاكر الداخلية ─────────────────────────────────────────────────────────────
        // موظفٌ يكتب إلى زميل، كما في بريمولا — INTERNAL-TICKETS-DESIGN. **بلا `can:` على أيٍّ منها**:
        // كلُّ موظفٍ يفتح تذكرةً ويكتب فيما هو طرفٌ فيه، والحكمُ على الصف في السياق — تذكرةٌ لا يراها
        // القارئ ٤٠٤، وما يراها ولا يكتب فيها ٤٠٣.
        Route::prefix('internal-tickets')->name('internal-tickets.')->group(function (): void {
            Route::get('/', [InternalTicketController::class, 'index'])->name('index');
            Route::post('/', [InternalTicketController::class, 'store'])->name('store');
            Route::get('home', [InternalTicketController::class, 'home'])->name('home');
            Route::get('colleagues', [InternalTicketController::class, 'colleagues'])->name('colleagues');
            Route::get('categories', [InternalTicketController::class, 'categories'])->name('categories');

            Route::get('{ticket}', [InternalTicketController::class, 'show'])->whereNumber('ticket')->name('show');
            Route::post('{ticket}/messages', [InternalTicketController::class, 'reply'])
                ->whereNumber('ticket')->name('messages.store');
            Route::patch('{ticket}/messages/{message}', [InternalTicketController::class, 'editMessage'])
                ->whereNumber(['ticket', 'message'])->name('messages.update');
            Route::delete('{ticket}/messages/{message}', [InternalTicketController::class, 'retractMessage'])
                ->whereNumber(['ticket', 'message'])->name('messages.destroy');
            Route::post('{ticket}/read', [InternalTicketController::class, 'read'])->whereNumber('ticket')->name('read');
            Route::post('{ticket}/seen', [InternalTicketController::class, 'seen'])->whereNumber('ticket')->name('seen');
            Route::post('{ticket}/close', [InternalTicketController::class, 'close'])->whereNumber('ticket')->name('close');
            Route::patch('{ticket}/transfer', [InternalTicketController::class, 'transfer'])
                ->whereNumber('ticket')->name('transfer');
        });

        // ── مجالات العمل ────────────────────────────────────────────────────────────────
        // What a customer's shop sells. Reading is granted to every role — the customer form
        // cannot be filled in without the list — while curating the list is a rarer job, so it
        // is split off exactly as the delivery map's is.
        //
        // A destroy route exists, unlike customers and products, because this is a curated list
        // and a typo in it should be removable. The action refuses once any shop points at the
        // field; deactivation is what retires one in use.
        Route::apiResource('business-fields', BusinessFieldController::class)
            ->only(['index', 'show'])
            ->middleware('can:business_fields.view')
            ->parameters(['business-fields' => 'business_field']);

        Route::apiResource('business-fields', BusinessFieldController::class)
            ->only(['store', 'update', 'destroy'])
            ->middleware('can:business_fields.manage')
            ->parameters(['business-fields' => 'business_field']);

        Route::patch('business-fields/{business_field}/activation', [BusinessFieldController::class, 'setActivation'])
            ->middleware('can:business_fields.manage')->name('business-fields.activation');

        // ── catalogue ───────────────────────────────────────────────────────────────────
        // التصنيفات — the headings the catalogue is organised under. Declared *before* the
        // product routes so `products/{product}` never swallows a path of its own; they are a
        // sibling resource rather than a nested one, because a category exists whether or not
        // any product is in it.
        //
        // No pair of its own: whoever may read products needs the categories to read them by,
        // and whoever maintains products maintains the headings they sit under.
        Route::apiResource('product-categories', ProductCategoryController::class)
            ->only(['index', 'show'])
            ->middleware('can:products.view')
            ->parameters(['product-categories' => 'product_category']);

        // The whole order in one call — see ProductCategoryController::reorder().
        //
        // **Declared before the resource routes, and that is load-bearing.** Laravel matches in
        // registration order, so `product-categories/{product_category}` would take «order» as
        // an id and hand the binding a string the database refuses to cast.
        Route::patch('product-categories/order', [ProductCategoryController::class, 'reorder'])
            ->middleware('can:products.manage')->name('product-categories.reorder');

        // A destroy route exists, unlike products themselves, because this is a curated list and
        // a typo in it should be removable. The action refuses once any product points at the
        // category; deactivation is what retires one in use.
        Route::apiResource('product-categories', ProductCategoryController::class)
            ->only(['store', 'update', 'destroy'])
            ->middleware('can:products.manage')
            ->parameters(['product-categories' => 'product_category']);

        Route::patch('product-categories/{product_category}/activation', [ProductCategoryController::class, 'setActivation'])
            ->middleware('can:products.manage')->name('product-categories.activation');

        // The picture the catalogue prints above a heading. `POST` rather than `PUT` because it
        // is multipart, exactly as the product image endpoints are.
        Route::post('product-categories/{product_category}/image', [ProductCategoryController::class, 'setImage'])
            ->middleware('can:products.manage')->name('product-categories.image.set');

        Route::delete('product-categories/{product_category}/image', [ProductCategoryController::class, 'removeImage'])
            ->middleware('can:products.manage')->name('product-categories.image.remove');

        // Reading the catalogue and pricing a quantity are everyday work; changing what things
        // cost is not. Hence two permissions rather than one.
        // The archive. **Declared before the resource routes**, for the reason the order archive
        // is: `products/{product}` would read the word «archive» as a product id and 404. Behind
        // `products.view` as well as its own grant, so the archive is never a back door into a
        // catalogue the reader may not see. See Docs/products/PRODUCT-ARCHIVE.md.
        Route::get('products/archive', [ProductController::class, 'archive'])
            ->middleware(['can:products.view', 'can:products.archive'])->name('products.archive');

        Route::apiResource('products', ProductController::class)
            ->only(['index', 'show'])
            ->middleware('can:products.view');

        // Pricing lives behind an endpoint rather than in the client, so the number a customer
        // is shown and the number written to an order come from the same code.
        Route::post('products/{product}/quote', [ProductController::class, 'quote'])
            ->middleware('can:products.view')->name('products.quote');

        // «الاطلاع على الأسعار» — who has read the product's latest instant-sale price change
        // (INSTANT-PRICES-HANDOVER.md §4.9).
        Route::get('products/{product}/instant-price-acknowledgements', [InstantPriceController::class, 'acknowledgements'])
            ->middleware('can:products.view')->name('products.instant-price-acknowledgements');

        // A product that has been used is deactivated, never deleted, so past orders keep
        // pointing at a row that still exists. The destroy route below does not contradict
        // that: it archives (soft deletes) only a product nothing refers to, and refuses any
        // other — see ArchiveProduct.
        Route::apiResource('products', ProductController::class)
            ->only(['store', 'update'])
            ->middleware('can:products.manage');

        Route::delete('products/{product}', [ProductController::class, 'destroy'])
            ->middleware('can:products.archive')->name('products.destroy');

        // `withTrashed()` so the binding finds an archived product at all; without it every
        // restore would be a 404. Only this route opens archived products — every other one
        // keeps the ordinary binding, so an archived product cannot be edited or priced.
        Route::post('products/{product}/restore', [ProductController::class, 'restore'])
            ->withTrashed()
            ->middleware('can:products.archive')->name('products.restore');

        Route::patch('products/{product}/activation', [ProductController::class, 'setActivation'])
            ->middleware('can:products.manage')->name('products.activation');

        // scoped() makes {image} resolve *within* {product}, so another product's image id is a
        // 404 rather than something every controller method has to remember to check.
        Route::apiResource('products.images', ProductImageController::class)
            ->only(['store', 'update', 'destroy'])
            ->parameters(['images' => 'image'])
            ->middleware('can:products.manage')
            ->scoped();

        // ── orders ──────────────────────────────────────────────────────────────────────
        // The state machine's guards are *not* here, and that is the one deliberate exception
        // to this file's own rule. The permission a status change costs depends on the status
        // being asked for, which lives in the request body — a route cannot see it. So
        // ChangeOrderStatusRequest::authorize() looks it up from OrderStatus and answers 403,
        // and the route below only asks that the caller be allowed to see the order at all.
        //
        // Same reasoning for the discount and the additional cost: `orders.discount` and
        // `orders.additional_cost` are enforced inside the domain, so they hold for a console
        // command and a future import too, not only for this endpoint.
        //
        // And a third exception, of the same shape, on the three routes that read into the
        // archive: what an archived order costs to read cannot be written as a `can:` either,
        // because it depends on the row the route bound rather than on the route. See
        // {@see ArchivedOrdersNeedTheArchiveGrant}, which is attached to each of the three.
        // Declared *before* the resource: `apiResource` registers `/orders/{order}`, and
        // implicit binding would try to resolve the word "summary" as an order id and 404.
        Route::get('orders/summary', [OrderController::class, 'statusCounts'])
            ->middleware('can:orders.view')->name('orders.summary');

        // «الطلبات الفورية» — INSTANT-ORDERS-PLAN.md. The screen that takes one reads the
        // employee's branches, finds the customer by phone and lists the sellable products; each
        // behind the create grant, since that is the only screen that asks. The branch the
        // employee may act for is checked in the domain, beside the rest of the sale's rules.
        // Moving an instant order afterwards goes through `orders/{order}/status` like any order.
        Route::middleware('can:instant_orders.create')->group(function (): void {
            Route::get('instant-orders/branches', [InstantOrderController::class, 'branches'])
                ->name('instant-orders.branches');
            Route::get('instant-orders/customer', [InstantOrderController::class, 'customer'])
                ->name('instant-orders.customer');
            Route::get('instant-orders/products', [InstantOrderController::class, 'products'])
                ->name('instant-orders.products');
            Route::post('instant-orders', [InstantOrderController::class, 'store'])
                ->name('instant-orders.store');

            // «البيع الفوري» on the home screen — the prices and «تم الاطلاع على السعر الجديد»
            // (INSTANT-PRICES-HANDOVER.md). Whoever may sell instantly may read what to sell at.
            Route::get('instant-sale/prices', [InstantPriceController::class, 'board'])
                ->name('instant-sale.prices');
            Route::post('instant-sale/prices/{product}/acknowledge', [InstantPriceController::class, 'acknowledge'])
                ->name('instant-sale.prices.acknowledge');
        });

        Route::put('instant-orders/{order}', [InstantOrderController::class, 'update'])
            ->middleware('can:instant_orders.update')->name('instant-orders.update');

        // «إعدادات الفروع» — the office-pickup cities as branches (INSTANT-ORDERS-PLAN.md §8).
        Route::middleware('can:branches.manage')->group(function (): void {
            Route::get('branches', [BranchController::class, 'index'])->name('branches.index');
            // Before `branches/{branch}`, or the word would be bound as a branch id.
            Route::put('branches/late-hours', [BranchController::class, 'lateHours'])->name('branches.late-hours');
            Route::put('branches/{branch}', [BranchController::class, 'update'])->name('branches.update');
        });

        // The archive: the deleted orders, read through the same list and the same chips. Behind
        // its own grant rather than `orders.view` — deleting is somebody's admission of a mistake,
        // and a shop may reasonably let the whole floor read orders without letting the whole
        // floor read the mistakes.
        //
        // Declared *before* the resource, for the third time in this file and the same reason as
        // `orders/summary` above: `apiResource` registers `/orders/{order}`, and implicit binding
        // would try to resolve the word "archive" as an order id and 404.
        Route::get('orders/archive', [OrderController::class, 'archive'])
            ->middleware('can:orders.archive.view')->name('orders.archive');

        Route::get('orders/archive/summary', [OrderController::class, 'archiveStatusCounts'])
            ->middleware('can:orders.archive.view')->name('orders.archive.summary');

        Route::apiResource('orders', OrderController::class)
            ->only(['index'])
            ->middleware('can:orders.view');

        // **`show` is written out rather than left to `apiResource`, and it is the first
        // `withTrashed()` in this file.** Two things it needs that the resource cannot express: a
        // binding that resolves a deleted order at all, and the archive's own grant beside
        // `orders.view` — which is a closure, and `apiResource` casts its middleware to strings.
        //
        // The convention the first `withTrashed()` sets is deliberately narrow: reading an
        // archived order is opened, and nothing else is. `update` keeps the ordinary binding
        // below, so an archived order is a 404 to every write — which is what stops an edit
        // landing on a row that is in no list.
        Route::get('orders/{order}', [OrderController::class, 'show'])
            ->withTrashed()
            ->middleware(['can:orders.view', ArchivedOrdersNeedTheArchiveGrant::class])
            ->name('orders.show');

        // «التذاكر المرتبطة» تحت الطلبية، بحارسَي `show` نفسيهما: تُقرأ حيث تُقرأ الطلبية، أرشيفاً
        // كانت أو لا. وما وراء ذلك قاعدةُ كلّ نوع — انظر OrderTicketsQuery.
        Route::get('orders/{order}/tickets', [OrderTicketController::class, 'index'])
            ->withTrashed()
            ->middleware(['can:orders.view', ArchivedOrdersNeedTheArchiveGrant::class])
            ->name('orders.tickets.index');

        Route::apiResource('orders', OrderController::class)
            ->only(['store', 'update'])
            ->middleware('can:orders.manage');

        // A bundle and its orders created together, or new orders into one that exists. The
        // parameter is named so implicit binding finds `OrderBundle`; a deleted bundle is a 404.
        Route::get('order-bundles', [OrderBundleController::class, 'index'])
            ->middleware('can:orders.view')->name('order-bundles.index');
        Route::get('order-bundles/{orderBundle}', [OrderBundleController::class, 'show'])
            ->middleware('can:orders.view')->name('order-bundles.show');
        Route::patch('order-bundles/{orderBundle}', [OrderBundleController::class, 'update'])
            ->middleware('can:orders.manage')->name('order-bundles.update');
        Route::post('order-bundles', [OrderBundleController::class, 'store'])
            ->middleware('can:orders.manage')->name('order-bundles.store');
        Route::post('order-bundles/{orderBundle}/orders', [OrderBundleController::class, 'storeOrders'])
            ->middleware('can:orders.manage')->name('order-bundles.orders.store');
        Route::post('order-bundles/{orderBundle}/attach', [OrderBundleController::class, 'attach'])
            ->middleware('can:orders.manage')->name('order-bundles.attach');
        Route::delete('order-bundles/{orderBundle}/orders/{order}', [OrderBundleController::class, 'detach'])
            ->scopeBindings()->middleware('can:orders.manage')->name('order-bundles.orders.detach');
        Route::delete('order-bundles/{orderBundle}', [OrderBundleController::class, 'destroy'])
            ->middleware('can:orders.manage')->name('order-bundles.destroy');

        // `active` is declared before the `{printSchedule}` wildcard so it is not read as an id.
        Route::get('print-schedules', [PrintScheduleController::class, 'closed'])
            ->middleware('can:print_schedule.manage')->name('print-schedules.closed');
        Route::get('print-schedules/active', [PrintScheduleController::class, 'active'])
            ->middleware('can:print_schedule.read')->name('print-schedules.active');
        Route::get('print-schedules/candidates', [PrintScheduleController::class, 'candidates'])
            ->middleware('can:print_schedule.manage')->name('print-schedules.candidates');
        Route::get('print-schedules/{printSchedule}', [PrintScheduleController::class, 'show'])
            ->middleware('can:print_schedule.read')->name('print-schedules.show');
        Route::post('print-schedules', [PrintScheduleController::class, 'store'])
            ->middleware('can:print_schedule.manage')->name('print-schedules.store');
        Route::post('print-schedules/{printSchedule}/entries', [PrintScheduleController::class, 'addOrders'])
            ->middleware('can:print_schedule.manage')->name('print-schedules.entries.add');
        Route::delete('print-schedules/{printSchedule}/entries/{entry}', [PrintScheduleController::class, 'removeEntry'])
            ->scopeBindings()->middleware('can:print_schedule.manage')->name('print-schedules.entries.remove');
        Route::put('print-schedules/{printSchedule}/sequence', [PrintScheduleController::class, 'reorder'])
            ->middleware('can:print_schedule.manage')->name('print-schedules.sequence');
        Route::post('print-schedules/{printSchedule}/close', [PrintScheduleController::class, 'close'])
            ->middleware('can:print_schedule.manage')->name('print-schedules.close');
        Route::post('print-schedules/{printSchedule}/roll-over', [PrintScheduleController::class, 'rollOver'])
            ->middleware('can:print_schedule.manage')->name('print-schedules.roll-over');

        // **There is a destroy route now, and it does not contradict the reason there was none.**
        // That reason still stands for ending an order: «إلغاء تام» is how the business finishes
        // one, with a reason attached, and it stays in the list wearing it. This deletes the row
        // that should never have been written — a duplicate, a wrong number, somebody's trial —
        // which is a different question with a different answer, and it is asked far less often.
        // Its own grant for that reason. See Docs/orders/ORDER-DELETE-AND-ARCHIVE.md §1.
        Route::delete('orders/{order}', [OrderController::class, 'destroy'])
            ->middleware('can:orders.delete')->name('orders.destroy');

        // And back out again. `withTrashed()` is not decoration here: without it the binding is
        // soft-delete-scoped and this endpoint would 404 on the only orders it exists for.
        //
        // A grant of its own rather than the delete's, because it is the heavier of the two: a
        // restore takes stock back off the shelf, at today's cost layers rather than the ones the
        // order left with.
        Route::post('orders/{order}/restore', [OrderController::class, 'restore'])
            ->withTrashed()
            ->middleware('can:orders.restore')->name('orders.restore');

        Route::post('orders/{order}/status', [OrderController::class, 'changeStatus'])
            ->middleware('can:orders.view')->name('orders.status');

        // Undoing one. `can:` sits here rather than in the request for the same reason the
        // shortage route's does: unlike a status change this endpoint costs one fixed grant
        // whatever the body says. It is the cancellation's own — whoever the business trusts to
        // write an order off is who it trusts to say the write-off was a mistake — and the
        // destination is never in the payload, so there is nothing else for a guard to read.
        Route::post('orders/{order}/reinstate', [OrderController::class, 'reinstate'])
            ->middleware('can:orders.status.cancelled')->name('orders.reinstate');

        // And the way back out of «تم التسوية». A grant of its own — see
        // `PermissionName::UnsettleOrders` — and, like the one above, fixed whatever the body says.
        Route::post('orders/{order}/unsettle', [OrderController::class, 'unsettle'])
            ->middleware('can:orders.status.unsettle')->name('orders.unsettle');

        // And out of «تم الاستلام», back to wherever the order was delivered from.
        Route::post('orders/{order}/undo-delivery', [OrderController::class, 'undoDelivery'])
            ->middleware('can:orders.status.undo_delivery')->name('orders.undo_delivery');

        // «تراجع عن الحالة» — one step back from any status (ORDER-STATUS-UNDO.md). The preview
        // writes nothing and the undo re-plans under the lock; both cost the one grant, which
        // nobody holds until the owner hands it out.
        Route::get('orders/{order}/undo-status', [OrderStatusUndoController::class, 'show'])
            ->middleware('can:orders.status.undo')->name('orders.undo_status.show');
        Route::post('orders/{order}/undo-status', [OrderStatusUndoController::class, 'store'])
            ->middleware('can:orders.status.undo')->name('orders.undo_status');

        // What is missing from each line — and therefore what the customer is charged, since a
        // line is billed for what is left of it. `can:` sits here rather than in the request
        // because unlike a status change this endpoint costs the same grant whatever it says:
        // the person who declares a shortage is the person who corrects one.
        // **What the shelves say this order is short of** — a read, and only a read. The
        // deduction still refuses what it cannot cover on its own terms; this is what lets the
        // «نواقص» screen arrive with its boxes already filled rather than making a foreman work
        // four numbers out of one refusal about a balance.
        //
        // Behind `orders.status.shortage` rather than `orders.view`: the one thing it is for is
        // declaring a shortage, and whoever may not do that has no use for the suggestion.
        Route::get('orders/{order}/stock-shortfall', [OrderController::class, 'stockShortfall'])
            ->middleware('can:orders.status.shortage')->name('orders.stock-shortfall');

        Route::patch('orders/{order}/shortages', [OrderController::class, 'setShortages'])
            ->middleware('can:orders.status.shortage')->name('orders.shortages');

        // "Manage order lines" — each line's quantity and stock quantity on any open order, apart
        // from the ordinary edit, which keeps its own locks (owner's decision, 2026-11-28). The
        // grant keeps the old full edit's key so existing roles keep it. What may change, and
        // why not, is ManageLineFields' answer; the preview checks the same and writes nothing.
        Route::put('orders/{order}/lines', [OrderController::class, 'manageLines'])
            ->middleware('can:orders.edit_fully')->name('orders.lines.manage');
        Route::post('orders/{order}/lines/preview', [OrderController::class, 'previewLines'])
            ->middleware('can:orders.edit_fully')->name('orders.lines.preview');

        // «هل أُبلِغ الزبون أنّ طلبه جاهز؟» — a note about a message somebody sent on their own
        // phone, so the only thing this API can do is record that they say they sent it. `can:`
        // sits here rather than in the request for the reason the shortage route's does: this
        // endpoint costs one fixed grant whatever the body says, and the untick is the same
        // decision as the tick.
        // «التوصيل على: المستلم / علينا» — a route of its own rather than a field on the edit,
        // because changing it tells Nawris, and it stays open at «جاري التوصيل» when the edit
        // form's address and phone are frozen. DELIVERY-PAYER.md.
        Route::patch('orders/{order}/delivery-payer', [OrderController::class, 'changeDeliveryPayer'])
            ->middleware('can:orders.manage')->name('orders.delivery-payer');

        // «طلبية تعويض» on an existing order — its own route for the delivery payer's reason:
        // every edit re-sends the whole order, and a flag that zeroes the total must not ride
        // along. `orders.compensation` is the domain's check. ORDER-COMPENSATION.md.
        Route::patch('orders/{order}/compensation', [OrderController::class, 'changeCompensation'])
            ->middleware('can:orders.manage')->name('orders.compensation');

        // «أجرة التصميم» — its own route because employees never see the fee, so the edit form
        // they send cannot carry it. The grant is the whole guard. ORDER-DESIGN-FEE.md.
        Route::patch('orders/{order}/design-fee', [OrderController::class, 'setDesignFee'])
            ->middleware('can:orders.design_fee')->name('orders.design-fee');

        Route::patch('orders/{order}/ready-message', [OrderController::class, 'confirmReadyMessage'])
            ->middleware('can:orders.ready_message')->name('orders.ready-message');

        // «هل تواصلنا مع الزبون بعد أن رجعت طلبيته؟» — the return-side twin, on the same grant:
        // whoever talks to customers about ready orders talks to them about returned ones.
        Route::patch('orders/{order}/return-message', [OrderController::class, 'confirmReturnMessage'])
            ->middleware('can:orders.ready_message')->name('orders.return-message');

        // «هل أُرسلت الطلبية للمورد؟» — the vendor-side twin on an outsourced order, on the grant
        // that sends the order to «قيد التصنيع»: whoever hands the job to the vendor tells them.
        Route::patch('orders/{order}/vendor-message', [OrderController::class, 'confirmVendorMessage'])
            ->middleware('can:orders.status.manufacturing')->name('orders.vendor-message');

        // «هل وصل العربون فعلاً؟» — a second person's check on what the counter claimed when it
        // moved the order to «عربون مدفوع». Its own grant, and the domain refuses it to whoever
        // made the claim, so the two halves are necessarily two people.
        //
        // A route of its own rather than a field on `PATCH /orders/{order}`: anything that could
        // ride along with an ordinary edit would hand the accountant's signature to everybody who
        // may correct a phone number.
        Route::patch('orders/{order}/deposit-receipt', [OrderController::class, 'confirmDepositReceipt'])
            ->middleware('can:orders.deposit.confirm')->name('orders.deposit-receipt');

        // Designs are chosen from the customer's library, never uploaded here. scoped() makes
        // {design} resolve *within* {order}, so another order's design id is a 404 by
        // construction rather than by a check somebody has to remember.
        Route::post('orders/{order}/designs', [OrderController::class, 'storeDesign'])
            ->middleware('can:orders.designs.manage')->name('orders.designs.store');

        Route::post('orders/{order}/designs/{design}/review', [OrderController::class, 'reviewDesign'])
            ->scopeBindings()
            ->middleware('can:orders.designs.manage')->name('orders.designs.review');

        // «ألوان الطباعة» on one version — the order's own copy, under the artwork's lock.
        Route::patch('orders/{order}/designs/{design}/colors', [OrderController::class, 'updateDesignColors'])
            ->scopeBindings()
            ->middleware('can:orders.designs.manage')->name('orders.designs.colors');

        // Bags spoiled producing one line. Guarded by inventory.manage rather than an orders.*
        // permission — it draws stock and posts a FIFO cost the same way a fulfillment does, so
        // it is squarely part of the stock ledger regardless of which controller the route lives
        // on, the same reasoning PurchaseOrderController::receiveArrival() already carries.
        Route::post('orders/{order}/items/{item}/scrap', [OrderController::class, 'storeScrapLoss'])
            ->scopeBindings()
            ->middleware('can:inventory.manage')->name('orders.items.scrap');

        // The vendor's cost for a وسيط line that went past «جاهزة» without one — once. Both
        // grants: changing the order is `orders.manage`, and naming what the vendor charges is
        // `products.view_cost`, the grant that guards every other copy of the figure.
        Route::post('orders/{order}/items/{item}/vendor-cost', [OrderController::class, 'storeVendorCost'])
            ->scopeBindings()
            ->middleware(['can:orders.manage', 'can:products.view_cost'])->name('orders.items.vendor-cost');

        // ── the carrier ─────────────────────────────────────────────────────────────────
        // Two queues that exist because this integration can fail quietly: webhooks that arrived
        // and were never processed, and orders dispatched but never lodged. Reading is its own
        // permission from acting: seeing that a parcel is stuck is not the same authority as
        // re-lodging it or closing a delivery conflict.
        Route::get('carrier/events', [CarrierController::class, 'events'])
            ->middleware('can:carrier.view')->name('carrier.events');

        // تقرير النورس: يسوّي طلبيات ويحرّك مالها، فصلاحيته صلاحية «تم التسوية» نفسها — لا يكتسب أحد
        // بالجملة ما لا يملكه بالمفرد. والقالب قبل `{import}`، وإلا قُرئ رقم دفعة.
        Route::get('carrier/settlement-imports/template', [NawrisSettlementImportController::class, 'template'])
            ->middleware('can:orders.status.settled')->name('carrier.settlement-imports.template');

        Route::post('carrier/settlement-imports/preview', [NawrisSettlementImportController::class, 'preview'])
            ->middleware('can:orders.status.settled')->name('carrier.settlement-imports.preview');

        Route::post('carrier/settlement-imports', [NawrisSettlementImportController::class, 'store'])
            ->middleware('can:orders.status.settled')->name('carrier.settlement-imports.store');

        Route::get('carrier/settlement-imports', [NawrisSettlementImportController::class, 'index'])
            ->middleware('can:orders.status.settled')->name('carrier.settlement-imports.index');

        Route::get('carrier/settlement-imports/{import}', [NawrisSettlementImportController::class, 'show'])
            ->middleware('can:orders.status.settled')->name('carrier.settlement-imports.show');

        Route::get('carrier/parcels', [CarrierController::class, 'parcels'])
            ->middleware('can:carrier.view')->name('carrier.parcels');

        Route::get('carrier/not-lodged', [CarrierController::class, 'notLodged'])
            ->middleware('can:carrier.view')->name('carrier.not-lodged');

        Route::post('carrier/orders/{order}/lodge', [CarrierController::class, 'lodge'])
            ->middleware('can:carrier.manage')->name('carrier.lodge');

        // Several orders in one parcel. The same grant as lodging one: neither moves a status,
        // so neither asks for a status permission.
        Route::post('carrier/parcels', [CarrierController::class, 'storeShared'])
            ->middleware('can:carrier.manage')->name('carrier.parcels.store');

        Route::post('carrier/orders/{order}/cancel-shipment', [CarrierController::class, 'cancelShipment'])
            ->middleware('can:carrier.manage')->name('carrier.cancel-shipment');

        Route::post('carrier/orders/{order}/resend', [CarrierController::class, 'resend'])
            ->middleware('can:carrier.manage')->name('carrier.resend');

        // Two ways to get an order free again, and which one you want depends on whether the
        // parcel still exists at their end.
        Route::post('carrier/orders/{order}/delete-shipment', [CarrierController::class, 'deleteShipment'])
            ->middleware('can:carrier.manage')->name('carrier.delete-shipment');

        Route::post('carrier/orders/{order}/unlink', [CarrierController::class, 'unlink'])
            ->middleware('can:carrier.manage')->name('carrier.unlink');

        Route::post('carrier/parcels/{parcel}/resolve-conflict', [CarrierController::class, 'resolveConflict'])
            ->middleware('can:carrier.manage')->name('carrier.resolve-conflict');

        // Sends the order's money to Nawris again, for a parcel whose last edit they refused.
        Route::post('carrier/orders/{order}/sync-money', [CarrierController::class, 'syncMoney'])
            ->middleware('can:carrier.manage')->name('carrier.sync-money');

        // Keeping our cities and regions in step with Nawris's governments and areas. Reading is
        // `carrier.view`; starting a run and deciding what it raised change which Nawris area one
        // of ours points at, so they are `cities.manage`.
        Route::get('carrier/geography/runs', [NawrisGeographyController::class, 'runs'])
            ->middleware('can:carrier.view')->name('carrier.geography.runs');

        Route::get('carrier/geography/runs/{run}', [NawrisGeographyController::class, 'showRun'])
            ->middleware('can:carrier.view')->name('carrier.geography.runs.show');

        Route::post('carrier/geography/sync', [NawrisGeographyController::class, 'sync'])
            ->middleware('can:cities.manage')->name('carrier.geography.sync');

        Route::get('carrier/geography/changes', [NawrisGeographyController::class, 'changes'])
            ->middleware('can:carrier.view')->name('carrier.geography.changes');

        Route::get('carrier/geography/changes/{change}/orders', [NawrisGeographyController::class, 'changeOrders'])
            ->middleware('can:carrier.view')->name('carrier.geography.changes.orders');

        Route::post('carrier/geography/changes/{change}/approve', [NawrisGeographyController::class, 'approve'])
            ->middleware('can:cities.manage')->name('carrier.geography.changes.approve');

        Route::post('carrier/geography/changes/{change}/reject', [NawrisGeographyController::class, 'reject'])
            ->middleware('can:cities.manage')->name('carrier.geography.changes.reject');

        Route::post('carrier/geography/cities/{city}/reject-new-areas', [NawrisGeographyController::class, 'rejectNewAreas'])
            ->middleware('can:cities.manage')->name('carrier.geography.cities.reject-new-areas');

        // ── an order's money ────────────────────────────────────────────────────────────
        // A ledger, not a balance. There is deliberately no PUT and no DELETE: an entry is
        // written once, and a mistake is undone by writing a second entry beside it — which is
        // the whole answer to "financial entries must be reversible". The stock ledger below
        // is built the same way for the same reason.
        //
        // Reading is its own permission rather than riding on `orders.view`: the person
        // printing the bags sees the order and has no business with what the customer paid.
        // And **money going out has its own permission again** — taking a deposit is a
        // receptionist's daily work, while putting a hand back into the drawer, whether as a
        // refund or as a cancelled entry, belongs to whoever answers for it.
        // Reading, and reading alone, reaches into the archive: «كم قبضنا على هذه الطلبية» is
        // still a fair question about an order somebody deleted, and the answer is in the ledger
        // either way. The write-side routes below keep the ordinary binding and stay 404 on a
        // deleted order — no money is taken against a row that is not in the list.
        Route::get('orders/{order}/payments', [OrderPaymentController::class, 'index'])
            ->withTrashed()
            ->middleware(['can:orders.payments.view', ArchivedOrdersNeedTheArchiveGrant::class])
            ->name('orders.payments.index');

        Route::post('orders/{order}/payments', [OrderPaymentController::class, 'store'])
            ->middleware('can:orders.payments.record')->name('orders.payments.store');

        // Declared *before* the `{payment}` route below: implicit binding would otherwise try to
        // resolve the word "refunds" as a payment id and 404 — the same trap `orders/summary`
        // sits in front of.
        Route::post('orders/{order}/payments/refunds', [OrderPaymentController::class, 'refund'])
            ->middleware('can:orders.payments.reverse')->name('orders.payments.refund');

        // «الدفع من المحفظة» — behind the grant that takes any payment: the wallet guards its own
        // balance. Docs/payments/CUSTOMER-WALLET.md.
        Route::post('orders/{order}/payments/from-wallet', [OrderPaymentController::class, 'fromWallet'])
            ->middleware('can:orders.payments.record')->name('orders.payments.from-wallet');

        // In front of `{payment}` for the same reason "refunds" is. **And behind its own
        // permission rather than `payments.reverse`:** a refund hands back money the business
        // is holding, while this decides that money it is owed will never arrive — the only
        // entry of the four that turns a shortfall into a loss.
        Route::post('orders/{order}/payments/write-offs', [OrderPaymentController::class, 'writeOff'])
            ->middleware('can:orders.payments.write_off')->name('orders.payments.write-off');

        // scopeBindings(): another order's payment id is a 404 by construction rather than by a
        // check somebody has to remember — the same shape orders.designs already uses.
        Route::post('orders/{order}/payments/{payment}/reverse', [OrderPaymentController::class, 'reverse'])
            ->scopeBindings()
            ->middleware('can:orders.payments.reverse')->name('orders.payments.reverse');

        // «مراجعة الدفعات» — a check on each payment and refund, and the queue of
        // those still waiting. Gates nothing; see Docs/payments/PAYMENT-REVIEW-AND-OVERPAY.md.
        Route::patch('orders/{order}/payments/{payment}/review', [OrderPaymentReviewController::class, 'update'])
            ->scopeBindings()
            ->middleware('can:orders.payments.review')->name('orders.payments.review');
        Route::get('order-payments/review-queue', [OrderPaymentReviewController::class, 'queue'])
            ->middleware('can:orders.payments.review')->name('order-payments.review-queue');

        // خياراتُ الفلتر في «مراجعة وتسوية الدفعات». الصلاحيةُ في الطلب لا هنا: تكفي إحدى اثنتين، و`can:`
        // لا يقبل إلا واحدة.
        Route::get('order-payments/filter-options', [OrderPaymentFilterController::class, 'options'])
            ->name('order-payments.filter-options');

        // «تسوية دفعة» — a payment's money to the account it reached, before the order is settled,
        // and back. See TREASURY-DESIGN §٢٣.
        Route::get('order-payments/settlement-queue', [OrderPaymentSettlementController::class, 'queue'])
            ->middleware('can:orders.payments.settle')->name('order-payments.settlement-queue');
        Route::get('order-payments/settlement-accounts', [OrderPaymentSettlementController::class, 'accounts'])
            ->middleware('can:orders.payments.settle')->name('order-payments.settlement-accounts');
        Route::post('order-payments/settle', [OrderPaymentSettlementController::class, 'settle'])
            ->middleware('can:orders.payments.settle')->name('order-payments.settle');
        Route::post('orders/{order}/payments/{payment}/unsettle', [OrderPaymentSettlementController::class, 'unsettle'])
            ->scopeBindings()
            ->middleware('can:orders.payments.settle')->name('orders.payments.unsettle');

        // ── manufacturing cost rates ────────────────────────────────────────────────────
        // What a unit of production standard-costs at — applied automatically when an order
        // enters printing, never typed per job. Reading is separate from managing for the same
        // reason purchase_orders.* splits paperwork from the ledger it feeds.
        Route::apiResource('manufacturing-cost-rates', ManufacturingCostRateController::class)
            ->only(['index', 'show'])
            ->middleware('can:manufacturing_cost_rates.view')
            ->parameters(['manufacturing-cost-rates' => 'manufacturing_cost_rate']);

        Route::apiResource('manufacturing-cost-rates', ManufacturingCostRateController::class)
            ->only(['store', 'update', 'destroy'])
            ->middleware('can:manufacturing_cost_rates.manage')
            ->parameters(['manufacturing-cost-rates' => 'manufacturing_cost_rate']);

        Route::patch('manufacturing-cost-rates/{manufacturing_cost_rate}/activation', [ManufacturingCostRateController::class, 'setActivation'])
            ->middleware('can:manufacturing_cost_rates.manage')->name('manufacturing-cost-rates.activation');

        // ── delivery map ────────────────────────────────────────────────────────────────
        // Reading is its own permission because anyone taking an order needs the city and
        // region lists to fill it in; curating that map is a separate, rarer job.
        //
        // Unlike customers and products, a city *is* deletable: it is reference data the
        // business curates, not a record history points back at. That will want revisiting
        // when Orders lands — see DeliveryService::deleteCity().
        Route::apiResource('cities', CityController::class)
            ->only(['index', 'show'])
            ->middleware('can:cities.view');

        Route::apiResource('cities', CityController::class)
            ->only(['store', 'update', 'destroy'])
            ->middleware('can:cities.manage');

        // Who carries the parcels. Its own permission pair: the person who agrees rates with
        // a carrier is not the person who maintains the list of neighbourhoods.
        Route::apiResource('shipping-companies', ShippingCompanyController::class)
            ->only(['index', 'show'])
            ->middleware('can:shipping_companies.view');

        Route::apiResource('shipping-companies', ShippingCompanyController::class)
            ->only(['store', 'update', 'destroy'])
            ->middleware('can:shipping_companies.manage');

        // Nested and scoped: a region has no life outside its city, so {region} resolves
        // *within* {city} and another city's region id is a 404 by construction.
        Route::apiResource('cities.regions', RegionController::class)
            ->only(['index', 'show'])
            ->middleware('can:cities.view')
            ->scoped();

        Route::apiResource('cities.regions', RegionController::class)
            ->only(['store', 'update', 'destroy'])
            ->middleware('can:cities.manage')
            ->scoped();

        // ── vendors ─────────────────────────────────────────────────────────────────────
        // Its own permission pair, split from inventory.* for the same reason customers.* is
        // split from products.*: agreeing terms with a supplier is a different job from
        // receiving what they sent. No destroy route — a vendor is deactivated, never deleted,
        // so every shipment already on record keeps pointing at a real row.
        Route::apiResource('vendors', VendorController::class)
            ->only(['index', 'show'])
            ->middleware('can:vendors.view');

        Route::apiResource('vendors', VendorController::class)
            ->only(['store', 'update'])
            ->middleware('can:vendors.manage');

        Route::patch('vendors/{vendor}/activation', [VendorController::class, 'setActivation'])
            ->middleware('can:vendors.manage')->name('vendors.activation');

        // A supplier's notes — «لا يسلّم قبل الظهر», «المندوب الجديد اسمه سالم».
        //
        // The whole set sits behind `vendors.view`, writes included, exactly as the customer's
        // notes sit behind `customers.view`: a note is a working tool, not a privilege. Who may
        // change *this* note is a per-row question — its author, or somebody holding
        // `comments.moderate` — so it is answered in the controller rather than by a middleware
        // that can only see the route.
        Route::apiResource('vendors.comments', VendorCommentController::class)
            ->only(['index', 'store', 'update', 'destroy'])
            ->middleware('can:vendors.view')
            ->scoped();

        // ── purchase orders ─────────────────────────────────────────────────────────────
        // Stock ordered ahead of it arriving: new → arrived → completed, with cancelled
        // reachable from either open status. Drafting, editing, sending and cancelling sit
        // behind their own pair, the same split vendors.* draws from inventory.* above — but
        // receiving a shipment against one is guarded by inventory.manage instead, declared
        // beside the resource routes below rather than here, because posting a shipment is
        // squarely part of that area regardless of which door it came in through. See
        // PurchaseOrderController's own docblock.
        //
        // Declared before the resource, so «summary» is read as the word it is: after it,
        // implicit binding would try to resolve it as a purchase order id and 404 — the same
        // trap `orders/summary` above carries a comment about.
        Route::get('purchase-orders/summary', [PurchaseOrderController::class, 'statusCounts'])
            ->middleware('can:purchase_orders.view')->name('purchase-orders.summary');

        Route::apiResource('purchase-orders', PurchaseOrderController::class)
            ->only(['index', 'show'])
            ->middleware('can:purchase_orders.view');

        Route::apiResource('purchase-orders', PurchaseOrderController::class)
            ->only(['store', 'update'])
            ->middleware('can:purchase_orders.manage');

        Route::patch('purchase-orders/{purchase_order}/status', [PurchaseOrderController::class, 'changeStatus'])
            ->middleware('can:purchase_orders.manage')->name('purchase-orders.status');

        Route::post('purchase-orders/{purchase_order}/arrivals', [PurchaseOrderController::class, 'receiveArrival'])
            ->middleware('can:inventory.manage')->name('purchase-orders.arrivals');

        // Undoing that receipt sits behind the same guard that posted it — it is the same job on
        // the same document, and somebody who may put stock on a shelf by mistake must be able to
        // take it back off. `purchase_orders.reverse_receipt_any_time` is *not* checked here:
        // it does not open the door, it only waives the 24-hour window once inside, and the
        // controller reads it off the caller for exactly that.
        Route::post('purchase-orders/{purchase_order}/receipt-reversal', [PurchaseOrderController::class, 'reverseReceipt'])
            ->middleware('can:inventory.manage')->name('purchase-orders.receipt-reversal');

        // Money coming back on a cost paid outside the vendor's bill, cancelled orders included —
        // PURCHASE-ORDER-ARRIVAL-COSTS.md §7. Scoped, so a cost or refund of another order is a 404.
        // Both grants: the answer is the whole order, which `treasury.reverse` alone may not read.
        Route::post('purchase-orders/{purchase_order}/additional-costs/{additional_cost}/refunds', [PurchaseOrderCostRefundController::class, 'store'])
            ->scopeBindings()
            ->middleware(['can:treasury.reverse', 'can:purchase_orders.view'])
            ->name('purchase-orders.additional-costs.refunds.store');
        Route::post('purchase-orders/{purchase_order}/additional-costs/{additional_cost}/refunds/{refund}/reversal', [PurchaseOrderCostRefundController::class, 'reverse'])
            ->scopeBindings()
            ->middleware(['can:treasury.reverse', 'can:purchase_orders.view'])
            ->name('purchase-orders.additional-costs.refunds.reversal');

        // Returning received goods to the vendor — PURCHASE-ORDER-RETURNS.md §10. What may go back, and at what price.
        Route::get('purchase-orders/{purchase_order}/returnables', [PurchaseOrderReturnController::class, 'returnables'])
            ->middleware(['can:purchase_orders.return', 'can:purchase_orders.view'])->name('purchase-orders.returnables');
        Route::post('purchase-orders/{purchase_order}/returns', [PurchaseOrderReturnController::class, 'store'])
            ->middleware(['can:purchase_orders.return', 'can:purchase_orders.view'])->name('purchase-orders.returns.store');
        // Scoped, so a return of another order is a 404.
        Route::post('purchase-orders/{purchase_order}/returns/{return}/reversal', [PurchaseOrderReturnController::class, 'reverse'])
            ->scopeBindings()
            ->middleware(['can:purchase_orders.return', 'can:purchase_orders.view'])->name('purchase-orders.returns.reversal');

        // ── دفعات الموردين — TREASURY-DESIGN §٨ ────────────────────────────────────────────
        // Money out to a vendor, from a drawer that must hold it. Its own trio of grants: seeing
        // what was paid, paying, and undoing a payment entered in error.
        Route::get('vendors/{vendor}/payments', [VendorPaymentController::class, 'index'])
            ->middleware('can:vendors.payments.view')->name('vendors.payments.index');
        Route::post('vendors/{vendor}/payments', [VendorPaymentController::class, 'store'])
            ->middleware('can:vendors.payments.record')->name('vendors.payments.store');
        Route::post('vendors/{vendor}/payments/{payment}/reverse', [VendorPaymentController::class, 'reverse'])
            ->middleware('can:vendors.payments.reverse')->name('vendors.payments.reverse');
        Route::get('purchase-orders/{purchaseOrder}/payments', [VendorPaymentController::class, 'forPurchaseOrder'])
            ->middleware('can:vendors.payments.view')->name('purchase-orders.payments');
        // «يُحسب عليه دين للمورد» — an order from before the treasury, still owed (§٢٠). It changes
        // what the vendor is owed, so it takes the grant that records what is paid them.
        Route::post('purchase-orders/{purchaseOrder}/count-as-debt', [VendorPaymentController::class, 'countAsDebt'])
            ->middleware('can:vendors.payments.record')->name('purchase-orders.count-as-debt');

        // ── inventory ───────────────────────────────────────────────────────────────────
        // One pair of permissions covers warehouses, balances and the ledger. Splitting them
        // would produce guards that cannot usefully be granted alone: whoever may transfer
        // stock between two warehouses is administering both of them.
        Route::apiResource('warehouses', WarehouseController::class)
            ->only(['index', 'show'])
            ->middleware('can:inventory.view');

        Route::apiResource('warehouses', WarehouseController::class)
            ->only(['store', 'update', 'destroy'])
            ->middleware('can:inventory.manage');

        // The materials those shelves are sizes of. Declared before `stock-items` for no reason
        // other than reading order — a group is the thing you create first.
        //
        // A group holds nothing; it is what lets a product name its material once and have every
        // one of its sizes filed automatically. Same permission pair as everything else here.
        Route::apiResource('stock-item-groups', StockItemGroupController::class)
            ->only(['index', 'show'])
            ->middleware('can:inventory.view');

        Route::apiResource('stock-item-groups', StockItemGroupController::class)
            ->only(['store', 'update', 'destroy'])
            ->middleware('can:inventory.manage');

        // What the warehouses actually hold. Under the same pair of permissions as the shelves
        // themselves, not `products.manage`: a stock item is what a pile *is*, and many product
        // sizes across different products point at one — so it belongs to whoever administers
        // stock, not to whoever edits the catalogue.
        Route::apiResource('stock-items', StockItemController::class)
            ->only(['index', 'show'])
            ->middleware('can:inventory.view');

        Route::apiResource('stock-items', StockItemController::class)
            ->only(['store', 'update', 'destroy'])
            ->middleware('can:inventory.manage');

        // Its own endpoint rather than a field on the update: changing a shelf's unit restamps
        // every balance and cost layer snapshotted against it, in one transaction under the same
        // locks a movement takes. Replaces the old `products/{product}/stock-unit` — a question
        // that belonged to the pile, asked of a product that only shares it.
        Route::patch('stock-items/{stock_item}/unit', [StockItemController::class, 'setUnit'])
            ->middleware('can:inventory.manage')->name('stock-items.unit');

        // Which product sizes draw on this pile, said from the pile's side. `inventory.manage`
        // and not `products.manage`: what is being decided is what a material feeds, and the
        // person who administers the shelves is the one who knows. The product body is untouched
        // — pointing four sizes at one pile used to mean saving three products, each rewriting
        // prices and images the person had no business in.
        //
        // PUT, because the list replaces: it is the whole set every time, `[]` included.
        Route::put('stock-items/{stock_item}/variants', [StockItemController::class, 'setVariants'])
            ->middleware('can:inventory.manage')->name('stock-items.variants');

        // A balance line has no life outside its warehouse, so `scoped()` resolves {stock}
        // *within* {warehouse} — another warehouse's line id is a 404 by construction, the
        // same shape products.images and cities.regions already use.
        //
        // Read-only apart from the alert threshold, and that is the point of the whole context:
        // a quantity is never written by a request. It moves because a movement below explains
        // it, in the same transaction. There is deliberately no PUT on a stock line.
        Route::get('warehouses/{warehouse}/stocks', [WarehouseStockController::class, 'index'])
            ->middleware('can:inventory.view')->name('warehouses.stocks.index');

        // Declared before the `{stock}` route below so that «summary» is read as the word it is
        // rather than as an id somebody could have called a shelf.
        Route::get('warehouses/{warehouse}/stocks/summary', [WarehouseStockController::class, 'summary'])
            ->middleware('can:inventory.view')->name('warehouses.stocks.summary');

        Route::patch('warehouses/{warehouse}/stocks/{stock}/threshold', [WarehouseStockController::class, 'setThreshold'])
            ->scopeBindings()
            ->middleware('can:inventory.manage')->name('warehouses.stocks.threshold');

        // «بانتظار التسليم» on one line, opened — INSTANT-ORDERS-PLAN.md §4.
        Route::get('warehouses/{warehouse}/stocks/{stock}/awaiting-handover', [WarehouseStockController::class, 'awaitingHandover'])
            ->scopeBindings()
            ->middleware('can:inventory.view')->name('warehouses.stocks.awaiting-handover');

        // The ledger. One feed to read, four ways to write to it — an arrival has no source, a
        // fulfillment has no destination, an adjustment has a direction instead of either, so
        // each is its own endpoint with its own body rather than one route carrying a type
        // discriminator and four optional fields.
        Route::get('stock-movements', [StockMovementController::class, 'index'])
            ->middleware('can:inventory.view')->name('stock-movements.index');

        Route::prefix('stock-movements')->name('stock-movements.')
            ->middleware('can:inventory.manage')
            ->group(function (): void {
                Route::post('arrivals', [StockMovementController::class, 'arrivals'])->name('arrivals');
                Route::post('transfers', [StockMovementController::class, 'transfers'])->name('transfers');
                Route::post('fulfillments', [StockMovementController::class, 'fulfillments'])->name('fulfillments');
                Route::post('adjustments', [StockMovementController::class, 'adjustments'])->name('adjustments');
            });

        // ── investors ───────────────────────────────────────────────────────────────────
        //
        // The people whose money finances the stock, the deals it finances, and the wallet each
        // one's money sits in. Reading and administering are the usual pair; the money verbs are
        // split off because recording a deposit, paying somebody out and undoing either are
        // different levels of trust — the same split `orders.payments.*` draws.
        //
        // **`investor-portal` is the investor's own door and carries no id at all.** There are no
        // policies in this application, so «he sees his own rows» is enforced by there being
        // nothing to tamper with: the account is resolved from his own user link.
        Route::get('investors', [InvestorController::class, 'index'])
            ->middleware('can:investors.view')->name('investors.index');

        Route::post('investors', [InvestorController::class, 'store'])
            ->middleware('can:investors.manage')->name('investors.store');

        Route::get('investors/{investor}', [InvestorController::class, 'show'])
            ->middleware('can:investors.view')->name('investors.show');

        Route::put('investors/{investor}', [InvestorController::class, 'update'])
            ->middleware('can:investors.manage')->name('investors.update');

        Route::patch('investors/{investor}/activation', [InvestorController::class, 'activation'])
            ->middleware('can:investors.manage')->name('investors.activation');

        Route::patch('investors/{investor}/auto-reinvest', [InvestorController::class, 'autoReinvest'])
            ->middleware('can:investors.manage')->name('investors.auto-reinvest');

        Route::get('investors/{investor}/statement', [InvestorController::class, 'statement'])
            ->middleware('can:investors.view')->name('investors.statement');

        Route::get('investors/{investor}/profit-sources', [InvestorController::class, 'profitSources'])
            ->middleware('can:investors.view')->name('investors.profit-sources');

        Route::post('investors/{investor}/wallet', [InvestorController::class, 'storeWalletEntry'])
            ->middleware('can:investors.money.record')->name('investors.wallet.store');

        Route::get('investor-deals', [InvestorDealController::class, 'index'])
            ->middleware('can:investors.view')->name('investor-deals.index');

        Route::get('investor-deals/{deal}', [InvestorDealController::class, 'show'])
            ->middleware('can:investors.view')->name('investor-deals.show');

        Route::get('investor-deals/{deal}/orders', [InvestorDealController::class, 'orders'])
            ->middleware('can:investors.view')->name('investor-deals.orders.index');

        // **The same question from the order's end** — «هذه الطلبية، من أخذ منها وكم». Behind
        // `investors.view` rather than `orders.view`: it is a statement about somebody's money,
        // and the clerk who books orders has no business reading it.
        Route::get('orders/{order}/investor-shares', [InvestorDealController::class, 'investorShares'])
            ->middleware('can:investors.view')->name('orders.investor-shares.index');

        Route::post('investor-deals/{deal}/close', [InvestorDealController::class, 'close'])
            ->middleware('can:investors.manage')->name('investor-deals.close');

        // The only way a deal is born — on the order it is about. There is no deal form: a deal is
        // one order's paperwork, and the fraction of the goods its partners own is derived from
        // that order's cost, which a deal built by hand would not have. Guarded by
        // `investors.manage` rather than by `purchase_orders.manage`: it creates a deal and moves
        // investors' money, and the buyer who raises an order is not who decides that.
        Route::post('purchase-orders/{purchaseOrder}/investor-funding', [InvestorDealController::class, 'fundPurchaseOrder'])
            ->middleware('can:investors.manage')->name('purchase-orders.investor-funding.store');

        Route::post('investor-deals/{deal}/expenses', [InvestorDealController::class, 'storeExpense'])
            ->middleware('can:investor_deals.expenses.record')->name('investor-deals.expenses.store');

        // عكسُ مصروفٍ أُدخل خطأً يحرّك مالَ المستثمرين والخزينة معاً، فصلاحيتُه صلاحيةُ عكس مالهم.
        Route::post(
            'investor-deals/{deal}/expenses/{expense}/reverse',
            [InvestorDealController::class, 'reverseExpense'],
        )->whereNumber('expense')
            ->middleware('can:investors.money.reverse')->name('investor-deals.expenses.reverse');

        // ── الصندوق الاستثماري ──────────────────────────────────────────────────────────
        //
        // `investment` لا `investor-deals`: الصفقةُ صارت دفعةَ شراءٍ داخلية، والذي يُقرأ ويُدار
        // هو الصندوقُ وفتراتُه.
        Route::get('investment/fund', [InvestmentFundController::class, 'show'])
            ->middleware('can:investors.view')->name('investment.fund.show');

        // **ما وراء كلّ بندٍ في اللوحة** — طلبُ المالك 2026-09-24: النقدُ يُفتح على سجلّه،
        // والبضاعةُ على موادّها وطلبياتها، والأرباحُ المستحقّة على ما صنعها. قراءةٌ كلُّها،
        // فصلاحيتُها صلاحيةُ اللوحة نفسِها.
        Route::get('investment/fund/cash', [FundBreakdownController::class, 'cash'])
            ->middleware('can:investors.view')->name('investment.fund.cash');
        Route::get('investment/fund/on-order', [FundBreakdownController::class, 'onOrder'])
            ->middleware('can:investors.view')->name('investment.fund.on-order');
        Route::get('investment/fund/shelf', [FundBreakdownController::class, 'shelf'])
            ->middleware('can:investors.view')->name('investment.fund.shelf');
        Route::get('investment/fund/in-flight', [FundBreakdownController::class, 'inFlight'])
            ->middleware('can:investors.view')->name('investment.fund.in-flight');
        Route::get('investment/fund/receivables', [FundBreakdownController::class, 'receivables'])
            ->middleware('can:investors.view')->name('investment.fund.receivables');
        Route::get('investment/fund/profit-owed', [FundBreakdownController::class, 'profitOwed'])
            ->middleware('can:investors.view')->name('investment.fund.profit-owed');

        // **بـ`investors.manage` لا بصلاحيةٍ جديدة.** فتحُ فترةٍ يقرّر بأيّ نسبٍ يُقسَّم ربحُ
        // شهرٍ كامل، وهي السلطةُ نفسها التي تحرّك مال المستثمرين — وصلاحيةٌ جديدة تعني مرآةً في
        // التطبيق واختباراً تعاقدياً يسقط، مقابل تمييزٍ لا يطلبه أحد.
        Route::post('investment/periods', [InvestmentFundController::class, 'openPeriod'])
            ->middleware('can:investors.manage')->name('investment.periods.store');

        // الإقفالُ هو الباب الوحيد الذي يصير به الربحُ قابلاً للسحب، فصلاحيتُه صلاحيةُ المال.
        Route::post('investment/periods/close', [InvestmentFundController::class, 'closePeriod'])
            ->middleware('can:investors.manage')->name('investment.periods.close');

        Route::get('investment/periods', [InvestmentFundController::class, 'periods'])
            ->middleware('can:investors.view')->name('investment.periods.index');

        // **أمامَ `{period}` لأن «close» ليست رقماً.** الفخُّ نفسُه الذي يحرس
        // `orders/{order}/payments/refunds`: مسارٌ بمتغيّرٍ أوّلاً يبتلع الكلمةَ الثابتة ويردّ
        // 404. و`whereNumber` تسدّه من الجهة الثانية.
        Route::get('investment/periods/{period}/orders', [InvestmentFundController::class, 'periodOrders'])
            ->whereNumber('period')
            ->middleware('can:investors.view')->name('investment.periods.orders');

        Route::get('investment/periods/{period}/expenses', [InvestmentFundController::class, 'periodExpenses'])
            ->whereNumber('period')
            ->middleware('can:investors.view')->name('investment.periods.expenses');

        // **بـ`investors.money.record` لا بـ`investors.manage`.** هذه حركاتُ مالٍ تُسجَّل عند
        // الكاشير، وهي الصلاحيةُ نفسُها التي تحرس دفترَ المحفظة اليوم — بينما `manage` تقرّر
        // شروطَ الصندوق نفسِه. وصلاحيةٌ جديدة تعني مرآةً في التطبيق واختباراً تعاقدياً يسقط.
        Route::post('investment/deposits', [InvestmentFundController::class, 'storeDeposit'])
            ->middleware('can:investors.money.record')->name('investment.deposits.store');

        Route::post('investment/withdrawals', [InvestmentFundController::class, 'storeWithdrawal'])
            ->middleware('can:investors.money.record')->name('investment.withdrawals.store');

        // «مصاريف الصندوق» — كلُّها بجانب فتراتها، قراءةٌ بصلاحية اللوحة نفسِها.
        Route::get('investment/expenses', [InvestmentFundController::class, 'expenses'])
            ->middleware('can:investors.view')->name('investment.expenses.index');

        // المصروفُ يأكل من ربح الشهر، فصلاحيتُه صلاحيةُ مصروف الصفقة نفسُها.
        Route::post('investment/expenses', [InvestmentFundController::class, 'storeExpense'])
            ->middleware('can:investor_deals.expenses.record')->name('investment.expenses.store');
        // حقلُ «طلب الشراء» في الورقة نفسها — بصلاحيتها.
        Route::get('investment/purchase-orders', [InvestmentFundController::class, 'purchaseOrders'])
            ->middleware('can:investor_deals.expenses.record')->name('investment.purchase-orders.index');

        Route::post(
            'investment/expenses/{expense}/reverse',
            [InvestmentFundController::class, 'reverseExpense'],
        )->whereNumber('expense')
            ->middleware('can:investors.money.reverse')->name('investment.expenses.reverse');

        // **الشريحة ٠ب**: `can_be_reversed` كان يُرسَل إلى التطبيق بلا مسارٍ خلفه — يظهر الزرُّ
        // ولا يفعل شيئاً. والإبطالُ يبطل الوحداتِ والخزينةَ معه، فصلاحيتُه صلاحيةُ من كتبه.
        Route::post('investors/{investor}/wallet/{entry}/reversal', [InvestorController::class, 'reverseWalletEntry'])
            ->whereNumber(['investor', 'entry'])
            ->middleware('can:investors.money.record')->name('investors.wallet.reversal');

        // شراءٌ بمال الصندوق: لا صفقةَ تُولد، ولا ممولين يُجمعون — الرفوفُ تُضاف والنقدُ يخرج.
        Route::post('purchase-orders/{purchase_order}/fund-purchase', [InvestmentFundController::class, 'purchase'])
            ->whereNumber('purchase_order')
            ->middleware('can:investors.manage')->name('purchase-orders.fund-purchase.store');

        Route::get('investor-portal/summary', [InvestorPortalController::class, 'summary'])
            ->middleware('can:investor_portal.view')->name('investor-portal.summary');

        Route::get('investor-portal/statement', [InvestorPortalController::class, 'statement'])
            ->middleware('can:investor_portal.view')->name('investor-portal.statement');

        /*
         * Notifications — this account's own mailbox.
         *
         * **Behind no permission, and there is no id for anybody else's mail.** Every account
         * has a mailbox, so there is nothing to grant; the scoping is done by removing the
         * surface, exactly as `investor-portal` above does. A foreign notification id answers
         * 404 rather than 403 — a 403 would confirm the id names something real.
         */
        Route::get('notifications', [NotificationController::class, 'index'])->name('notifications.index');

        Route::get('notifications/unread-count', [NotificationController::class, 'unreadCount'])
            ->name('notifications.unread-count');

        // Before `{notification}`, or the bare parameter swallows the literal segment behind it.
        Route::post('notifications/read-all', [NotificationController::class, 'markAllAsRead'])
            ->name('notifications.read-all');

        Route::post('notifications/devices', [NotificationController::class, 'registerDevice'])
            ->name('notifications.devices.store');

        Route::delete('notifications/devices', [NotificationController::class, 'releaseDevice'])
            ->name('notifications.devices.destroy');

        // **The one endpoint here that is guarded, and the only one in the whole API that can
        // put a message on every phone in the company.** Rate limited as well as permissioned:
        // the permission decides who may interrupt everybody, the throttle stops a
        // double-tapped send button doing it twice.
        Route::post('notifications/announcements', [NotificationController::class, 'sendAnnouncement'])
            ->middleware(['can:notifications.broadcast', 'throttle:6,1,announcements'])
            ->name('notifications.announcements.store');

        Route::post('notifications/{notification}/read', [NotificationController::class, 'markAsRead'])
            ->whereNumber('notification')->name('notifications.read');

        // The company's editable defaults.
        Route::get('settings', [CompanySettingController::class, 'show'])
            ->middleware('can:settings.view')->name('settings.show');

        Route::put('settings', [CompanySettingController::class, 'update'])
            ->middleware('can:settings.manage')->name('settings.update');

        // The wording of the customer messages staff copy — ready and return. Company settings,
        // so the same two grants as the row above.
        Route::get('settings/customer-messages', [CustomerMessageController::class, 'show'])
            ->middleware('can:settings.view')->name('settings.customer-messages.show');

        Route::put('settings/customer-messages', [CustomerMessageController::class, 'update'])
            ->middleware('can:settings.manage')->name('settings.customer-messages.update');

        // The cost layers behind those balances — the first thing in this API that could read
        // them. `PATCH .../cost` is the only write: it changes what a quantity of stock is
        // carried at without moving any stock, which is why it has a grant of its own rather
        // than riding on `inventory.manage`.
        Route::get('stock-batches', [StockBatchController::class, 'index'])
            ->middleware('can:inventory.view')->name('stock-batches.index');

        Route::patch('stock-batches/{stock_batch}/cost', [StockBatchController::class, 'revalue'])
            ->middleware('can:inventory.revalue')->name('stock-batches.revalue');

        // Stock arrivals: a vendor-linked document with one or more lines, sitting on top of the
        // ledger above rather than replacing it — each line still posts through
        // `InventoryService::recordMovement()`. No update or destroy route, the same rule
        // `stock-movements` follows: a posted arrival is never edited.
        Route::get('stock-arrivals', [StockArrivalController::class, 'index'])
            ->middleware('can:inventory.view')->name('stock-arrivals.index');

        Route::post('stock-arrivals', [StockArrivalController::class, 'store'])
            ->middleware('can:inventory.manage')->name('stock-arrivals.store');

        Route::get('stock-arrivals/{stock_arrival}', [StockArrivalController::class, 'show'])
            ->middleware('can:inventory.view')->name('stock-arrivals.show');

        // ── design tickets ──────────────────────────────────────────────────────────────
        // «تذاكر التصميم» — an employee asks for artwork, a designer takes it, versions go back
        // and forth, and an approval files the winner on the customer's account.
        //
        // **Seven grants, and the splits are deliberate** — see PermissionName. `view` is narrow
        // on its own: without `view_all` a reader sees only the tickets they raised, the ones
        // addressed to them, the ones they took, and the unclaimed pool. `assign` is separate
        // from `manage` because routing work is a different job from asking for it, the same
        // argument `shortages.assign` makes. `accept` and `submit` are the designer's two verbs.
        //
        // **`review` is never granted to the designer role — and that is only half the rule.**
        // An administrator holds every permission through `Gate::before`, so the domain refuses
        // a reviewer who is the uploader. See `DesignerCannotReviewOwnWork`.
        //
        // **No status route, and no destroy route.** Every status is written by the action that
        // earns it, and a ticket that should not have been raised is cancelled with a reason so
        // the record of the request survives.

        // **`summary` is declared before `{ticket}`**, or the router reads the word «summary»
        // as an id — the trap already documented at `shortages/summary`.
        Route::get('design-tickets/summary', [DesignTicketController::class, 'statusCounts'])
            ->middleware('can:design_tickets.view')->name('design-tickets.summary');

        Route::get('design-tickets', [DesignTicketController::class, 'index'])
            ->middleware('can:design_tickets.view')->name('design-tickets.index');

        Route::post('design-tickets', [DesignTicketController::class, 'store'])
            ->middleware('can:design_tickets.manage')->name('design-tickets.store');

        Route::get('design-tickets/{ticket}', [DesignTicketController::class, 'show'])
            ->middleware('can:design_tickets.view')->name('design-tickets.show');

        Route::put('design-tickets/{ticket}', [DesignTicketController::class, 'update'])
            ->middleware('can:design_tickets.manage')->name('design-tickets.update');

        Route::patch('design-tickets/{ticket}/designer', [DesignTicketController::class, 'assign'])
            ->middleware('can:design_tickets.assign')->name('design-tickets.designer');

        // «أجرة المصمم». Gated on `view` here because the ticket must be visible; who may write
        // the pay (`design_tickets.set_pay`) is answered by `DesignTicket::mayWritePay()`.
        Route::patch('design-tickets/{ticket}/pay', [DesignTicketController::class, 'setPay'])
            ->middleware('can:design_tickets.view')->name('design-tickets.pay');

        // «قبول الطلب». A POST to a noun rather than a PATCH on the ticket: what is created is
        // the acceptance — a fact with a person and a time — and exactly one may ever exist.
        Route::post('design-tickets/{ticket}/acceptance', [DesignTicketController::class, 'accept'])
            ->middleware('can:design_tickets.accept')->name('design-tickets.acceptance');

        // Behind `manage` rather than `review`: calling a request off is the asking side's
        // decision, and it is not a verdict on anybody's work.
        Route::post('design-tickets/{ticket}/cancellation', [DesignTicketController::class, 'cancel'])
            ->middleware('can:design_tickets.manage')->name('design-tickets.cancellation');

        // The employee's reference files. `scopeBindings()` on the delete, so another ticket's
        // file id is a 404 by construction — the shape `orders.designs` and `customers.designs`
        // already use.
        Route::post('design-tickets/{ticket}/attachments', [DesignTicketController::class, 'storeAttachment'])
            ->middleware('can:design_tickets.manage')->name('design-tickets.attachments.store');

        Route::delete(
            'design-tickets/{ticket}/attachments/{attachment}',
            [DesignTicketController::class, 'destroyAttachment'],
        )->middleware('can:design_tickets.manage')
            ->scopeBindings()
            ->name('design-tickets.attachments.destroy');

        // The designer's work. The same endpoint sends the first version and every revision — a
        // revision is a row, not a new ticket.
        Route::post('design-tickets/{ticket}/versions', [DesignTicketController::class, 'submitVersion'])
            ->middleware('can:design_tickets.submit')->name('design-tickets.versions.store');

        // The verdict. `scopeBindings()` again: a version belonging to another ticket is a 404.
        Route::post(
            'design-tickets/{ticket}/versions/{version}/review',
            [DesignTicketController::class, 'reviewVersion'],
        )->middleware('can:design_tickets.review')
            ->scopeBindings()
            ->name('design-tickets.versions.review');

        // «سحب النسخة» — مَن رفع ملفاً خطأً يسحبه قبل الحكم. `submit` لأنه نصفُ الرفع لا المراجعة.
        Route::post(
            'design-tickets/{ticket}/versions/{version}/withdrawal',
            [DesignTicketController::class, 'withdrawVersion'],
        )->middleware('can:design_tickets.submit')
            ->scopeBindings()
            ->name('design-tickets.versions.withdrawal');

        // «الرد داخل التذكرة». The whole set sits behind `design_tickets.view`, writes included,
        // and that is the same decision a customer's notes carry: a note is a working tool, not a
        // privilege, and anyone who may read the ticket may leave the next person a sentence on
        // it. Who may change *this* note is a per-row question answered in the controller.
        //
        // No `show`: the list carries every field, and a note is only ever met in a list.
        //
        // **قبل `apiResource`، وإلا ابتلع `{comment}` كلمةَ «read» الحرفيّة** — الفخُّ نفسه الذي
        // تحمل `notifications/read-all` تعليقاً عنه. وهي POST لا أثرٌ جانبيٌّ على GET القائمة:
        // طلبُ قراءةٍ يغيّر حالةً يُعاد إرساله عند كلِّ تحديثٍ للصفحة، ويُوثَّق في المواصفة على
        // أنه لا يغيّر شيئاً.
        Route::post(
            'design-tickets/{ticket}/comments/read',
            [DesignTicketCommentController::class, 'markThreadAsRead'],
        )->middleware('can:design_tickets.view')
            ->name('design-tickets.comments.read');

        Route::apiResource('design-tickets.comments', DesignTicketCommentController::class)
            ->only(['index', 'store', 'update', 'destroy'])
            ->parameters(['design-tickets' => 'ticket'])
            ->middleware('can:design_tickets.view')
            ->scoped();

        // ── محادثة التذكرة ─────────────────────────────────────────────────────────────────
        // على محرّك التذاكر الداخلية: نصٌّ وصورٌ وصوت — DESIGN-TICKET-CHAT. والملاحظاتُ أعلاه
        // باقيةٌ للنسخة القديمة من التطبيق، تقرؤها ولا تكتب. **وخلف الإذن نفسه**: مَن يرى التذكرة
        // يكتب فيها، والتضييقُ إلى التذكرة في المتحكّم. و`scopeBindings`: رسالةُ تذكرةٍ أخرى ٤٠٤.
        Route::middleware('can:design_tickets.view')
            ->prefix('design-tickets/{ticket}/messages')
            ->name('design-tickets.messages.')
            ->whereNumber('ticket')
            ->scopeBindings()
            ->group(function (): void {
                Route::get('/', [DesignTicketMessageController::class, 'index'])->name('index');
                Route::post('/', [DesignTicketMessageController::class, 'store'])->name('store');
                Route::post('read', [DesignTicketMessageController::class, 'read'])->name('read');
                Route::patch('{message}', [DesignTicketMessageController::class, 'update'])
                    ->whereNumber('message')->name('update');
                Route::delete('{message}', [DesignTicketMessageController::class, 'destroy'])
                    ->whereNumber('message')->name('destroy');
            });

        // ── shortages ───────────────────────────────────────────────────────────────────
        // What the shop is short of, written by hand or generated from an order line entering
        // «نواقص». Its own section rather than a corner of the order screen: a shortage outlives
        // the order that produced it, carries money spent chasing it, and belongs to a person
        // rather than to a status.
        //
        // **Five grants, and the splits are deliberate** — see PermissionName. Reading and
        // writing are the usual pair; assigning is separate because routing work is a different
        // job from doing it; and recording a purchase is separate from reversing one, the same
        // three-way split `orders.payments.*` makes.
        //
        // **`summary` is declared before `{shortage}`**, or the router reads the word «summary»
        // as an id and answers 404 — the trap `orders/archive` documents one screen over.
        Route::get('shortages/summary', [ShortageController::class, 'statusCounts'])
            ->middleware('can:shortages.view')->name('shortages.summary');

        Route::get('shortages', [ShortageController::class, 'index'])
            ->middleware('can:shortages.view')->name('shortages.index');

        Route::post('shortages', [ShortageController::class, 'store'])
            ->middleware('can:shortages.manage')->name('shortages.store');

        // **Every route that binds `{shortage}` carries the archive guard**, reading and writing
        // alike. These rows name an order and a customer, so without it this section would answer
        // for every order ever deleted — the hole `ArchivedOrdersNeedTheArchiveGrant` closes in
        // front of `logs.view`, reached from a new direction. See SHORTAGES-DESIGN §٥.
        //
        // The list above needs no guard because `ShortageListQuery` filters archived rows out in
        // SQL: a page that fetched them and then dropped them would paginate short, and a reader
        // would learn how many were hidden by counting.
        Route::get('shortages/{shortage}', [ShortageController::class, 'show'])
            ->middleware(['can:shortages.view', ArchivedOrderShortagesNeedTheArchiveGrant::class])
            ->name('shortages.show');

        Route::put('shortages/{shortage}', [ShortageController::class, 'update'])
            ->middleware(['can:shortages.manage', ArchivedOrderShortagesNeedTheArchiveGrant::class])
            ->name('shortages.update');

        Route::patch('shortages/{shortage}/status', [ShortageController::class, 'changeStatus'])
            ->middleware(['can:shortages.manage', ArchivedOrderShortagesNeedTheArchiveGrant::class])
            ->name('shortages.status');

        Route::patch('shortages/{shortage}/assignee', [ShortageController::class, 'assign'])
            ->middleware(['can:shortages.assign', ArchivedOrderShortagesNeedTheArchiveGrant::class])
            ->name('shortages.assignee');

        // No destroy route for a supply, and no update: the ledger is append-only and a mistake
        // is corrected by a reversal that names it — `order_payments` is the precedent.
        /*
         * «حدِّد الكمية من المخزن» — the weight nobody could know when the shortage was declared.
         *
         * **`shortages.manage` rather than an order grant**, though it writes to an order line:
         * what it sets is `shortage_warehouse_quantity`, which the invoice never reads. The
         * customer's figure is carried through untouched, so this is the chaser's job and not the
         * order clerk's — and it is on this screen because the person who first knows the weight
         * is the one about to record a purchase here.
         *
         * Archived orders are out of scope for the same reason every other shortage write is.
         */
        Route::patch('shortages/{shortage}/warehouse-quantity', [ShortageController::class, 'setWarehouseQuantity'])
            ->middleware(['can:shortages.manage', ArchivedOrderShortagesNeedTheArchiveGrant::class])
            ->name('shortages.warehouse-quantity');

        Route::post('shortages/{shortage}/supplies', [ShortageController::class, 'recordSupply'])
            ->middleware(['can:shortages.supplies.record', ArchivedOrderShortagesNeedTheArchiveGrant::class])
            ->name('shortages.supplies.store');

        // `scopeBindings()`: {supply} resolves *within* {shortage}, so another shortage's entry
        // is a 404 by construction rather than by a check somebody has to remember. The domain
        // refuses it too — belt and braces on a route that moves money.
        Route::post('shortages/{shortage}/supplies/{supply}/reversal', [ShortageController::class, 'reverseSupply'])
            ->middleware(['can:shortages.supplies.reverse', ArchivedOrderShortagesNeedTheArchiveGrant::class])
            ->scopeBindings()
            ->name('shortages.supplies.reversal');

        // ── الحسابات والكاش ─────────────────────────────────────────────────────────────
        // TREASURY-DESIGN §١٠. Reading an account is not behind middleware: `treasury.view` opens
        // every one, and a person reads the accounts in their own name without it — the rule is
        // asked in the controller, per account.
        Route::get('treasury/accounts', [TreasuryAccountController::class, 'index'])
            ->name('treasury.accounts.index');

        // Open to anybody signed in: it names accounts, not balances, and every payment form asks.
        Route::get('treasury/account-options', [TreasuryAccountController::class, 'options'])
            ->name('treasury.accounts.options');

        Route::get('treasury/accounts/{account}', [TreasuryAccountController::class, 'show'])
            ->name('treasury.accounts.show');

        Route::get('treasury/accounts/{account}/movements', [TreasuryAccountController::class, 'movements'])
            ->name('treasury.accounts.movements');

        Route::middleware('can:treasury.manage')->group(function (): void {
            Route::post('treasury/accounts', [TreasuryAccountController::class, 'store'])
                ->name('treasury.accounts.store');
            Route::put('treasury/accounts/{account}', [TreasuryAccountController::class, 'update'])
                ->name('treasury.accounts.update');
            // «ترتيب الحسابات» — TREASURY-DESIGN §٢٦.
            Route::put('treasury/account-order', [TreasuryAccountController::class, 'reorder'])
                ->name('treasury.accounts.reorder');

            Route::put('treasury/settings', [TreasurySettingsController::class, 'update'])
                ->name('treasury.settings.update');

            Route::post('treasury/expense-categories', [ExpenseCategoryController::class, 'store'])
                ->name('treasury.expense-categories.store');
            Route::put('treasury/expense-categories/{category}', [ExpenseCategoryController::class, 'update'])
                ->name('treasury.expense-categories.update');
        });

        // The expense form needs the list, and so does «إعدادات المالية» — so recording and
        // managing both read it. The controller asks which one the caller holds.
        Route::get('treasury/expense-categories', [ExpenseCategoryController::class, 'index'])
            ->name('treasury.expense-categories.index');

        // «إعدادات المالية». Read by anybody who sees the treasury, changed only by `treasury.manage`.
        Route::get('treasury/settings', [TreasurySettingsController::class, 'show'])
            ->middleware('can:treasury.view')
            ->name('treasury.settings.show');

        Route::middleware('can:treasury.view')->group(function (): void {
            Route::get('treasury/ownership', [TreasuryOverviewController::class, 'ownership'])
                ->name('treasury.ownership');
            Route::get('treasury/inventory-value', [TreasuryOverviewController::class, 'inventoryValue'])
                ->name('treasury.inventory-value');

            // «المصاريف» — every account's expenses on one page (§٢١).
            Route::get('treasury/expenses', [TreasuryExpenseController::class, 'index'])
                ->name('treasury.expenses.index');

            Route::get('treasury/operations', [TreasuryOperationController::class, 'index'])
                ->name('treasury.operations.index');
            Route::get('treasury/operations/{operation}', [TreasuryOperationController::class, 'show'])
                ->name('treasury.operations.show');
        });

        // Which grant a new operation needs depends on its type — opening, count or the rest — so
        // the request checks it; see StoreTreasuryOperationRequest.
        Route::post('treasury/operations', [TreasuryOperationController::class, 'store'])
            ->name('treasury.operations.store');

        Route::post('treasury/operations/{operation}/reverse', [TreasuryOperationController::class, 'reverse'])
            ->middleware('can:treasury.reverse')
            ->name('treasury.operations.reverse');

        // ── reports ─────────────────────────────────────────────────────────────────────
        // Revenue against cost of goods sold, over a period. Its own permission rather than a
        // ride on `orders.view`: this is the one screen that puts every order's money and every
        // order's cost side by side, which is a different sensitivity from either alone.
        Route::get('reports/profit-loss', [ProfitAndLossController::class, 'summary'])
            ->middleware('can:reports.pnl.view')->name('reports.profit-loss');
        Route::get('reports/profit-loss/discounts', [ProfitAndLossController::class, 'discounts'])
            ->middleware('can:reports.pnl.view')->name('reports.profit-loss.discounts');

        // حجم المبيعات وحركة الأكياس over a period. Its own permission rather than a ride on the
        // one above: this board puts no cost or margin on the screen, so the press and the
        // warehouse can be shown their own output without being shown what the shop earns on it.
        Route::get('reports/sales-statistics', [SalesStatisticsController::class, 'summary'])
            ->middleware('can:reports.sales.view')->name('reports.sales-statistics');

        // ── audit trail ─────────────────────────────────────────────────────────────────
        // Every record's history hangs off the record itself, so `{product}` resolves, 404s
        // and — where a resource is scoped — nests exactly as it does on the endpoint beside
        // it. One `/logs?subject_type=…&subject_id=…` endpoint would have had to reimplement
        // all of that, and would have got it wrong for one resource eventually.
        //
        // All of them are behind `logs.view` rather than the permission that guards the record.
        // Reading a history is a different decision from reading the record: it surfaces what
        // *everyone* has done, including people and prices the reader has no other way to see.
        // Someone who may edit products is not automatically someone who may audit their
        // colleagues.
        Route::middleware('can:logs.view')->group(function (): void {
            Route::get('logs', [ActivityLogController::class, 'index'])->name('logs.index');

            Route::get('users/{user}/logs', [UserController::class, 'logs'])->name('users.logs');
            Route::get('employee-wallet-entries/{entry}/logs', [EmployeeWalletController::class, 'logs'])
                ->name('employee-wallet-entries.logs');
            Route::get('employee-withdrawal-requests/{withdrawal}/logs', [EmployeeWithdrawalRequestController::class, 'logs'])
                ->name('employee-withdrawal-requests.logs');
            Route::get('roles/{role}/logs', [RoleController::class, 'logs'])->name('roles.logs');
            Route::get('customers/{customer}/logs', [CustomerController::class, 'logs'])->name('customers.logs');
            Route::get('customers/{customer}/comments/{comment}/logs', [CustomerCommentController::class, 'logs'])
                ->scopeBindings()->name('customers.comments.logs');
            Route::get('business-fields/{business_field}/logs', [BusinessFieldController::class, 'logs'])
                ->name('business-fields.logs');
            Route::get('products/{product}/logs', [ProductController::class, 'logs'])->name('products.logs');
            Route::get('product-categories/{product_category}/logs', [ProductCategoryController::class, 'logs'])
                ->name('product-categories.logs');
            Route::get('cities/{city}/logs', [CityController::class, 'logs'])->name('cities.logs');
            // The third and last route that reads into the archive — and the one that needed the
            // guard most: `logs.view` alone would otherwise open the history of every order ever
            // deleted, from a screen built to audit colleagues rather than to browse the archive.
            Route::get('orders/{order}/logs', [OrderController::class, 'logs'])
                ->withTrashed()
                ->middleware(ArchivedOrdersNeedTheArchiveGrant::class)
                ->name('orders.logs');
            Route::get('order-bundles/{orderBundle}/logs', [OrderBundleController::class, 'logs'])
                ->name('order-bundles.logs');
            Route::get('shipping-companies/{shippingCompany}/logs', [ShippingCompanyController::class, 'logs'])
                ->name('shipping-companies.logs');

            // The archive guard again, for the same reason it is on the order's own history: a
            // shortage's log names its order, so `logs.view` alone would read into the archive
            // through the one screen built to audit colleagues.
            Route::get('shortages/{shortage}/logs', [ShortageController::class, 'logs'])
                ->middleware(ArchivedOrderShortagesNeedTheArchiveGrant::class)
                ->name('shortages.logs');

            // A ticket's whole story: who raised it, who accepted, every message, every file,
            // every version and every change request. The controller narrows it a second time —
            // `logs.view` alone must not read a colleague's ticket, which is the same back door
            // the archive guard closes two routes up.
            Route::get('design-tickets/{ticket}/logs', [DesignTicketController::class, 'logs'])
                ->name('design-tickets.logs');

            // والتذكرةُ الداخلية بالشرط نفسه: يُضيّقها المتحكّم ثانيةً بالرؤية، فلا يقرأ `logs.view`
            // وحده محادثةً بين زميلين.
            Route::get('internal-tickets/{ticket}/logs', [InternalTicketController::class, 'logs'])
                ->whereNumber('ticket')->name('internal-tickets.logs');

            // The warehouse and the alert thresholds set on its shelves. Not the movements —
            // those are a ledger rather than a change log, and `/stock-movements?warehouse_id=`
            // is the reader built for them.
            Route::get('warehouses/{warehouse}/logs', [WarehouseController::class, 'logs'])->name('warehouses.logs');

            // The item and the alert thresholds set on its shelves, for the same reason and with
            // the same exclusion as the warehouse above — `/stock-movements?stock_item_id=` is
            // the reader built for its ledger.
            Route::get('stock-items/{stock_item}/logs', [StockItemController::class, 'logs'])
                ->name('stock-items.logs');

            // The material and every size of it — «من غيّر وحدة 25*35؟» is asked of the material.
            Route::get('stock-item-groups/{stock_item_group}/logs', [StockItemGroupController::class, 'logs'])
                ->name('stock-item-groups.logs');

            Route::get('vendors/{vendor}/logs', [VendorController::class, 'logs'])->name('vendors.logs');
            Route::get('vendors/{vendor}/comments/{comment}/logs', [VendorCommentController::class, 'logs'])
                ->scopeBindings()->name('vendors.comments.logs');

            Route::get('stock-arrivals/{stock_arrival}/logs', [StockArrivalController::class, 'logs'])
                ->name('stock-arrivals.logs');

            Route::get('purchase-orders/{purchase_order}/logs', [PurchaseOrderController::class, 'logs'])
                ->name('purchase-orders.logs');

            Route::get('treasury/accounts/{account}/logs', [TreasuryAccountController::class, 'logs'])
                ->name('treasury.accounts.logs');
            Route::get('treasury/operations/{operation}/logs', [TreasuryOperationController::class, 'logs'])
                ->name('treasury.operations.logs');
            Route::get('treasury/settings/logs', [TreasurySettingsController::class, 'logs'])
                ->name('treasury.settings.logs');
            Route::get(
                'treasury/expense-categories/{category}/logs',
                [ExpenseCategoryController::class, 'logs'],
            )->name('treasury.expense-categories.logs');

            // دفعةُ موردٍ آخر 404 — يُسأل عنها في المتحكّم، فلا علاقةَ من المورد إلى دفعاته.
            Route::get(
                'vendors/{vendor}/payments/{payment}/logs',
                [VendorPaymentController::class, 'logs'],
            )->name('vendors.payments.logs');

            Route::get('manufacturing-cost-rates/{manufacturing_cost_rate}/logs', [ManufacturingCostRateController::class, 'logs'])
                ->name('manufacturing-cost-rates.logs');

            // The investor and the deal themselves. Not the wallet and not the deal's figures —
            // those are ledgers rather than change logs, and `/investors/{investor}/statement`
            // and the deal's own reader are built for them.
            Route::get('investors/{investor}/logs', [InvestorController::class, 'logs'])->name('investors.logs');
            Route::get('investor-deals/{deal}/logs', [InvestorDealController::class, 'logs'])
                ->name('investor-deals.logs');
            // حصةُ مصروفٍ على البضاعة — Docs/investor-deals/FUND-EXPENSE-ON-GOODS.md.
            Route::get('investment/expense-charges/{charge}/logs', [InvestmentFundController::class, 'chargeLogs'])
                ->whereNumber('charge')
                ->name('investment.expense-charges.logs');

            // Scoped like the rest of the nested region routes: another city's region id is a
            // 404 here too, not a history leaked from the wrong place.
            Route::get('cities/{city}/regions/{region}/logs', [RegionController::class, 'logs'])
                ->scopeBindings()
                ->name('cities.regions.logs');
        });
    });
});
