<?php

use App\Application\Api\V1\Controllers\Client;
use App\Application\Api\V1\Controllers\Client\AuthController;
use App\Application\Api\V1\Controllers\Client\CatalogController;
use App\Application\Api\V1\Controllers\Client\DesignController;
use App\Application\Api\V1\Controllers\RealtimeAuthController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Customer API — v1
|--------------------------------------------------------------------------
| What the customer app reaches. A separate file from routes/api.php, and the
| separation is deliberate twice over.
|
| **A different guard, not a different permission.** Every route in api.php is
| authorised with `can:`, against a user who holds roles. A customer holds no
| roles and never will: what he reaches is his own rows, and the server decides
| that from his token. Mixing the two files would mean every reader checking
| which guard governs which line.
|
| **And no id in any path.** This application has no policy classes, so «he sees
| only his own records» cannot be written as a permission. It is enforced the way
| `investor-portal` enforces it — by there being nothing to tamper with. The
| customer is resolved from the token in every controller here. A route in this
| file that takes a customer id is a bug, not a shortcut.
|
| Routes here feed the same OpenAPI spec at /docs/api.json as api.php does.
*/

Route::prefix('v1/client')->name('client.')->group(function (): void {

    Route::prefix('auth')->name('auth.')->group(function (): void {
        // Throttled: unauthenticated, and worth brute-forcing. The same 6/minute the staff
        // endpoints carry — see routes/api.php.
        //
        // **Every limit in this file has its own counter** (the third argument): Laravel keys
        // `throttle:N,1` by the customer — or, signed out, the IP — and not by the route, so
        // without it the realtime sign-ins of one app start used up the twenty orders a minute,
        // and a family behind one IP shared its logins with its registrations.
        Route::post('register', [AuthController::class, 'register'])
            ->middleware('throttle:6,1,client-register')
            ->name('register');

        Route::post('login', [AuthController::class, 'login'])
            ->middleware('throttle:6,1,client-login')
            ->name('login');

        /*
         * `auth:customer`, never `auth:sanctum`. The two guards share a driver and a token
         * table; what separates them is the provider each names in config/auth.php, and that
         * is the whole of the wall between the two apps.
         */
        Route::middleware('auth:customer')->group(function (): void {
            Route::get('me', [AuthController::class, 'me'])->name('me');
            Route::post('logout', [AuthController::class, 'logout'])->name('logout');
            Route::post('logout-all', [AuthController::class, 'logoutAll'])->name('logout-all');
        });
    });

    Route::middleware('auth:customer')->group(function (): void {

        /*
         * ── my designs ──────────────────────────────────────────────────────────────────
         *
         * The customer's own artwork. `{design}` is the only id in this file, and it is not
         * route-model bound: `DesignController::ownedDesign()` resolves it through the
         * signed-in customer's relation, so another customer's design is a 404 rather than a
         * row a controller then has to remember to check. That is the same guarantee
         * `scoped()` gives the staff routes, arrived at the only way it can be here — there is
         * no parent segment to scope against.
         *
         * No `show`: the list carries every field, and a design is only ever met in a list —
         * the same call the staff routes make.
         */
        Route::get('designs', [DesignController::class, 'index'])->name('designs.index');
        Route::post('designs', [DesignController::class, 'store'])->name('designs.store');
        Route::patch('designs/{design}', [DesignController::class, 'update'])
            ->whereNumber('design')->name('designs.update');
        // «ألوان الطباعة» — names and swatches only, until our team writes the codes.
        Route::put('designs/{design}/colors', [DesignController::class, 'colors'])
            ->whereNumber('design')->name('designs.colors');
        Route::delete('designs/{design}', [DesignController::class, 'destroy'])
            ->whereNumber('design')->name('designs.destroy');

        /*
         * ── what is waiting ─────────────────────────────────────────────────────────────
         *
         * One call for every badge the app draws, asked on launch, on resume and when the home
         * screen is pulled down. Several tiles asking separately would be several round trips
         * on the connection where a round trip is the expensive part — see `BadgeController`.
         */
        Route::get('badges', [Client\BadgeController::class, 'index'])->name('badges.index');

        /*
         * ── the billboard ───────────────────────────────────────────────────────────────
         *
         * What the shop is showing on the home screen. The schedule is applied on the server —
         * a banner whose window has closed never leaves it — so this list is simply "what to
         * draw", in order.
         */
        Route::get('billboards', [Client\BillboardController::class, 'index'])
            ->name('billboards.index');

        /*
         * ── preview mockups ─────────────────────────────────────────────────────────────
         *
         * The products the design preview draws a customer's artwork on: active ones only, in
         * the order staff arranged them. Read-only.
         */
        Route::get('preview-mockups', [Client\PreviewMockupController::class, 'index'])
            ->name('preview-mockups.index');

        /*
         * ── the catalogue ───────────────────────────────────────────────────────────────
         *
         * Read-only, and no `can:` — a customer holds no permissions at all. What he may see is
         * decided by the client resources' field lists, and `is_active` is fixed in the
         * controller rather than read from the query string, so the retired half of the
         * catalogue has no way in.
         *
         * `{product}` *is* route-model bound here, unlike `{design}` above, and the difference
         * is ownership: the catalogue belongs to the shop and is the same for everybody, so
         * there is nothing to confine a lookup to. `CatalogController::liveOrFail()` adds the
         * one thing binding cannot express.
         *
         * The quote is a POST although it writes nothing: the quantity and the size belong in a
         * body, and a price that lands in a URL lands in logs and browser history.
         */
        Route::get('product-categories', [CatalogController::class, 'categories'])
            ->name('product-categories.index');

        Route::get('products', [CatalogController::class, 'index'])->name('products.index');
        Route::get('products/{product}', [CatalogController::class, 'show'])
            ->whereNumber('product')->name('products.show');
        Route::post('products/{product}/quote', [CatalogController::class, 'quote'])
            ->whereNumber('product')->name('products.quote');

        /*
         * ── where we deliver ────────────────────────────────────────────────────────────
         *
         * The destination picker. No `can:` and no filter — `RequestOrderRequest` requires a
         * `city_id`, so an app that cannot list the cities cannot place an order at all, and
         * what it may see is decided by `ClientCityResource`'s field list rather than by a
         * permission a customer does not hold.
         *
         * Never paged, and the regions arrive with their cities: a picker somebody scrolls off
         * the end of is a picker that says we do not deliver to their city.
         */
        Route::get('cities', [Client\DeliveryController::class, 'cities'])->name('cities.index');

        /*
         * ── my shops ────────────────────────────────────────────────────────────────────
         *
         * متاجر العميل، وعددها ما يشاء — ومنها تختار السلةُ وجهةَ الطلبية. `{shop}` لا يُربط
         * بنموذجه للسبب الذي لا يُربط لأجله `{design}`: `ShopController::ownedShop()` يبحث عنه في
         * متاجر صاحب التوكن، فمتجر غيره 404 لا صفٌّ يُفحص بعد جلبه.
         *
         * الإضافة مُقيَّدة المعدّل كالطلبية: كلُّ متجرٍ صفٌّ يبقى في سجلّ العميل.
         */
        Route::get('shops', [Client\ShopController::class, 'index'])->name('shops.index');
        Route::post('shops', [Client\ShopController::class, 'store'])
            ->middleware('throttle:20,1,shops-store')->name('shops.store');
        Route::put('shops/{shop}', [Client\ShopController::class, 'update'])
            ->whereNumber('shop')->name('shops.update');
        Route::delete('shops/{shop}', [Client\ShopController::class, 'destroy'])
            ->whereNumber('shop')->name('shops.destroy');

        /*
         * ── my social links ─────────────────────────────────────────────────────────────
         *
         * روابط التواصل للعميل، تُقرأ وتُحفظ مجموعةً واحدة من «حسابي». الحفظ مُقيَّد المعدّل كإضافة
         * المتجر: كلُّ حفظٍ قد يترك صفوفاً محذوفةً في سجلّ العميل.
         */
        Route::get('social-links', [Client\SocialLinkController::class, 'index'])->name('social-links.index');
        Route::put('social-links', [Client\SocialLinkController::class, 'update'])
            ->middleware('throttle:20,1,social-links-update')->name('social-links.update');

        // منتقي «مجال العمل» في نموذج المتجر: المعروضة وحدها، كما يراها الموظف.
        Route::get('business-fields', [Client\BusinessFieldController::class, 'index'])
            ->name('business-fields.index');

        /*
         * ── my orders ───────────────────────────────────────────────────────────────────
         *
         * `{order}` is not route-model bound, for the reason `{design}` is not: the lookup is
         * scoped to the signed-in customer inside `OrderService`, so another customer's order
         * never becomes an object. Binding would hand the controller the row and then rely on
         * somebody remembering to check whose it is.
         *
         * The workshop's nineteen statuses reach the app as eight stages — see
         * `CustomerOrderStage`. The `open` filter is asked in those stages and translated to
         * statuses in the controller.
         */
        Route::get('orders', [Client\OrderController::class, 'index'])->name('orders.index');

        // Throttled although it is authenticated: this is the one endpoint in the customer API
        // that creates work for the shop. **The throttle is not what stops a duplicate** — twenty
        // a minute lets a retry straight through. `client_token` is: the same key again returns
        // the first order.
        Route::post('orders', [Client\OrderController::class, 'store'])
            ->middleware('throttle:20,1,orders-store')->name('orders.store');

        // تسعير السلة قبل إرسالها — «التكلفة النهائية». POST ولا يكتب شيئاً، كتسعير المنتج: السطور
        // جسمٌ لا رابط. وثابتٌ لا يلتبس بـ`orders/{order}`، فذاك رقميٌّ وGET.
        Route::post('orders/quote', [Client\OrderController::class, 'quote'])
            ->name('orders.quote');

        Route::get('orders/{order}', [Client\OrderController::class, 'show'])
            ->whereNumber('order')->name('orders.show');

        // ملاحظات المراجعة والرفض. **لا مسار «قرأتها»**، كالدعم: فتحها هو ما يعلّمها مقروءة.
        Route::get('orders/{order}/notes', [Client\OrderController::class, 'notes'])
            ->whereNumber('order')->name('orders.notes');

        // عربون طلبيةٍ قُبلت بعد المراجعة — في المكتب أو من المحفظة (2026-10-19). مقيَّدٌ كالدفع.
        Route::post('orders/{order}/deposit', [Client\OrderController::class, 'chooseDeposit'])
            ->whereNumber('order')->middleware('throttle:20,1,order-deposit')->name('orders.deposit');

        // ── wallet ──────────────────────────────────────────────────────────────────────
        // «محفظتي» — Docs/payments/CUSTOMER-WALLET.md. Always the signed-in customer's own.
        // Paying is throttled like placing an order: a double tap on a slow line must not pay
        // twice — the second would meet a smaller debt, but it should not have to.
        Route::get('wallet', [Client\WalletController::class, 'show'])->name('wallet.show');
        Route::get('wallet/entries', [Client\WalletController::class, 'entries'])->name('wallet.entries');
        Route::post('orders/{order}/pay-from-wallet', [Client\WalletController::class, 'payOrder'])
            ->whereNumber('order')->middleware('throttle:20,1,wallet-pay')->name('orders.pay-from-wallet');

        // «اشحن محفظتك» online — CUSTOMER-WALLET §٥. Starting is throttled like paying; the poll a
        // card page makes every few seconds is allowed sixty a minute.
        //
        // **Each limit has its own counter** (the third argument): Laravel keys `throttle:N,1` by
        // the customer alone, not the route, so without it the card page's poll — fifteen a
        // minute — used up the ten a minute of starting and of the OTP, and «عدد المحاولات كبير»
        // met a customer who had tried once.
        Route::get('payments/methods', [Client\OnlinePaymentController::class, 'methods'])->name('payments.methods');
        Route::post('payments/quote', [Client\OnlinePaymentController::class, 'quote'])
            ->middleware('throttle:60,1,payments-quote')->name('payments.quote');
        Route::post('payments/intents', [Client\OnlinePaymentController::class, 'start'])
            ->middleware('throttle:10,1,payments-start')->name('payments.start');
        Route::post('payments/intents/{intent}/otp', [Client\OnlinePaymentController::class, 'confirm'])
            ->whereUuid('intent')->middleware('throttle:10,1,payments-otp')->name('payments.otp');
        Route::get('payments/intents/{intent}', [Client\OnlinePaymentController::class, 'show'])
            ->whereUuid('intent')->middleware('throttle:60,1,payments-show')->name('payments.show');

        /*
         * ── support ─────────────────────────────────────────────────────────────────────
         *
         * A thread per question. `{ticket}` is scoped to the signed-in customer inside
         * `SupportService`, like `{order}` and `{design}` above — never route-model bound.
         *
         * **There is no «mark as read» route**, deliberately: `show` marks the thread read,
         * because reading a conversation is what makes it read and a separate call is one the
         * app forgets on the screen where it matters.
         */
        Route::get('support/tickets', [Client\SupportController::class, 'index'])
            ->name('support.tickets.index');
        Route::post('support/tickets', [Client\SupportController::class, 'store'])
            ->middleware('throttle:20,1,support-ticket')->name('support.tickets.store');
        Route::get('support/tickets/{ticket}', [Client\SupportController::class, 'show'])
            ->whereNumber('ticket')->name('support.tickets.show');
        Route::post('support/tickets/{ticket}/messages', [Client\SupportController::class, 'reply'])
            ->whereNumber('ticket')->middleware('throttle:30,1,support-reply')->name('support.tickets.messages.store');

        /*
         * ── الإشعارات: الدفع وحده ───────────────────────────────────────────────────────────
         *
         * هاتفُ العميل يُسجَّل ليُوقَظ، ويُنسى عند الخروج. **لا صندوقَ بريدٍ ولا جرس** للعميل —
         * الدفعُ نداءٌ ليفتح التطبيق — فلا قائمةَ إشعاراتٍ هنا ولا عدّاد. والجسمُ لا المسار يحمل
         * الرمز، كمسارَي الموظفين؛ وبلا تقييد معدّلٍ مثلهما: التسجيلُ استبدالٌ لا يكبر به شيء.
         */
        Route::post('notifications/devices', [Client\NotificationController::class, 'registerDevice'])
            ->name('notifications.devices.store');
        Route::delete('notifications/devices', [Client\NotificationController::class, 'releaseDevice'])
            ->name('notifications.devices.destroy');

        /*
         * ── البثّ الحيّ ───────────────────────────────────────────────────────────────────
         *
         * بابُ العملاء إلى قنواتهم الخاصة على Reverb — الباب نفسه الذي في routes/api.php،
         * تحت هذا الحارس. **ولا رقمَ عميلٍ في المسار هنا أيضاً**: رقمه في اسم القناة، والقناةُ
         * `customers.{customerId}` في routes/channels.php تقارنه برمزه.
         */
        Route::post('broadcasting/auth', RealtimeAuthController::class)
            ->middleware('throttle:60,1,client-realtime')->name('broadcasting.auth');
    });

});
