<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers;

use App\Application\Api\V1\Resources\HomeSummaryResource;
use App\Application\Controller;
use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Customer\CustomerService;
use App\Domain\Delivery\Support\BranchAccess;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Investor\InvestorService;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Enums\OrderType;
use App\Domain\Order\OrderService;
use App\Domain\Order\Queries\OrderFilters;
use App\Domain\Order\Support\InstantSaleEligibility;
use App\Domain\Settings\SettingsService;
use App\Support\ResponseTrait;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Home
 *
 * The numbers the app opens on. One endpoint rather than four, because they are read together
 * and go stale together — a screen showing yesterday's order count beside today's customer
 * count is worse than one showing neither.
 *
 * **Signed in is the only requirement, and that is deliberate.** Every other endpoint declares a
 * `can:`, but this is the landing screen: guarding it on `orders.view` would hand a broken front
 * door to a designer whose whole job is `orders.status.designing`, on every launch. What it
 * exposes is aggregate counts of the shop's own work — not a single record, and nothing that is
 * not already on the screen the person is being shown.
 */
class HomeController extends Controller
{
    use ResponseTrait;

    public function __construct(
        private readonly OrderService $orders,
        private readonly CustomerService $customers,
        private readonly InvestorService $investors,
        private readonly BranchAccess $branches,
        private readonly SettingsService $settings,
        private readonly InstantSaleEligibility $instantSale,
    ) {}

    /**
     * The home screen's summary
     *
     * Four counts, one card per order status, and one per payment state — each with the
     * Arabic to print on it.
     */
    public function summary(Request $request): JsonResponse
    {
        // **This is the one authenticated route in the file with no `can:` beside it**, so that
        // a designer holding a single status grant still has a working front door. That makes it
        // the one place an investor would otherwise read the whole shop's trading position on
        // his first launch — order counts, the customer count, every payment state.
        //
        // Keyed on the `investors.user_id` link rather than on a role, and narrowed further by
        // «cannot read orders», so an administrator who also happens to be an investor still
        // gets the board he came for.
        $investor = $this->investors->investorFor($request->user());

        if ($investor !== null && $request->user()?->can(PermissionName::ViewOrders->value) !== true) {
            return $this->successMessage('مرحباً بك — تفاصيل حسابك في شاشتك الخاصة');
        }

        $totals = $this->orders->totals();

        // Each context answers for its own numbers — this only puts them in one envelope. There
        // is no `home` table and there should not be one: a row that existed to be counted from
        // other tables is a number that can disagree with them.
        return $this->success(new HomeSummaryResource([
            'total_orders' => $totals['total'],
            'daily_orders' => $totals['daily'],
            'monthly_orders' => $totals['monthly'],
            'customers_count' => $this->customers->count(),
            // The whole shop's **normal** orders, not a list somebody is looking at. Instant
            // orders are counted on their own board below, in their own tab beside this one
            // (owner's call, 2026-11-29), so counting them here too would count them twice.
            // The app opens each card with the same `order_type=normal`.
            'status_counts' => $this->orders->statusCounts(new OrderFilters(orderType: OrderType::Normal)),
            // The money axis, beside the workflow one. «كم طلبية لم تُدفع» is the question the
            // shop opens the app to ask, and it is not answerable from any of the four counts
            // above — being paid and being finished are different things.
            'payment_counts' => $this->orders->paymentStatusCounts(new OrderFilters),
            // **«بانتظار رسالة الجاهزية» — counted only for whoever the box belongs to.** It is a
            // fourth query on the landing screen, so it is not run for the shop's other twenty
            // people: the count is the grant's, exactly as the box is. Null means «لا تسأل»,
            // and the resource omits the key rather than sending a zero — a zero would draw an
            // empty box for somebody who is not doing this job. See ORDER-READY-MESSAGE.md §٦.
            'ready_message_count' => $request->user()?->can(PermissionName::ConfirmReadyMessage->value) === true
                ? $this->orders->count(new OrderFilters(readyMessageSent: false))
                : null,
            // «طلبيات راجعة بانتظار التواصل» — the same person's second queue, on the same
            // grant and with the same «null means don't ask». ORDER-RETURN-MESSAGE.md §٤.
            'return_message_count' => $request->user()?->can(PermissionName::ConfirmReadyMessage->value) === true
                ? $this->orders->count(new OrderFilters(returnMessageSent: false))
                : null,
            // «طلبيات بها نواقص» — open orders with goods still missing, each counted once. For
            // whoever can open the list it leads to; the tap opens it with the same filter.
            'shortage_count' => $request->user()?->can(PermissionName::ViewOrders->value) === true
                ? $this->orders->count(new OrderFilters(hasShortage: true))
                : null,
            // The branch counter's board (INSTANT-ORDERS-PLAN.md §11) — only for whoever reads
            // instant orders, like the boxes above.
            'instant' => $request->user()?->can(PermissionName::ViewInstantOrders->value) === true
                ? $this->instantBoard($request)
                : null,
        ]));
    }

    /**
     * «طلب فوري» and the counters around it: the instant orders by status, the late ones, and
     * the «استلام مكتب» orders waiting at the employee's own branches. Hiding a counter never
     * hides an order — the search still finds every one.
     *
     * @return array<string, mixed>
     */
    private function instantBoard(Request $request): array
    {
        /** @var User $user */
        $user = $request->user();
        $everyBranch = $this->branches->coversEveryBranch($user);

        $counts = $this->orders->statusCounts(new OrderFilters(orderType: OrderType::Instant));

        return [
            'can_create' => $user->can(PermissionName::CreateInstantOrders->value),
            // Empty means the «طلب فوري» button is drawn disabled, with the reason beside it.
            'branches' => $this->branches->sellingBranchesFor($user)
                ->map(fn ($branch): array => ['id' => (int) $branch->getKey(), 'name' => (string) $branch->name])
                ->values()
                ->all(),
            'statuses' => array_map(
                fn (OrderStatus $status): array => [
                    'status' => $status->value,
                    'label' => $status->label(),
                    'count' => (int) ($counts[$status->value] ?? 0),
                ],
                [OrderStatus::New, OrderStatus::Delivered, OrderStatus::Cancelled, OrderStatus::Settled],
            ),
            'late_count' => $this->orders->count(new OrderFilters(isLate: true)),
            'late_after_hours' => $this->settings->instantOrderLateHours(),
            // Whose pickups: the employee's own branches, or every branch for whoever covers them.
            'pickup_count' => $this->orders->count(new OrderFilters(
                statuses: [OrderStatus::OfficePickup],
                cityIds: $everyBranch ? null : $this->branches->assignedIds($user),
            )),
            // «البيع الفوري» on the home screen: what may be sold and at what price. Only for
            // whoever may sell, like the picker these come from; no stock, because the card is a
            // price list and the branch is chosen later, in the order form.
            'products' => $user->can(PermissionName::CreateInstantOrders->value)
                ? $this->instantProducts()
                : [],
        ];
    }

    /**
     * The products an instant order may sell, each with its sizes and their list price.
     *
     * **The list price is the tier with the smallest quantity**, the price a customer buying
     * the minimum pays. Larger quantities may cost less per unit; the order form prices those
     * when the quantity is typed. Null when a size has no tier yet.
     *
     * @return list<array<string, mixed>>
     */
    private function instantProducts(): array
    {
        return $this->instantSale->eligibleProducts()
            ->map(fn (Product $product): array => [
                'id' => (int) $product->id,
                'name' => (string) $product->name,
                'pricing_unit' => $product->pricing_unit->value,
                'unit_label' => $product->pricing_unit->label(),
                'variants' => $product->variants
                    ->map(fn (ProductVariant $variant): array => [
                        'id' => (int) $variant->id,
                        'label' => (string) $variant->label,
                        'width_cm' => $variant->width_cm,
                        'height_cm' => $variant->height_cm,
                        'unit_price' => $variant->priceTiers->first()?->unit_price,
                    ])
                    ->values()
                    ->all(),
            ])
            ->values()
            ->all();
    }
}
