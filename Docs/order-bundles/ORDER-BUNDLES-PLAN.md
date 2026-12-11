# Order Bundles Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Let staff group one customer's orders into a bundle («مجموعة»), create several orders at once from the new-order screen (split automatically by bench, movable by hand), and ship a bundle as one Nawris parcel, without changing how a single order works.

**Architecture:** A new `order_bundles` table and a nullable `orders.order_bundle_id`, owned by the `Order` domain context (an `OrderBundle` model beside `Order`, since each references the other). Creating orders in a bundle loops over today's `CreateOrder` inside one transaction; ship together reuses `POST /carrier/parcels` unchanged. The staff app gets a new `order_bundles` feature (list, page, chips) and the new-order screen becomes a list of order cards.

**Tech Stack:** Laravel 13 / PHP 8.3 / PostgreSQL / PHPUnit (backend); Flutter 3.44, Cubit, Freezed, Dio, GoRouter, bloc_test + mocktail (staff app `frontend/`).

**Spec:** [ORDER-BUNDLES-DESIGN.md](ORDER-BUNDLES-DESIGN.md). Read it first; this plan argues from it.

**Environment:** local development (`APP_ENV=local`, dev DB `printing_bags`, tests on `printing_bags_test`). No external service is called: tests fake Nawris as the existing Carrier tests do.

## Global Constraints

- **No commits.** The owner commits. Never run `git commit`, `git add -A`, or create branches. Leave all changes uncommitted.
- Code comments and doc comments in **English only** (root `CLAUDE.md` overrides `RULES.md` here). User-facing strings in **Arabic**.
- Backend: follow `backend/RULES.md`. No `try`/`catch` (and no `try {` at all) in `app/`. Every model: `Auditable`, `SoftDeletes`, an `AuditSubject` case, audit labels. Every unique index partial on `deleted_at IS NULL`. Migrations forward-only. Money via `bcmath` strings with `Money::SCALE`, never float.
- Backend tests: `php -d memory_limit=1G vendor/bin/phpunit <path>` from `backend/`, foreground only, never two runs at once. **Never** run `php artisan migrate` (RefreshDatabase migrates the test DB). Count-of-queries tests need `$this->freezeTime()`.
- Backend finish per task: `./vendor/bin/pint` on changed files; after any endpoint change `php artisan scramble:analyze`.
- FormRequest `rules()` must be one literal array (Scramble reads it statically). No `array_merge(parent::rules(), …)`.
- Code name is **bundle** everywhere (`order_bundles`, `OrderBundle`, `order_bundle_id`, `/order-bundles`). Never `order_group` / `OrderGroup` (both already taken).
- Bundle code format: `G` + id (`G12`).
- Frontend: follow `frontend/RULES.md`. **Never run the app or touch a device/emulator/simulator.** Cubit → UseCase → abstract Repository. Freezed for models and states. Money is `String`. Icons from `AppIcons`, buttons `AppButton`, colours from `context.colorScheme`.
- Frontend tools live in `C:\Users\ONYX\dev\flutter\bin` (`flutter.bat`, `dart.bat`; not on PATH). Format only changed files with `dart format -l 100 <files>`.
- `dart run build_runner build` **without** `--build-filter`. Afterwards run `git status --short frontend | grep "^ D"`; restore any deleted generated file with `git checkout -- <path>`.
- A plain single order (one card, group "None") must send exactly today's `POST /orders` body. No new keys.

## Review Focus

1. **Plain single order unchanged.** The clerk who never touches the group field sends the same `POST /orders` body as before, and the order has `order_bundle_id = null`. Pinned in Task 3 (`test_an_order_taken_without_a_bundle_has_none`) and Task 13 (`single card sends today's body`).
2. **One bad order in a bundle.** Three cards, the third outsourced with no vendor: nothing is saved (no bundle, no orders), and the error is keyed `orders.2.vendor_id` so card 3 shows it. Pinned in Task 4 and Task 13.
3. **Retry after a lost reply.** Saving a bundle twice with the same `client_token` returns the first bundle and creates no second set of orders; the app reuses the token on retry. Pinned in Task 4 and Task 13.
4. **Orders drift apart after bundling.** One order's city is edited later: "ship together" offers only the orders that still match, and names the reason for the others instead of failing. Pinned in Task 9.
5. **A cancelled order inside a bundle.** Still listed, but its total and its remaining are left out of the bundle totals. Pinned in Task 5.

---

## File Structure

**Backend (`backend/`)**

| File | Responsibility |
|---|---|
| `database/migrations/2026_12_10_100000_create_order_bundles_table.php` | create table |
| `database/migrations/2026_12_10_100100_add_order_bundle_id_to_orders_table.php` | FK column on orders |
| `app/Domain/Order/Models/OrderBundle.php` | model, relations |
| `database/factories/OrderBundleFactory.php` | factory |
| `app/Domain/Order/Actions/AllocateOrderBundleIdentifier.php` + `app/Domain/Order/DTOs/OrderBundleIdentifier.php` | `G` + id |
| `app/Support/Exceptions/FailureScope.php` | request-scoped field-error prefix |
| `app/Domain/Order/Actions/GuardBundleMembership.php` | rules 1–5 of the spec §4 |
| `app/Domain/Order/Actions/CreateOrdersInBundle.php` | N × `CreateOrder` in one transaction |
| `app/Domain/Order/Actions/CreateOrderBundle.php` | bundle (+ optional orders), idempotent on `client_token` |
| `app/Domain/Order/Actions/AttachOrdersToBundle.php`, `DetachOrderFromBundle.php`, `DeleteOrderBundle.php` | membership changes |
| `app/Domain/Order/DTOs/OrderBundleData.php` | validated bundle input |
| `app/Domain/Order/Support/OrderBundleTotals.php` | spec §6 sums |
| `app/Domain/Order/Queries/OrderBundleFilters.php`, `OrderBundleListQuery.php` | list |
| `app/Domain/Order/Exceptions/*` (6 new, listed in Task 3/6) | failures |
| `app/Application/Api/V1/Controllers/OrderBundleController.php` | transport |
| `app/Application/Api/V1/Requests/OrderBundle/StoreOrderBundleRequest.php`, `StoreBundledOrdersRequest.php`, `UpdateOrderBundleRequest.php`, `AttachOrdersToBundleRequest.php` | validation |
| `app/Application/Api/V1/Resources/OrderBundleResource.php` | JSON |
| `tests/Feature/Orders/OrderBundle*Test.php` | tests (one file per task) |

**Staff app (`frontend/`)**

| File | Responsibility |
|---|---|
| `lib/features/order_bundles/models/order_bundle.dart` | `OrderBundle`, `OrderBundleTotals` |
| `lib/features/order_bundles/models/new_order_bundle.dart` | `NewOrderBundle`, `BundledOrder` request bodies |
| `lib/features/order_bundles/models/ship_together.dart` | pure: which orders may ship together |
| `lib/features/order_bundles/repositories/order_bundle_repository(_impl).dart` | API |
| `lib/features/order_bundles/usecases/order_bundles.dart` | one class per verb |
| `lib/features/order_bundles/presentation/viewmodel/order_bundle_cubit.dart` (+ state), `order_bundles_cubit.dart` (+ state) | page and list |
| `lib/features/order_bundles/presentation/views/order_bundle_page.dart`, `order_bundles_page.dart` | screens |
| `lib/features/order_bundles/presentation/widgets/bundle_chip.dart`, `attach_orders_sheet.dart`, `pick_bundle_sheet.dart`, `bundle_totals_card.dart` | widgets |
| `lib/features/orders/models/order_cards.dart` | pure split / move logic |
| `lib/features/orders/presentation/widgets/order_card_form.dart` | one order card on the new-order screen |
| modified: `orders/models/order.dart`, `orders/models/new_order.dart`, `orders/usecases/take_order.dart`, `orders/presentation/viewmodel/take_order_cubit.dart` + state, `orders/presentation/views/new_order_page.dart`, `orders/presentation/views/order_detail_page.dart`, `orders/presentation/widgets/order_card.dart`, `orders/presentation/views/orders_page.dart`, `core/network/api_endpoints.dart`, `core/di/injector.dart`, `core/router/app_router.dart`, `core/utils/app_icons.dart` | wiring |

---

## Backend

### Task 1: Bundle table, model, code and audit

**Files:**
- Create: the two migrations, `OrderBundle.php`, `OrderBundleFactory.php`, `AllocateOrderBundleIdentifier.php`, `OrderBundleIdentifier.php`
- Modify: `app/Domain/Order/Models/Order.php` (relation), `app/Domain/Audit/Enums/AuditSubject.php`, `app/Domain/Audit/AuditAttributeLabels.php`
- Test: `tests/Feature/Orders/OrderBundleModelTest.php`

**Interfaces:**
- Produces:
  - table `order_bundles`: `id`, `code` string(20) (partial unique), `customer_id` FK customers restrict, `notes` text null, `client_token` string(64) null, `created_by` FK users null nullOnDelete, timestamps, `deleted_at` indexed. Partial unique `(customer_id, client_token)` where `client_token IS NOT NULL AND deleted_at IS NULL`.
  - `orders.order_bundle_id` nullable FK → `order_bundles`, `nullOnDelete`, indexed.
  - `App\Domain\Order\Models\OrderBundle` (`Auditable`, `SoftDeletes`, `HasAuditTrail`, `#[UseFactory]`, fillable `['notes']` only): `customer(): BelongsTo<Customer>`, `orders(): HasMany<Order>` (FK `order_bundle_id`), `creator(): BelongsTo<User>` (`created_by`).
  - `Order::bundle(): BelongsTo<OrderBundle, $this>` (FK `order_bundle_id`). `order_bundle_id` is **not** fillable.
  - `AllocateOrderBundleIdentifier::__invoke(): OrderBundleIdentifier` with `PREFIX = 'G'`, `OrderBundleIdentifier(int $id, string $code)`, same `nextval(pg_get_serial_sequence(...))` approach as `AllocateCustomerIdentifier`.
  - `AuditSubject::OrderBundle = 'order_bundle'`.

- [ ] **Step 1: Write the failing tests** in `OrderBundleModelTest`:
  - `test_a_bundle_gets_a_g_code_equal_to_its_id`: create through the factory, which uses the allocator; assert `code === 'G'.$bundle->id`.
  - `test_an_order_belongs_to_at_most_one_bundle`: factory bundle + order with `order_bundle_id` forceFilled; assert `$order->bundle->is($bundle)` and `$bundle->orders->pluck('id')` equals `[$order->id]`.
  - `test_deleting_a_bundle_row_leaves_its_orders`: `forceDelete()` the bundle; assert the order still exists with `order_bundle_id` null (proves `nullOnDelete`).
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Orders/OrderBundleModelTest.php`. Expected: FAIL (class `OrderBundle` not found).
- [ ] **Step 3: Implement** the migrations, model, factory (with `customer_id` from `Customer::factory()`, code allocated in the factory's `definition` via the allocator), allocator, DTO, `Order::bundle()`, the `AuditSubject` case, and Arabic labels in `AuditAttributeLabels` for every `order_bundles` column and `orders.order_bundle_id` («المجموعة»). `auditTrailSubjects()` mirrors `Vendor::auditTrailSubjects()`.
- [ ] **Step 4: Run** the new test, then `tests/Feature/Audit/ModelConventionsTest.php` and `tests/Feature/Audit/AuditAttributeLabelsTest.php`. Expected: all PASS.

### Task 2: Field-error scope for nested orders

Why: `CreateOrder` throws domain failures keyed `vendor_id`, `items` …; inside a bundle the app must know *which* order failed (`orders.2.vendor_id`). Catching is forbidden, so the renderer applies a prefix the caller announced.

**Files:**
- Create: `app/Support/Exceptions/FailureScope.php`
- Modify: `bootstrap/app.php` (the `ProvidesApiFailure` render closure), `app/Providers/AppServiceProvider.php` (register `scoped`)
- Test: `tests/Feature/Support/FailureScopeTest.php`

**Interfaces:**
- Produces: `final class FailureScope` registered with `$this->app->scoped(FailureScope::class)`:
  - `enter(string $prefix): void` — e.g. `'orders.2'`
  - `leave(): void`
  - `apply(string $message, array $fieldErrors): array` — when no prefix: returns `$fieldErrors` unchanged. When a prefix is set: every key `k` becomes `"{prefix}.{k}"`, and an empty array becomes `[$prefix => [$message]]`.
- The render closure passes `$e->fieldErrors()` through `apply()` **only when `$e->httpStatus() === 422`**.

- [ ] **Step 1: Write the failing tests**, each as a unit-level test of `apply()` plus one HTTP-level test via a throw-away route registered in the test:
  - `test_without_a_scope_field_errors_pass_through` → `apply('x', ['vendor_id' => ['m']]) === ['vendor_id' => ['m']]`
  - `test_a_scope_prefixes_every_key` → after `enter('orders.2')`, `['vendor_id' => ['m']]` → `['orders.2.vendor_id' => ['m']]`
  - `test_a_scope_turns_a_message_only_failure_into_a_keyed_one` → `apply('رسالة', [])` → `['orders.2' => ['رسالة']]`
  - `test_leave_clears_the_scope`
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Support/FailureScopeTest.php`. Expected: FAIL.
- [ ] **Step 3: Implement** `FailureScope` and the two wiring changes.
- [ ] **Step 4: Run** the test, then `tests/Feature/ErrorHandlingTest.php`. Expected: PASS.

### Task 3: Membership rules and orders created into a bundle

**Files:**
- Create: `GuardBundleMembership.php`, `CreateOrdersInBundle.php`, exceptions `BundleBelongsToAnotherCustomer.php`, `CompensationOrderCannotBeBundled.php`, `InstantOrderCannotBeBundled.php`, `OrderAlreadyInABundle.php`, `OrderBundleMembershipIsFixed.php`
- Modify: `app/Domain/Order/DTOs/OrderData.php`, `app/Domain/Order/Actions/CreateOrder.php`, `app/Domain/Order/OrderService.php`, `app/Application/Api/V1/Requests/Order/StoreOrderRequest.php`
- Test: `tests/Feature/Orders/OrderBundleMembershipTest.php`

**Interfaces:**
- Consumes: Task 1 model, Task 2 `FailureScope`.
- Produces:
  - `OrderData::$orderBundleId` (`?int`, default null), read from `order_bundle_id` in `fromArray()`. `CreateOrder` forceFills `'order_bundle_id' => $data->orderBundleId`.
  - `StoreOrderRequest`: `'order_bundle_id' => ['nullable', 'integer', Rule::exists('order_bundles', 'id')->withoutTrashed()]`.
  - `GuardBundleMembership`:
    - `forNewOrder(OrderBundle $bundle, OrderData $data): void` — customer match (rule 1), not compensation (rule 4).
    - `mayJoin(OrderBundle $bundle, Order $order): void` — customer match, not instant (rule 3), not in another bundle, not closed, no open parcel (rule 2).
    - `mayLeave(Order $order): void` — not closed, no open parcel. "Closed" is `OrderStatus::isClosed()`; "open parcel" is `CarrierService::openParcelFor($order) !== null` (already used by `DeleteOrder`).
  - `CreateOrdersInBundle::__invoke(OrderBundle $bundle, array $orders /* list<OrderData> */, ?User $actor, bool $scoped): Collection<int, Order>` — one `DB::transaction`; locks the bundle row (`lockForUpdate`); for each index `i`: when `$scoped`, `FailureScope::enter("orders.$i")`; `forNewOrder`; `CreateOrder` with `orderBundleId` set; after the loop `leave()`. A throw leaves the scope set so the renderer can use it; the scoped binding dies with the request.
  - `OrderService::create()`: when `$data->orderBundleId !== null`, delegates to `CreateOrdersInBundle($bundle, [$data], $actor, scoped: false)->first()`; otherwise unchanged.
  - Exception messages (exact):
    - `BundleBelongsToAnotherCustomer::make(string $bundleCode)` → `"المجموعة {$bundleCode} لزبون آخر — الطلبية تنضمّ لمجموعة زبونها فقط"`, field `order_bundle_id`
    - `CompensationOrderCannotBeBundled::make()` → `'طلبية التعويض تُنشأ وحدها، لا داخل مجموعة'`, field `is_compensation`
    - `InstantOrderCannotBeBundled::make(string $orderCode)` → `"الطلبية {$orderCode} بيع فوري، ولا تنضمّ إلى مجموعة"`
    - `OrderAlreadyInABundle::make(string $orderCode, string $bundleCode)` → `"الطلبية {$orderCode} في المجموعة {$bundleCode} بالفعل — أزلها منها أولاً"`
    - `OrderBundleMembershipIsFixed::closed(string $orderCode)` → `"الطلبية {$orderCode} مغلقة، فلا تُضاف إلى مجموعة ولا تُزال منها"`; `::inParcel(string $orderCode, string $parcelCode)` → `"الطلبية {$orderCode} في الطرد {$parcelCode} عند النورس، فلا تُضاف إلى مجموعة ولا تُزال منها"`

- [ ] **Step 1: Write the failing tests** (through `POST /api/v1/orders`, using the auth/fixture helpers pattern of `OutsourcedOrderTest`):
  - `test_an_order_taken_without_a_bundle_has_none` → 201, `orders.order_bundle_id` null.
  - `test_an_order_can_be_taken_straight_into_a_bundle` → 201, DB row has the bundle id, `bundle.code` in response once Task 5 lands (assert DB only here).
  - `test_another_customers_bundle_is_refused` → 422, `errors.order_bundle_id`, no order row.
  - `test_a_compensation_order_cannot_be_taken_into_a_bundle` → 422, `errors.is_compensation`.
  - `test_a_deleted_bundle_is_not_found_by_validation` → 422 on `order_bundle_id`.
  - Unit-style on the guard: `test_may_join_refuses_an_instant_order`, `test_may_join_refuses_an_order_in_another_bundle`, `test_may_leave_refuses_a_delivered_order`, `test_may_leave_refuses_an_order_in_an_open_parcel` (create a `NawrisParcel` + `NawrisParcelOrder` via factories, `closed_at` null).
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Orders/OrderBundleMembershipTest.php`. Expected: FAIL.
- [ ] **Step 3: Implement** the above.
- [ ] **Step 4: Run** the test, then `tests/Feature/Orders/OrderTest.php`, `OutsourcedOrderTest.php`, `CompensationOrderTest.php`. Expected: PASS.

### Task 4: Create a bundle with its orders

**Files:**
- Create: `CreateOrderBundle.php`, `OrderBundleData.php`, `OrderBundleController.php` (store, storeOrders), `StoreOrderBundleRequest.php`, `StoreBundledOrdersRequest.php`, `OrderBundleResource.php` (minimal: id, code, customer_id, notes, orders → `OrderResource` collection; Task 5 completes it)
- Modify: `routes/api.php`, `OrderService.php` (door methods)
- Test: `tests/Feature/Orders/OrderBundleCreateTest.php`

**Interfaces:**
- Consumes: Task 3 `CreateOrdersInBundle`.
- Produces:
  - `POST /api/v1/order-bundles` (`can:orders.manage`). Body:
    - shared, top level: `customer_id` (required), `customer_shop_id`, `city_id` (required with `orders`), `region_id`, `recipient_name`, `recipient_phone`, `address_details`, `delivery_paid_by`, `notes` (the **bundle's** notes, max 2000), `client_token` (nullable string max 64)
    - `orders` (nullable array, max 20), and per order exactly the per-order keys of `StoreOrderRequest`: `items` (+ `items.*.*`), `vendor_id`, `design_source`, `design_ids`, `design_colors` (+ nested), `design_fee`, `discount`, `additional_cost`, `additional_cost_reason`, `additional_cost_note`, `notes`, `is_urgent`, `tracking_number`
    - `orders.*.is_compensation`, `orders.*.compensation_reason`, `orders.*.compensates_order_id`: `prohibited`
    - `orders.*.design_colors.*.design_id` must be in the **same** order's `design_ids`: a closure reading the index from the attribute name.
    - Response 201, `data` = `OrderBundleResource` with its orders.
  - `POST /api/v1/order-bundles/{orderBundle}/orders` (`can:orders.manage`): the same body without `customer_id` and `client_token` (customer comes from the bundle). Response 201 `OrderBundleResource`.
  - `OrderBundleData` (readonly): `customerId`, `notes`, `clientToken`, `array $shared`, `list<array> $orders`; `fromArray(array $validated)`; `ordersAsData(): list<OrderData>` builds each by `OrderData::fromArray([...$shared, ...$order, 'customer_id' => $customerId])`.
  - `CreateOrderBundle::__invoke(OrderBundleData $data, ?User $actor): OrderBundle` — one transaction, under a `lockForUpdate` on the customer row (as `PlaceOrderOnce` does): when `client_token` is set and a bundle `(customer_id, client_token)` exists **including trashed**, return it unchanged; else allocate code, create the bundle (`code`, `customer_id`, `client_token`, `created_by` forceFilled), then `CreateOrdersInBundle(..., scoped: true)`.
  - `OrderService::createBundle(OrderBundleData, ?User): OrderBundle` and `addOrdersToBundle(OrderBundle, OrderBundleData, ?User): OrderBundle`.

- [ ] **Step 1: Write the failing tests:**
  - `test_one_request_creates_a_bundle_and_three_orders_of_mixed_kinds` — one in-house variant, two outsourced variants with vendors A and B in separate orders → 201; 3 orders share `order_bundle_id`; production flows `standard`, `outsourced`, `outsourced`; vendors A, B; every order has the shared `city_id` and `recipient_phone`; `data.code` starts with `G`.
  - `test_a_failing_order_rolls_back_the_whole_bundle` — third order outsourced without `vendor_id` → 422; `errors` has key `orders.2.vendor_id`; `order_bundles` and `orders` tables empty.
  - `test_mixed_benches_inside_one_order_are_still_refused` — one order mixing in-house + outsourced → 422 with key `orders.0.items`.
  - `test_compensation_fields_are_prohibited_in_a_bundle` (DataProvider over the three keys) → 422 on `orders.0.<key>`.
  - `test_the_same_client_token_returns_the_first_bundle` — post twice → second is 201 with the same `data.id`; `orders` count stays 2.
  - `test_a_bundle_can_be_created_empty` — no `orders` → 201, zero orders.
  - `test_orders_can_be_added_to_an_existing_bundle` — `POST /order-bundles/{id}/orders` with 2 orders → both carry the id, customer from the bundle.
  - `test_unauthenticated_is_401`, `test_without_orders_manage_is_403`, `test_unknown_bundle_is_404`.
  - Envelope: assert `status`, `message`, `data`.
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Orders/OrderBundleCreateTest.php`. Expected: FAIL.
- [ ] **Step 3: Implement.** Write both requests' `rules()` as literal arrays (copy the per-order rules from `StoreOrderRequest` under `orders.*.`). Requests may extend `StoreOrderRequest` to reuse `wholeDinars()`, but must override `rules()` in full.
- [ ] **Step 4: Run** the test and `php artisan scramble:analyze`. Expected: PASS, no Scramble errors.

### Task 5: Read a bundle: list, page, totals, and the order's chip

**Files:**
- Create: `OrderBundleTotals.php`, `OrderBundleFilters.php`, `OrderBundleListQuery.php`, `UpdateOrderBundleRequest.php`
- Modify: `OrderBundleController.php` (index, show, update, logs), `OrderBundleResource.php`, `routes/api.php` (incl. the logs route inside the `can:logs.view` group), `app/Application/Api/V1/Resources/OrderResource.php`, `app/Domain/Order/Queries/OrderFilters.php`, `app/Domain/Order/Queries/OrderListQuery.php`, `OrderService::loadForDisplay`, `OrderController::listing` (allow `bundle_id`)
- Test: `tests/Feature/Orders/OrderBundleReadTest.php`

**Interfaces:**
- Produces:
  - `OrderBundleTotals::of(iterable<Order> $orders): array{grand_total: string, paid_amount: string, remaining_amount: string}` — skips `Cancelled` and `RequestRejected`; remaining = Σ `max(0, remainingAmount())`; all strings at `Money::SCALE`.
  - `OrderBundleResource`: `id`, `code`, `customer_id`, `customer` (`CustomerResource`, whenLoaded), `notes`, `created_at`, `orders_count`, `status_counts` (`{status_value: int}`, every live order counted), `totals` (above), `orders` (`OrderResource` collection, whenLoaded; on `show` each order carries `nawris_parcel` through the same parcel-code path `OrderController::listing` uses).
  - `GET /order-bundles` (`can:orders.view`), filters `search` (bundle code, customer name/code/phone, `ilike`), `customer_id`, `has_open_orders` (`1`: at least one order not `isClosed()`), newest first, `per_page` clamped 1–100 like orders.
  - `GET /order-bundles/{orderBundle}` (`can:orders.view`), `PATCH /order-bundles/{orderBundle}` (`can:orders.manage`, body `notes` nullable string max 2000), `GET /order-bundles/{orderBundle}/logs` (`can:logs.view`, `ReadsAuditTrail`).
  - `OrderResource`: `'bundle' => null | {id, code, orders_count}` (whenLoaded `bundle`, loaded with `withCount('orders')` in `OrderListQuery` and `loadForDisplay`).
  - `OrderFilters::$bundleId` from `bundle_id`.

- [ ] **Step 1: Write the failing tests:**
  - `test_totals_skip_cancelled_orders_but_still_list_them` — orders 100 (paid 40), 50 (cancelled, unpaid), 30 (paid 30) → `totals.grand_total` `'130.00'`, `paid_amount` `'70.00'`, `remaining_amount` `'60.00'`; `orders_count` 3; `status_counts.cancelled` 1.
  - `test_an_overpaid_order_does_not_hide_another_orders_debt` — 100 paid 120, 50 paid 0 → remaining `'50.00'`.
  - `test_the_list_searches_by_code_and_customer_phone`, `test_the_list_filters_open_bundles`, `test_the_list_is_paginated_and_clamps_per_page` (`per_page=1000` → `meta.per_page` 100), `test_an_empty_list`.
  - `test_an_order_in_a_bundle_shows_its_chip` — `GET /orders/{id}` → `data.bundle.code`, `data.bundle.orders_count`; an unbundled order → `data.bundle` null.
  - `test_the_orders_list_filters_by_bundle`.
  - `test_the_list_does_not_grow_queries_with_rows` — `freezeTime()`, count queries for 2 vs 6 bundles, equal.
  - `test_notes_can_be_edited`, `test_logs_need_logs_view` (403 without, 200 with).
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Orders/OrderBundleReadTest.php`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** the test, `tests/Feature/Orders/OrderSearchTest.php`, `OrderPaymentStatusFilterTest.php`, and `php artisan scramble:analyze`. Expected: PASS.

### Task 6: Attach, detach and delete

**Files:**
- Create: `AttachOrdersToBundle.php`, `DetachOrderFromBundle.php`, `DeleteOrderBundle.php`, exception `OrderBundleCannotBeDeleted.php`, `AttachOrdersToBundleRequest.php`
- Modify: `OrderBundleController.php` (attach, detach, destroy), `routes/api.php`, `OrderService.php`
- Test: `tests/Feature/Orders/OrderBundleMembershipChangeTest.php`

**Interfaces:**
- Consumes: `GuardBundleMembership::mayJoin` / `mayLeave` (Task 3).
- Produces:
  - `POST /order-bundles/{orderBundle}/attach` (`can:orders.manage`), body `order_ids` required array 1–50 of existing non-trashed order ids. All or nothing: one transaction, orders locked `lockForUpdate`, each through `mayJoin`, then `forceFill(['order_bundle_id' => …])->save()` per order (model events fire, so the audit trail records it). Response 200 `OrderBundleResource`.
  - `DELETE /order-bundles/{orderBundle}/orders/{order}` (`can:orders.manage`, `scopeBindings()`, so an order outside the bundle is 404). `mayLeave`, then null the column. Response 200 `OrderBundleResource`.
  - `DELETE /order-bundles/{orderBundle}` (`can:orders.manage`). Refused when any live order fails `mayLeave`: `OrderBundleCannotBeDeleted::make(list<string> $orderCodes)` → `'لا تُحذف المجموعة: الطلبيات '.implode('، ', $orderCodes).' أُغلقت أو هي في طرد عند النورس'`. Otherwise detach each order (iterate, not a mass update), then soft-delete the bundle. Response 200, `data` null.

- [ ] **Step 1: Write the failing tests:**
  - `test_existing_orders_can_be_attached`; `test_attach_is_all_or_nothing` (one order of another customer → 422, none attached); `test_a_delivered_order_cannot_be_attached`; `test_an_order_in_an_open_parcel_cannot_leave`.
  - `test_an_order_can_be_detached`; `test_detaching_an_order_of_another_bundle_is_404`.
  - `test_a_bundle_with_only_open_orders_can_be_deleted_and_its_orders_stay` — the bundle is soft-deleted; orders exist with null bundle.
  - `test_a_bundle_holding_a_delivered_order_cannot_be_deleted` → 422, message names the order code, bundle not trashed.
  - `test_attaching_writes_the_order_history` — an `activity_log` row for the order with `order_bundle_id` in its changes.
  - 401 / 403 for each of the three routes (DataProvider).
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Orders/OrderBundleMembershipChangeTest.php`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** the test and `php artisan scramble:analyze`. Expected: PASS.

### Task 7: Backend gate

- [ ] **Step 1:** `./vendor/bin/pint --test` on every changed backend file. Expected: no changes needed.
- [ ] **Step 2:** `composer spec`. Expected: `../Docs/openapi.json` regenerated with the `order-bundles` paths.
- [ ] **Step 3:** Run, one at a time, in the foreground: `tests/Feature/Orders`, `tests/Feature/Carrier`, `tests/Feature/Audit`, `tests/Feature/InstantOrders`, `tests/Feature/ErrorHandlingTest.php`, `tests/Unit`. Expected: all green. Report any failure with its output; do not "fix" an unrelated pre-existing failure silently.

---

## Staff app

### Task 8: Bundle models, repository and use cases

**Files:**
- Create: `order_bundles/models/order_bundle.dart`, `order_bundles/models/new_order_bundle.dart`, `order_bundles/repositories/order_bundle_repository.dart`, `order_bundle_repository_impl.dart`, `order_bundles/usecases/order_bundles.dart`
- Modify: `orders/models/order.dart` (add `bundle`), `orders/models/new_order.dart` (add `orderBundleId`), `core/network/api_endpoints.dart` (`OrderBundleEndpoints`), `core/di/injector.dart` (`_registerOrderBundles()`)
- Test: `test/features/order_bundles/order_bundle_model_test.dart`, `test/features/order_bundles/order_bundle_wire_test.dart`

**Interfaces:**
- Produces:
  - `OrderBundleRef({required int id, required String code, @JsonKey(name: 'orders_count') required int ordersCount})`; `Order.bundle` (`OrderBundleRef?`).
  - `OrderBundle({id, code, customerId, Customer? customer, String? notes, ordersCount, Map<String,int> statusCounts, OrderBundleTotals totals, @Default([]) List<Order> orders})`; `OrderBundleTotals({grandTotal, paidAmount, remainingAmount})`, all `String`.
  - `NewOrder.orderBundleId` → `order_bundle_id`, `includeIfNull: false`.
  - `NewOrderBundle({int? customerId, int? cityId, int? regionId, int? customerShopId, String? recipientPhone, String? deliveryPaidBy, String? notes, String? clientToken, @Default([]) List<BundledOrder> orders})`, every nullable key `includeIfNull: false`.
  - `BundledOrder({required String designSource, required List<NewOrderItem> items, designFee, designIds, designColors, discount, additionalCost, additionalCostReason, additionalCostNote, vendorId, notes, isUrgent})`, same JSON names as `NewOrder`.
  - `OrderBundleEndpoints`: `index = '/order-bundles'`, `show(id)`, `orders(id) = '/order-bundles/$id/orders'`, `attach(id)`, `detach(bundleId, orderId)`, `logs(id)`.
  - `abstract interface class OrderBundleRepository`: `getBundles({String? search, int? customerId, bool? hasOpenOrders, int page = 1})` → `Paginated<OrderBundle>`; `getBundle(int id)`; `create(NewOrderBundle)`; `addOrders(int bundleId, NewOrderBundle)`; `attach(int bundleId, List<int> orderIds)`; `detach(int bundleId, int orderId)`; `updateNotes(int bundleId, String? notes)`; `delete(int bundleId)`. All return `Either<Failure, …>` via `safeRequest` / `safePaginatedRequest` / `safeCommand`.
  - Use cases (one `call` each): `GetOrderBundles`, `GetOrderBundle`, `CreateOrderBundle`, `AddOrdersToBundle`, `AttachOrdersToBundle`, `DetachOrderFromBundle`, `UpdateOrderBundleNotes`, `DeleteOrderBundle`.

- [ ] **Step 1: Write the failing tests:** parse a JSON fixture shaped like `OrderBundleResource` (totals as strings, `status_counts` map, two orders); parse an order with and without `bundle`; `NewOrderBundle.toJson()` omits nulls and nests `orders[].items`; `NewOrder(orderBundleId: null).toJson()` has no `order_bundle_id` key.
- [ ] **Step 2: Run** `flutter.bat test test/features/order_bundles`. Expected: FAIL (missing files).
- [ ] **Step 3: Implement**, then `dart.bat run build_runner build` and restore any deleted generated files (Global Constraints).
- [ ] **Step 4: Run** the tests plus `test/features/orders`. Expected: PASS.

### Task 9: Bundle page and ship together

**Files:**
- Create: `order_bundles/models/ship_together.dart`, `presentation/viewmodel/order_bundle_cubit.dart` + `order_bundle_state.dart`, `presentation/views/order_bundle_page.dart`, `presentation/widgets/bundle_totals_card.dart`, `presentation/widgets/attach_orders_sheet.dart`
- Modify: `core/router/app_router.dart` (`Routes.orderBundlePath = '/order-bundles/:id'`, `Routes.orderBundle(int id)`), `core/di/injector.dart`
- Test: `test/features/order_bundles/ship_together_test.dart`, `order_bundle_cubit_test.dart`, `order_bundle_page_test.dart`

**Interfaces:**
- Consumes: Task 8 use cases; `LodgeOrdersTogether` (`carrier/usecases/lodge_order.dart`); `whyNotSendTogether` (`orders/presentation/widgets/send_together.dart`); `GetOrders` with `customerId` filter for the attach sheet.
- Produces:
  - `ShipTogetherPlan shipTogetherPlan(List<Order> orders)` → `ShipTogetherPlan({required List<Order> ready, required Map<int, String> leftOut})`. An order is a candidate only at status `ready` or `resend`; the first candidate is the reference; others pass when `whyNotSendTogether(o, first: reference) == null`. Non-candidates with an open status get the reason «لم تجهز بعد». Closed or cancelled orders are not listed at all. `canShip` = `ready.length >= 2`.
  - `OrderBundleCubit(int bundleId)` (factory registration): `load()`, `attach(List<int>)`, `detach(int orderId)`, `shipTogether()` (calls `LodgeOrdersTogether` with the plan's ids, then `load()`), `updateNotes(String?)`, `delete()`. State: Freezed union `loading | loaded(bundle, {@Default(false) bool busy, Failure? actionFailure}) | deleted | failure(Failure)`. An action that fails keeps the loaded bundle and sets `actionFailure`.
  - `OrderBundlePage(bundleId)`: header (code, customer, notes, edit), `BundleTotalsCard`, the orders as `OrderCard`s (tap → order detail) each with a "remove" action when `!order.isClosed`. Actions: "إضافة طلبية جديدة" → `Routes.newCustomerOrder(customerId)` with `?bundle=<id>`; "إضافة طلبيات موجودة" → `AttachOrdersSheet` (this customer's orders where `bundle == null`, not closed, not archived, not instant); "إرسال معاً للنورس" visible with `AppPermission.manageCarrierParcels`, enabled when `canShip`, with a line under it naming each left-out order and its reason; delete via `showDestructiveDialog`.

- [ ] **Step 1: Write the failing tests:**
  - `ship_together_test`: two ready same-address orders → both ready; a third ready order with another `cityId` → in `leftOut` with «الطرد المشترك يذهب إلى عنوان واحد»; a printing order → «لم تجهز بعد»; a cancelled order → in neither; one ready order → `canShip` false.
  - `order_bundle_cubit_test` (bloc_test, mocktail on the abstract repo and `CarrierRepository`): load success / failure shows the server's message; `detach` failure keeps the bundle and sets `actionFailure`; `shipTogether` sends exactly the plan's ids, then reloads.
  - `order_bundle_page_test`: totals render the three strings; ship button hidden without the permission; disabled with a single ready order.
- [ ] **Step 2: Run** `flutter.bat test test/features/order_bundles`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** the tests. Expected: PASS.

### Task 10: Bundles list and its entry point

**Files:**
- Create: `presentation/viewmodel/order_bundles_cubit.dart` + state, `presentation/views/order_bundles_page.dart`
- Modify: `core/router/app_router.dart` (`Routes.orderBundles = '/order-bundles'`, declared before `/order-bundles/:id`), `orders/presentation/views/orders_page.dart` (app-bar action «المجموعات»), `core/utils/app_icons.dart` (`AppIcons.bundle`), `core/di/injector.dart`
- Test: `test/features/order_bundles/order_bundles_cubit_test.dart`

**Interfaces:**
- Produces: `OrderBundlesCubit({int? customerId})` (factory): `load()`, `search(String)` (350 ms debounce, `_requestId` guard as in `cities_cubit.dart`), `toggleOpenOnly()`, `loadMore()` (failure of a later page keeps the shown items). Default filter `hasOpenOrders: true`. Rows show code, customer name, order count, remaining.
- [ ] **Step 1: Write the failing cubit tests** for: first page loads; empty list; a stale search reply does not overwrite a newer one; `loadMore` failure keeps page 1.
- [ ] **Step 2: Run** `flutter.bat test test/features/order_bundles/order_bundles_cubit_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** the cubit, the page, the route and the entry action.
- [ ] **Step 4: Run** the tests. Expected: PASS.

### Task 11: The bundle chip on orders

**Files:**
- Create: `order_bundles/presentation/widgets/bundle_chip.dart`, `order_bundles/presentation/widgets/pick_bundle_sheet.dart`
- Modify: `orders/presentation/widgets/order_card.dart`, `orders/presentation/views/order_detail_page.dart` (header chip + two actions), `orders/presentation/viewmodel/order_detail_cubit.dart` (`joinBundle(int bundleId)`, `joinNewBundle()`, `leaveBundle()` through the Task 8 use cases, then reload)
- Test: `test/features/order_bundles/bundle_chip_test.dart`, extend `test/features/orders/order_detail_cubit_test.dart`

**Interfaces:**
- Produces: `BundleChip(OrderBundleRef ref)` reading «مجموعة G12 · ٣ طلبيات» (Arabic-Indic digits via the existing digits helper), tap → `Routes.orderBundle(ref.id)`. On order detail, when `!order.isClosed`, `order.nawrisParcel?.isOpen != true`, the order is not instant and the user has `AppPermission.manageOrders`: «إضافة إلى مجموعة» (when `bundle == null`) opens `PickBundleSheet` (this customer's open bundles from `GetOrderBundles(customerId:, hasOpenOrders: true)`, plus «مجموعة جديدة», which creates an empty bundle and then attaches), and «إزالة من المجموعة» (when `bundle != null`).
- [ ] **Step 1: Write the failing tests:** the chip text and the tap route; `OrderCard` shows the chip only when `order.bundle != null`; cubit `leaveBundle` calls `DetachOrderFromBundle(bundleId, orderId)` and reloads; `joinNewBundle` creates, then attaches.
- [ ] **Step 2: Run** `flutter.bat test test/features/order_bundles/bundle_chip_test.dart test/features/orders/order_detail_cubit_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** the tests and `test/features/orders`. Expected: PASS.

### Task 12: Split and move logic (pure)

**Files:**
- Create: `lib/features/orders/models/order_cards.dart`
- Test: `test/features/orders/order_cards_test.dart`

**Interfaces:**
- Produces:
  - `enum Bench { ours, outside }`; `Bench benchOf(Product product)` → `outside` when `productCategory?.productionMode.isOrderedAlone == true`, else `ours`.
  - `int placeLine({required List<Bench?> cards, required int active, required Bench line})` — `cards[i]` is the card's bench, `null` when empty. Returns `active` if it fits (same bench or empty), else the first card that fits, else `cards.length` (meaning: open a new card).
  - `List<int> moveTargets({required List<Bench?> cards, required int from, required Bench line})` — every `i != from` whose bench matches or is empty. The screen adds «طلبية جديدة» itself.
- [ ] **Step 1: Write the failing tests** with these exact cases:
  - `placeLine(cards: [null], active: 0, line: ours)` → 0
  - `placeLine(cards: [Bench.ours], active: 0, line: outside)` → 1
  - `placeLine(cards: [Bench.ours, Bench.outside], active: 0, line: outside)` → 1
  - `placeLine(cards: [Bench.outside, Bench.ours], active: 0, line: ours)` → 1
  - `placeLine(cards: [Bench.ours, Bench.outside], active: 1, line: outside)` → 1
  - `moveTargets(cards: [Bench.ours, Bench.outside, Bench.outside, null], from: 1, line: outside)` → `[2, 3]`
  - `moveTargets(cards: [Bench.ours], from: 0, line: ours)` → `[]`
- [ ] **Step 2: Run** `flutter.bat test test/features/orders/order_cards_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** it. Expected: PASS.

### Task 13: The new-order screen with order cards

**Files:**
- Create: `lib/features/orders/presentation/widgets/order_card_form.dart`
- Modify: `orders/presentation/views/new_order_page.dart`, `orders/presentation/viewmodel/take_order_cubit.dart` + `take_order_state.dart`, `orders/usecases/take_order.dart`, `core/router/app_router.dart` (read `?bundle=` on `newCustomerOrderPath`)
- Test: extend `test/features/orders/new_order_page_test.dart`; create `test/features/orders/take_order_bundle_cubit_test.dart`

**Interfaces:**
- Consumes: Task 8 (`NewOrderBundle`, `BundledOrder`, `CreateOrderBundle`, `AddOrdersToBundle`, `GetOrderBundles`), Task 12 (`placeLine`, `moveTargets`, `benchOf`).
- Produces:
  - `NewOrderPage({required int customerId, Customer? customer, int? bundleId})`. With `bundleId`, the group field is preset to that bundle and locked.
  - `OrderCardDraft` (plain mutable class in `order_card_form.dart`): `lines`, `vendor`, `designSource`, `designs`, `typedColors`, `designFee`, `discount`, `notes` controllers, `additionalCost`, `isUrgent`; `Bench? get bench`. `OrderCardForm` widget renders one card. These are today's per-order fields of `_NewOrderViewState`, moved, not rewritten.
  - The page keeps `List<OrderCardDraft> _cards` (starts with one), `int _active`, and the group choice `BundleChoice` (sealed: `none`, `newBundle`, `existing(OrderBundle)`). Header fields stay once: customer, branch, destination, recipient phone, delivery payer, group field, and the compensation section **only while there is one card and the group is `none`**. Turning compensation on hides the group field and stops auto-split: a mixed line shows today's `mixedBenchesMessage`.
  - Adding a product: `placeLine(...)`; a new index appends a card and shows the info line `'ستُحفظ كـ ${n} طلبيات في مجموعة واحدة'`; the second card switches the group from `none` to `newBundle`.
  - Each line row gets «نقل إلى…» listing `moveTargets(...)` as «الطلبية ${i + 1}» plus «طلبية جديدة». A card left empty by a move is removed. «+ إضافة طلبية» appends an empty card.
  - Save button label: one card → today's label; more → `'حفظ: ${n} طلبيات، مجموعة واحدة'`. Enabled when every card has lines and, where `vendorRequirementFor` says required, a vendor; artwork rules per card as today.
  - Save matrix (spec §7): one card + `none` → today's `TakeOrderCubit.submit(...)` (unchanged body); one card + `existing` → `submit(..., orderBundleId: id)`; otherwise → `TakeOrderCubit.submitBundle(bundleId: existing?.id, header: …, cards: …)`.
  - `TakeOrder.bodyOf(...)`: the per-order mapping inside today's `call` extracted into a static `BundledOrder bodyOf({…same per-order params…})`, reused by `call` and by the new `TakeOrderBundle` use case, so the rules (design fee only for in-house design, artwork omitted when nothing prints, the three charge fields together) live once.
  - `TakeOrderCubit.submitBundle(...)` emits `submitting`, then `bundleSuccess(OrderBundle)` or `failure`. The cubit creates one `clientToken` (32 hex chars from `Random.secure()`) per screen, reuses it on every retry until a success, and sends it only for a new bundle.
  - `TakeOrderState`: every per-order error getter takes `{int? card}` and reads `orders.$card.<field>` when `card != null`; new `String? cardError(int card)` reads `orders.$card`; `_renderedKey` also accepts the `orders\.\d+\.` forms of every rendered key and `orders\.\d+`.
  - After success: one order → as today; a bundle → `context.go(Routes.orderBundle(bundle.id))`.

- [ ] **Step 1: Write the failing tests:**
  - cubit: `submitBundle` success emits `[submitting, bundleSuccess]`; a 422 with `orders.1.vendor_id` → `vendorError(card: 1)` returns it and `vendorError(card: 0)` is null; a retry after `Failure.network` sends the **same** `clientToken`; adding to an existing bundle sends no token and no `customer_id`.
  - page: single card + group none → the repository receives `create(NewOrder)` whose JSON has no `order_bundle_id` (today's body); adding an outsourced product after an in-house one shows two cards and the «ستُحفظ كـ ٢ طلبيات…» line; «نقل إلى…» on an outsourced line lists only outsourced or empty cards plus «طلبية جديدة»; with compensation on, adding a mixed product shows `mixedBenchesMessage` and no second card; with `bundleId` the group field shows the bundle and cannot be changed.
- [ ] **Step 2: Run** `flutter.bat test test/features/orders/new_order_page_test.dart test/features/orders/take_order_bundle_cubit_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.** Move per-order state out of `_NewOrderViewState` into `OrderCardDraft` first, keep the existing tests green, then add cards.
- [ ] **Step 4: Run** the two files and the whole `test/features/orders`. Expected: PASS (all pre-existing tests unchanged).

### Task 14: Staff app gate and docs

- [ ] **Step 1:** `dart.bat run build_runner build`; restore any deleted generated file (Global Constraints).
- [ ] **Step 2:** `dart.bat format -l 100` on every changed or created Dart file (not the whole repo).
- [ ] **Step 3:** `flutter.bat analyze`. Expected: `No issues found!`
- [ ] **Step 4:** `flutter.bat test`. Expected: `All tests passed!`
- [ ] **Step 5:** Mark the spec's status line «built» and list for the owner, in the hand-over message, what to try on the phone: create a 3-order bundle with two vendors; move a line; a bad vendor shows on its card; ship two ready orders together from the bundle page; attach and detach from order detail.
