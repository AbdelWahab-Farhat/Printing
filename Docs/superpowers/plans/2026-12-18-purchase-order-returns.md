# Purchase Order Returns Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to
> implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.
>
> **Models (the owner's choice, 2026-12-18):** every **implementer** subagent runs on **Sonnet**
> (`model: "sonnet"`). Every **reviewer** (per-task spec/quality review and the final
> whole-branch review) runs on **Opus** (`model: "opus"`). Design questions that come up mid-build
> come back to the Opus session, not to an implementer.
>
> **No commits, no branches.** The owner commits by hand; several sessions share this working
> tree. Each task ends with a *suggested* commit message and stops. Never `git add -A`, never
> `git commit`, never `git checkout -b`. Precondition: the owner has checked out a fresh branch
> from `main` before Task 1 (today's branch `feat/home-dashboard` is unrelated).

**Goal:** Let a user return some or all received items of a purchase order to the vendor, take
them off the shelf from that order's own cost layers, and settle the money: lower the debt, or
record the vendor's cash refund into a drawer.

**Architecture:** A new `purchase_order_returns` document in the PurchaseOrder domain. Stock
leaves through a new `purchase_return` movement that draws N units from the arrival's own layers
(never FIFO). Money is two new `vendor_payments` types: `return` (written by the return, lowers
what is owed, no money) and `refund` (cash from the vendor into a drawer). The order's totals never
change; `VendorPaymentSummary` stays the one place the numbers are read.

**Tech Stack:** Laravel 12 / PHP 8.4 / PostgreSQL, bcmath money (`Support\Money`), Scramble for
OpenAPI. Flutter app with freezed + json_serializable, dartz `Either`, flutter_bloc, mocktail.

**Spec:** [Docs/purchase-orders/PURCHASE-ORDER-RETURNS.md](../../purchase-orders/PURCHASE-ORDER-RETURNS.md)
— read it in full before any task. Section numbers below (§4, §6…) refer to it.

## Global Constraints

- Code comments and doc comments: **English only**. User-facing strings: **Arabic**, inline.
- Money: bcmath strings, never floats. Amounts `decimal(14,2)` rounded with `Money::round`;
  quantities 3 dp; intermediate maths at scale 8.
- Stock only moves through `InventoryService::recordMovement()` (RULES.md §3).
- Every multi-row write in one `DB::transaction`; lock the order row (`lockForUpdate`) before
  reading what is returnable; lock the vendor row before any vendor-payment cap check.
- Domain refusals are `DomainException` subclasses with a `field`, like `VendorPaymentRefused`,
  so they render as 422 with a field error.
- `stock_movements.movement_type` is `string(20)`: new values `purchase_return`, `return_reversal`.
- Backend tests: `cd backend; php -d memory_limit=1G vendor/bin/phpunit <path>` — **foreground
  only, never two suites at once, never `php artisan migrate`** (RefreshDatabase migrates
  `printing_bags_test` itself).
- Frontend: Flutter SDK at `C:\Users\ONYX\dev\flutter\bin` (not on PATH). Codegen with the
  **unfiltered** `dart.bat run build_runner build --delete-conflicting-outputs`, then
  `git status --short frontend` and keep only the intended `.freezed.dart`/`.g.dart` changes
  (a filtered build deletes other generated files). Generated files are committed.
- Before a task is done: `vendor/bin/pint` on the files it touched; for endpoint tasks
  `php artisan scramble:analyze` clean.
- Commit messages (suggested only): English Conventional Commits, scope `purchase-orders` or
  `treasury`, per root CLAUDE.md.

## Review Focus

1. **Two returns at the same moment on the last units** — the second must be refused, not drive
   a layer negative. Pinned in Task 5 (`test_concurrent_returns_cannot_oversell_a_layer`, by
   locking the order row; assert via two sequential calls with the first committed and a direct
   assertion that the action re-reads under lock).
2. **A return after part of the shipment moved to another warehouse** — only the chosen
   warehouse's layers are drawn; returnables lists both warehouses. Pinned in Task 3 and Task 5.
3. **Decimal quantities and Arabic digits in the sheet** (`٢٠`, `2.5` for kilo items) — the app
   normalises with `Validators.toWesternDigits`, the server validates against the item's unit.
   Pinned in Task 10.
4. **Reversing a return whose vendor row was the only thing keeping a later payment legal** —
   reversing raises what is owed; never blocked by that, only by refunds. Pinned in Task 6.
5. **A double tap on "confirm return" / "record refund"** — same `client_token` → one record.
   Pinned in Task 5 and Task 7.

---

## File map

**Backend — create**
- `database/migrations/2026_12_18_100000_create_purchase_order_returns_tables.php`
- `database/migrations/2026_12_18_100100_add_returns_to_vendor_payments.php`
- `database/migrations/2026_12_18_100200_register_purchase_order_return_permission.php`
- `app/Domain/PurchaseOrder/Models/PurchaseOrderReturn.php`, `PurchaseOrderReturnItem.php`
- `app/Domain/PurchaseOrder/Enums/ReturnRefundMode.php`, `ReturnState.php`
- `app/Domain/PurchaseOrder/DTOs/CreatePurchaseReturnData.php`
- `app/Domain/PurchaseOrder/Exceptions/PurchaseReturnRefused.php`
- `app/Domain/PurchaseOrder/Support/VendorBillCostShares.php`
- `app/Domain/PurchaseOrder/Queries/PurchaseOrderReturnables.php`
- `app/Domain/PurchaseOrder/Actions/CreatePurchaseReturn.php`, `ReversePurchaseReturn.php`
- `app/Domain/Inventory/Actions/DrawArrivalStockBatches.php`
- `app/Domain/Inventory/Exceptions/NotEnoughOnArrivalLayers.php`
- `app/Application/Api/V1/Controllers/PurchaseOrderReturnController.php`
- `app/Application/Api/V1/Requests/PurchaseOrder/CreatePurchaseReturnRequest.php`, `ReversePurchaseReturnRequest.php`
- `app/Application/Api/V1/Resources/PurchaseOrderReturnResource.php`
- Tests: `tests/Feature/Inventory/PurchaseReturnStockTest.php`,
  `tests/Feature/Api/V1/PurchaseOrderReturnablesTest.php`,
  `tests/Feature/Api/V1/PurchaseOrderReturnTest.php`,
  `tests/Feature/Api/V1/PurchaseOrderReturnReversalTest.php`,
  `tests/Feature/Treasury/VendorReturnSummaryTest.php`,
  `tests/Feature/Treasury/VendorRefundTest.php`

**Backend — modify**
- `app/Domain/Inventory/Enums/MovementType.php`, `DTOs/StockMovementData.php`,
  `Actions/RecordStockMovement.php`, `Actions/ApplyStockChange.php`
- `app/Domain/PurchaseOrder/Enums/VendorPaymentType.php`, `Models/VendorPayment.php`,
  `Models/PurchaseOrder.php` (relation `returns()`, `auditTrailSubjects()`)
- `app/Domain/PurchaseOrder/Queries/VendorPaymentSummary.php`
- `app/Domain/PurchaseOrder/Actions/RecordVendorPayment.php`, `ReverseVendorPayment.php`,
  `PostVendorPaymentToPayable.php`, `PostVendorPayables.php`
- `app/Domain/PurchaseOrder/Exceptions/VendorPaymentRefused.php`
- `app/Domain/PurchaseOrder/PurchaseOrderService.php`
- `app/Domain/Treasury/Enums/MovementKind.php`, `Enums/Currency.php` (`dollarMovementKinds`)
- `app/Domain/Identity/Enums/PermissionName.php`
- `app/Domain/Audit/Enums/AuditSubject.php`, `AuditAttributeLabels.php`
- `app/Application/Api/V1/Requests/PurchaseOrder/StoreVendorPaymentRequest.php`
- `app/Application/Api/V1/Resources/PurchaseOrderResource.php`, `PurchaseOrderItemResource.php`
- `app/Application/Api/V1/Controllers/PurchaseOrderController.php` (`show` eager loads)
- `routes/api.php` (after the cost-refund routes, ~line 1149)
- `Docs/openapi.json` (generated), `Docs/BACKLOG.md`, the spec's status line

**Frontend — create**
- `lib/features/purchase_orders/models/purchase_order_returnables.dart`
- `lib/features/purchase_orders/presentation/widgets/return_to_vendor_sheet.dart`
- `lib/features/purchase_orders/presentation/widgets/purchase_order_returns.dart`
- Tests: `test/features/purchase_orders/purchase_order_returns_wire_test.dart`,
  `return_to_vendor_sheet_test.dart`, `purchase_order_returns_cubit_test.dart`,
  `test/features/treasury/vendor_refund_test.dart`

**Frontend — modify**
- `lib/features/purchase_orders/models/purchase_order.dart` (+ generated)
- `lib/features/purchase_orders/repositories/purchase_order_repository.dart`, `_impl.dart`
- `lib/features/purchase_orders/usecases/purchase_order_usecases.dart`
- `lib/features/purchase_orders/presentation/viewmodel/purchase_order_detail_cubit.dart`
- `lib/features/purchase_orders/presentation/views/purchase_order_detail_page.dart`
- `lib/core/network/api_endpoints.dart`, `lib/core/permissions/app_permission.dart`,
  `lib/core/di/injector.dart`
- `lib/features/treasury/models/vendor_payment.dart`,
  `repositories/treasury_repository.dart`, `_impl.dart`, `usecases/treasury_usecases.dart`,
  `presentation/widgets/purchase_order_payments_section.dart` and its cubit
- Every existing test that constructs `PurchaseOrderDetailCubit` or
  `PurchaseOrderPaymentsCubit` (new named args).

---

## Backend

### Task 1: Schema, enums, models, permission

**Files:** the three migrations; both models; `ReturnRefundMode`, `ReturnState`;
`MovementType`, `VendorPaymentType`, `MovementKind`, `Currency`, `PermissionName`,
`AuditSubject`, `AuditAttributeLabels`, `PurchaseOrder`.
Test: `tests/Feature/Api/V1/PurchaseOrderReturnTest.php` (schema part; later tasks add to it).

**Interfaces — Produces:**
- Tables per spec §9, plus on `purchase_order_return_items`: `arrival_movement_id` (FK
  `stock_movements`, the `purchase_arrival` movement drawn on) and `stock_movement_id` (FK, the
  `purchase_return` movement, nullable until written). `purchase_order_returns` has unique
  `(purchase_order_id, client_token)` where token not null, `CHECK (refund_amount >= 0)`, and
  `purchase_order_returns_reversal_is_whole` (`reversed_at` and `reversal_reason` both set or
  both null). Soft deletes like `purchase_order_cost_refunds`.
- `vendor_payments.purchase_order_return_id` nullable FK. Drop and re-add
  `vendor_payments_shape` with two new arms:
  `(type = 'return' AND method IS NULL AND treasury_account_id IS NULL AND reverses_payment_id IS NULL AND purchase_order_return_id IS NOT NULL)`
  and `(type = 'refund' AND method IS NOT NULL AND treasury_account_id IS NOT NULL AND reverses_payment_id IS NULL AND purchase_order_id IS NOT NULL)`.
  `down()` refuses while any `return`/`refund` row exists (pattern:
  `2026_10_01_100000_add_payable_accounts_to_treasury`).
- `enum ReturnRefundMode: string { ItemPrice='item_price'; WithCostShare='with_cost_share'; Custom='custom'; label() }`
  labels «سعر الصنف» · «سعر الصنف مع حصته من التكاليف» · «مبلغ آخر».
- `enum ReturnState: string { None='none'; Partial='partial'; Full='full' }`.
- `MovementType::PurchaseReturn='purchase_return'` (label «مرتجع للمورد», requiresSource true,
  requiresDestination false) and `MovementType::ReturnReversal='return_reversal'` (label
  «إلغاء مرتجع للمورد», requiresSource false, requiresDestination true). Add both to the
  `batchSource()` "never reached" arm.
- `VendorPaymentType::Return='return'` («مرتجع للمورد», owedSign −1),
  `VendorPaymentType::Refund='refund'` («استرداد من المورد», owedSign +1).
  `movesMoney()` true for `Payment` and `Refund`. New `isWrittenBySystem(): bool` — true for
  `Return`. `VendorPayment::isReversible()` returns false when `isWrittenBySystem()`.
- `MovementKind::VendorReturn='vendor_return'` («مرتجع للمورد»),
  `MovementKind::VendorRefund='vendor_refund'` («استرداد من المورد»); both added to
  `Currency::dollarMovementKinds()`.
- `PermissionName::ReturnPurchaseOrders='purchase_orders.return'`, label «إرجاع بضاعة للمورد»,
  in the «أوامر الشراء» group. Registration migration copies
  `2026_12_17_100100_register_print_schedule_permissions.php`.
- `AuditSubject::PurchaseOrderReturn='purchase_order_return'` (label «مرتجع أمر شراء») and
  `PurchaseOrderReturnItem`; label blocks in `AuditAttributeLabels`.
- Models: `PurchaseOrderReturn` (`Auditable`, `SoftDeletes`; casts `refund_mode`, `currency`,
  money `decimal:2`, `rate decimal:4`, dates; relations `purchaseOrder()`, `warehouse()`,
  `items()`, `recorder()`, `vendorPayment()` hasOne; `isReversed(): bool`).
  `PurchaseOrderReturnItem` (relations `purchaseReturn()`, `purchaseOrderItem()`, `stockItem()`).
  `PurchaseOrder::returns(): HasMany`; add both to `auditTrailSubjects()`.

- [ ] **Step 1: Write the failing tests** in `PurchaseOrderReturnTest`:
  `test_vendor_payment_shape_accepts_a_return_row_and_rejects_one_with_a_drawer` (insert via
  query builder; second insert throws `QueryException`),
  `test_vendor_payment_shape_rejects_a_refund_without_an_order`,
  `test_return_rows_are_not_reversible_by_hand` (`VendorPayment` of type `return` →
  `isReversible() === false`),
  `test_new_kinds_are_allowed_in_dollars` (`in_array(MovementKind::VendorRefund, Currency::dollarMovementKinds(), true)`).
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Api/V1/PurchaseOrderReturnTest.php` — expect FAIL (missing table/cases).
- [ ] **Step 3: Implement** everything in the Produces block.
- [ ] **Step 4: Run** the same test — PASS. Then run `tests/Feature/Treasury`. The frontend
  `permission_contract_test.dart` (find it with `git ls-files frontend/test | grep permission_contract`)
  **will fail until Task 9 adds the Dart case**; note it, don't fix here.
- [ ] **Step 5: Stop.** Suggested: `feat(purchase-orders): add the return tables, types and permission`

### Task 2: Draw N units from an arrival's own layers

**Files:** Create `Inventory/Actions/DrawArrivalStockBatches.php`,
`Inventory/Exceptions/NotEnoughOnArrivalLayers.php`. Modify `StockMovementData`,
`RecordStockMovement::moveBalances`, `ApplyStockChange`.
Test: `tests/Feature/Inventory/PurchaseReturnStockTest.php`.

**Interfaces — Produces:**
- `StockMovementData` gains a last constructor param `?int $drawsOnMovementId = null` (not
  persisted) and:
  - `public static function purchaseReturn(int $stockItemId, int $warehouseId, string $quantity, int $arrivalMovementId, int $referenceId, int $employeeId): self` (from = warehouse, to = null, `drawsOnMovementId = $arrivalMovementId`, `reversedMovementId = null`)
  - `public static function returnReversal(int $stockItemId, int $warehouseId, string $quantity, int $reversedMovementId, int $referenceId, int $employeeId): self` (to = warehouse)
- `ApplyStockChange::withdrawFromArrival(int $warehouseId, int $stockItemId, PricingUnit $unit, int $arrivalMovementId, string $quantity, int $stockMovementId): WarehouseStock` — locks the balance like `withdrawArrival`, calls the action, lowers `quantity`.
- `DrawArrivalStockBatches::__invoke(int $warehouseId, int $stockItemId, int $arrivalMovementId, string $quantity, int $stockMovementId): string` — returns the total quantity drawn. Layers: `warehouse_id`, `stock_item_id`, `stock_movement_id = $arrivalMovementId`, `quantity_remaining > 0`, ordered by `id`, `lockForUpdate`. Draws partially across layers, writes one `StockBatchConsumption` per layer touched (`unit_cost` = the layer's current `unit_cost`, `total_cost = Money::round(qty × unit_cost)`). **No "never drawn" guard, revalued layers allowed.** Throws `NotEnoughOnArrivalLayers(string $left)` (field `quantity`) if the layers hold less than asked.
- `moveBalances`: `PurchaseReturn` with `fromWarehouseId` → `withdrawFromArrival(...)`, return.
  `ReturnReversal` with `toWarehouseId` → `creditBack(...)` exactly like the `OrderReversal`
  branch **but without dispatching `StockCreditedBack`** (funded lines never get here).

- [ ] **Step 1: Write failing tests:**
  - `test_a_return_draws_only_the_named_arrival_layers` — two arrivals of the same item in one warehouse (older at 5, newer at 13); return 4 against the newer's movement → newer layer remaining −4, older untouched, consumption `total_cost = 52.00`.
  - `test_a_return_may_draw_a_layer_already_used_by_an_order` — fulfil 30 of 100 first, return 70 → OK, layer 0.
  - `test_a_return_beyond_the_layers_is_refused` — 10 left, ask 11 → `NotEnoughOnArrivalLayers`, nothing written.
  - `test_a_return_only_draws_in_its_own_warehouse` — transfer 40 to warehouse B, return 70 from A → refused; return 60 from A → OK.
  - `test_reversing_a_return_credits_the_same_layers` — return 20, then `returnReversal` → layer back to its prior remaining, balance restored, `StockBatchLedgerTest`-style invariant: Σ remaining = Σ received − Σ live consumption.
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Inventory/PurchaseReturnStockTest.php` — FAIL.
- [ ] **Step 3: Implement** the Produces block.
- [ ] **Step 4: Run** it — PASS; then `tests/Feature/Inventory` whole folder — PASS.
- [ ] **Step 5: Stop.** Suggested: `feat(inventory): draw a purchase return from its arrival's own layers`

### Task 3: What may be returned, and at what price

**Files:** Create `Support/VendorBillCostShares.php`, `Queries/PurchaseOrderReturnables.php`;
route + `PurchaseOrderReturnController::returnables`. Test:
`tests/Feature/Api/V1/PurchaseOrderReturnablesTest.php`.

**Interfaces — Produces:**
- `VendorBillCostShares::of(PurchaseOrder $order): array<int, string>` — stock item id → that
  line's total share (order currency, scale 8) of every additional cost that is in the order's
  currency **and not** `isPaidElsewhere()`. Planned costs (`stock_arrival_id` null) split by
  `base_total_cost` over all lines, arrival costs split by received base cost over the standing
  arrival's lines — **the same weights and `LargestRemainder` calls** as
  `AllocatePurchaseOrderAdditionalCosts` and `ReceivePurchaseOrder::splitArrivalCosts`; extract
  their weight helpers rather than copying.
- `PurchaseOrderReturnables::__invoke(PurchaseOrder $order): array` →
  ```
  ['currency' => 'LYD', 'refund_cap' => '1100.00',
   'warehouses' => [['id' => 3, 'name' => '…', 'lines' => [[
       'purchase_order_item_id' => 41, 'stock_item_id' => 9,
       'returnable_quantity' => '80.000', 'unit_price' => '10.000',
       'unit_cost_share' => '1.00000000', 'is_funded' => false ]]]]]
  ```
  `unit_price` = `base_unit_cost`; `unit_cost_share` = share ÷ `quantity_received`;
  `returnable_quantity` = Σ `quantity_remaining` of the standing arrival's layers for that line
  in that warehouse; only warehouses with something > 0. `is_funded` =
  `InvestorService::dealForSupply($order->id, $stockItemId) !== null`.
  `refund_cap` = `vendor_amount − credited − Σ refund_amount of standing returns`, floored at 0.
  Empty `warehouses` when the order is not `completed` or `predates_treasury`.
- Also `public function refundCap(PurchaseOrder $order): string` and
  `public function linesIn(PurchaseOrder $order, int $warehouseId): array<int, array>` (keyed by
  `purchase_order_item_id`), for Task 5 to call under its lock.
- `GET /purchase-orders/{purchase_order}/returnables` →
  `PurchaseOrderReturnController::returnables(PurchaseOrder $purchaseOrder): JsonResponse`,
  middleware `['can:purchase_orders.return', 'can:purchase_orders.view']`, name
  `purchase-orders.returnables`.

- [ ] **Step 1: Write failing tests** (arrange with the API like
  `PurchaseOrderReceiptReversalTest::receivedOrder`):
  - `test_the_spec_example_prices_a_bag_at_10_with_a_share_of_1` — 100 bags, base total 1,000, planned cost 100 on the vendor's bill, planned cost 200 paid from a drawer; received 100 → `unit_price 10.000`, `unit_cost_share` = `1.00000000`, `refund_cap 1100.00`.
  - `test_arrival_costs_on_the_vendor_bill_count_in_the_share`.
  - `test_a_dinar_cost_on_a_dollar_order_is_not_in_the_share`.
  - `test_returnable_follows_the_layers_per_warehouse` — 30 used, 40 moved to B → A 30, B 40.
  - `test_a_funded_line_is_flagged`.
  - `test_the_cap_subtracts_credits` — credit 110 → `refund_cap 990.00`.
  - `test_without_the_permission_it_is_forbidden` → 403.
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Api/V1/PurchaseOrderReturnablesTest.php` — FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — PASS; `php artisan scramble:analyze` clean.
- [ ] **Step 5: Stop.** Suggested: `feat(purchase-orders): show what an order can return and at what price`

### Task 4: The vendor summary knows about returns and refunds

**Files:** `Queries/VendorPaymentSummary.php`, `Actions/RecordVendorPayment.php`
(`guardNoAdvance` only), `Exceptions/VendorPaymentRefused.php`,
`Actions/PostVendorPaymentToPayable.php`, `Actions/PostVendorPayables.php`.
Test: `tests/Feature/Treasury/VendorReturnSummaryTest.php`.

**Interfaces — Produces:**
- `forPurchaseOrder()` adds `returned`, `refunded`, `refund_due` (strings, 2 dp);
  `remaining = total − paid − credited − returned + refunded` (may be negative);
  `refund_due = max(0, −remaining)`; `payable_up_to` never below 0.
- `forVendor()` adds `returned`, `refunded`; `owed = ordered + opening_debt − paid − credited − returned + refunded`.
- `public function refundsDue(int $vendorId, Currency $currency): array<int, string>` — order id → refund due, only orders with due > 0.
- `VendorPaymentRefused::refundDueFirst(string $code, string $due)` → «لنا عند المورد {$due} على أمر الشراء {$code} — سجّل الاسترداد أولاً», field `amount`. `guardNoAdvance` throws it instead of `exceedsOwed` when `refundsDue()` is non-empty (names the oldest order).
- `GET /vendors/{vendor}/payments` summary gains `refunds_due: [{purchase_order_id, amount}]`
  from `refundsDue()` (per currency, like the rest of that summary).
- `PostVendorPaymentToPayable` match: `Return => [In, VendorReturn, 'مرتجع للمورد…']`, `Refund => [Out, VendorRefund, 'استرداد من المورد…']`. `PostVendorPayables` `whereIn` includes both.

- [ ] **Step 1: Write failing tests** (insert `return` rows directly with the factory; Task 5 writes them for real):
  - `test_a_return_on_an_unpaid_order_lowers_remaining` — 1,300 owed, 500 paid, return 200 → remaining `600.00`, refund_due `0.00`.
  - `test_a_return_on_a_paid_order_makes_a_refund_due` — paid 1,300, return 200 → remaining `-200.00`, refund_due `200.00`.
  - `test_mixed_case` — paid 1,200, return 200 → refund_due `100.00`.
  - `test_paying_another_order_is_capped_with_the_refund_due_message` — spec §6 two-order example: POST payment 500 on B → 422, message contains `سجّل الاسترداد أولاً` and A's id; 300 → 201.
  - `test_paying_a_returned_order_is_refused` — paid order with refund due: any payment on it → 422.
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Treasury/VendorReturnSummaryTest.php` — FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** it, then `tests/Feature/Treasury` folder — PASS.
- [ ] **Step 5: Stop.** Suggested: `feat(treasury): count returns and refunds in what a vendor is owed`

### Task 5: Create a return

**Files:** Create `DTOs/CreatePurchaseReturnData.php`, `Exceptions/PurchaseReturnRefused.php`,
`Actions/CreatePurchaseReturn.php`, `Requests/PurchaseOrder/CreatePurchaseReturnRequest.php`,
`Resources/PurchaseOrderReturnResource.php`. Modify `PurchaseOrderService` (+ `find()` eager
loads `returns.items.stockItem`, `returns.recorder`, `returns.warehouse`),
`PurchaseOrderController::show`, `PurchaseOrderResource`, `PurchaseOrderItemResource`,
controller `store`, routes. Test: `tests/Feature/Api/V1/PurchaseOrderReturnTest.php`.

**Interfaces:**
- Consumes: Task 2 `StockMovementData::purchaseReturn`; Task 3 `PurchaseOrderReturnables::linesIn`, `refundCap`; Task 4 summary.
- Produces:
  - `final readonly class CreatePurchaseReturnData { __construct(int $warehouseId, array $lines /* purchase_order_item_id => qty string */, ReturnRefundMode $mode, ?string $amount, string $reason, Carbon $returnedAt, int $recordedBy, ?string $clientToken); static fromArray(array $validated, int $actorId): self }`
  - `PurchaseOrderService::createReturn(PurchaseOrder $order, CreatePurchaseReturnData $data): PurchaseOrderReturn`
  - `PurchaseReturnRefused` factories (each with a field): `notReceived()` (`status`),
    `predatesTreasury()`, `lineNotOnOrder(int $id)` (`lines`), `lineFunded(string $item)`
    (`lines`), `moreThanOnShelf(string $item, string $left)` (`lines`), `nothingToReturn()`
    (`lines`), `amountAboveCap(string $cap)` (`amount`), `alreadyReversed()`,
    `refundDependsOnIt(string $refunded)`.
  - `POST /purchase-orders/{purchase_order}/returns` → `PurchaseOrderReturnController::store`,
    middleware `['can:purchase_orders.return', 'can:purchase_orders.view']`, name
    `purchase-orders.returns.store`; 201 with `PurchaseOrderResource` of `find()`, message
    «تم تسجيل المرتجع بنجاح».
  - `PurchaseOrderResource` adds `returns` (`PurchaseOrderReturnResource::collection`, when
    loaded), `return_state`, `can_return` (completed ∧ ¬predates_treasury ∧ Σ returned <
    Σ received). `PurchaseOrderItemResource` adds `quantity_returned` (Σ standing return lines).
  - `PurchaseOrderReturnResource`: `id, warehouse{id,name}, refund_mode, refund_mode_label,
    refund_amount, stock_value, lost_value, rate, reason, returned_at, recorded_by_name,
    is_reversed, reversal_reason, items[{purchase_order_item_id, stock_item_id,
    stock_item_name, quantity, refund_amount}]`.

**The action, in order** (one transaction): idempotency by `client_token` (return the existing
return) → `guardNotLocked(returnedAt)` → lock the order row → refuse not `completed` /
`predates_treasury` → `linesIn()` under the lock, refuse unknown/funded/over-shelf lines and all
zero → refund per line by mode (`ItemPrice`: `qty × unit_price`; `WithCostShare`:
`qty × (unit_price + unit_cost_share)`; each `Money::round` per line) → `Custom`: total =
`amount`, split over lines by their `WithCostShare` value with `LargestRemainder`; refuse if
`amount` > Σ `WithCostShare` → whole refund lowered to `refundCap()` if above it (custom above
the cap is refused instead, `amountAboveCap`) → save return + lines → one
`purchase_return` movement per line (`referenceId` = return id) → `stock_value` = Σ
consumption `total_cost` → `rate` = `arrival_rate` on a dollar order → `lost_value =
stock_value − refund (× rate)` → if refund > 0: `vendor_payments` row type `return`
(amount, currency, `purchase_order_id`, `purchase_order_return_id`, `paid_at = returnedAt`)
posted `In · VendorReturn` on `payableForVendor(…, currency)`.

- [ ] **Step 1: Write failing tests:**
  - `test_partial_return_of_one_line` — spec example, return 20 at item price → 201; return `refund_amount 200.00`, `stock_value 260.00`, `lost_value 60.00`; shelf 80; payable lowered by 200; `return_state partial`.
  - `test_with_cost_share_refunds_220`.
  - `test_custom_amount_is_split_over_two_lines` and `test_custom_above_the_billed_value_is_refused` (field `amount`).
  - `test_the_cap_lowers_the_refund_after_a_credit` — credit 110, return all 100 → refund `990.00`.
  - `test_over_shipped_units_return_but_the_refund_stops_at_the_bill` — 120 received of 100 → refund `1000.00`.
  - `test_two_returns_until_nothing_is_left_then_refused` → third 422, `return_state full`.
  - `test_units_already_used_cannot_be_returned` (field `lines`).
  - `test_a_funded_line_is_refused`; `test_an_order_that_predates_the_treasury_is_refused`; `test_an_order_not_completed_is_refused`.
  - `test_receipt_reversal_is_refused_after_a_return` (existing endpoint → 422).
  - `test_a_dollar_order_refunds_dollars_and_measures_loss_in_dinars` — arrival_rate 7 → `rate 7.0000`, refund in USD on the dollar payable.
  - `test_the_same_client_token_makes_one_return`.
  - `test_concurrent_returns_cannot_oversell_a_layer` — return 80, then another 80 with a new token → 422 (layers re-read under the order lock).
  - `test_without_the_permission_it_is_forbidden` → 403.
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Api/V1/PurchaseOrderReturnTest.php` — FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** it — PASS; then `tests/Feature/Api/V1` files matching `PurchaseOrder` — PASS; `scramble:analyze` clean.
- [ ] **Step 5: Stop.** Suggested: `feat(purchase-orders): return received goods to the vendor`

### Task 6: Reverse a return

**Files:** Create `Actions/ReversePurchaseReturn.php`,
`Requests/PurchaseOrder/ReversePurchaseReturnRequest.php` (rules as
`ReversePurchaseOrderReceiptRequest`). Modify service, controller, routes.
Test: `tests/Feature/Api/V1/PurchaseOrderReturnReversalTest.php`.

**Interfaces — Produces:**
- `PurchaseOrderService::reverseReturn(PurchaseOrder $order, PurchaseOrderReturn $return, string $reason, int $actorId): PurchaseOrderReturn`
- `POST /purchase-orders/{purchase_order}/returns/{return}/reversal` (`scopeBindings`, same
  middleware, name `purchase-orders.returns.reversal`) → 200 with `PurchaseOrderResource`,
  message «تم إلغاء المرتجع».

**The action:** lock order, lock return; refuse `alreadyReversed()`; `guardNotLocked(now())`;
compute `remaining` after reversal = current `remaining + return amount`; refuse
`refundDependsOnIt($refunded)` when `refunded > max(0, −remaining_after)`; per line
`StockMovementData::returnReversal(…, reversedMovementId: line.stock_movement_id)`; reverse
the vendor row (create `Reversal` row with `reverses_payment_id`, then
`treasury->reverseSource(...)`, as `ReverseVendorPayment` does); stamp `reversed_at/by/reason`.

- [ ] **Step 1: Write failing tests:** `test_reversing_puts_stock_back_on_the_same_layers_and_restores_the_debt`; `test_a_second_reversal_is_refused`; `test_refused_while_a_refund_depends_on_it` (paid order, return 200, refund 200 → 422; reverse the refund → reversal OK); `test_reversing_is_allowed_after_a_later_payment` (Review Focus 4: unpaid order, return 200, pay the new remaining in full, reverse → OK, remaining back to 200); `test_without_the_permission_it_is_forbidden`.
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Api/V1/PurchaseOrderReturnReversalTest.php` — FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — PASS.
- [ ] **Step 5: Stop.** Suggested: `feat(purchase-orders): reverse a return to the vendor`

### Task 7: Record the vendor's cash refund

**Files:** `RecordVendorPayment`, `ReverseVendorPayment`, `VendorPaymentRefused`,
`StoreVendorPaymentRequest`. Test: `tests/Feature/Treasury/VendorRefundTest.php`.

**Interfaces — Produces:**
- `StoreVendorPaymentRequest`: `type` in `payment, opening_debt, credit, refund`; `method` and
  `treasury_account_id` required for `refund` (not excluded); `purchase_order_id`
  `required_if:type,refund`.
- `RecordVendorPayment` for `Refund`: requires an order (`VendorPaymentRefused::refundNeedsOrder()`, field `purchase_order_id`); skips `guardNoAdvance`; under the vendor lock refuses `amount > refund_due` with `VendorPaymentRefused::refundExceedsDue(string $code, string $due)` («المسترد على أمر الشراء {$code} لا يتجاوز {$due}», field `amount`); account via `accountFor(method, actorId, chosenId, incoming: true, currency: $currency)`; `guardAfterCheckpoint`; **no** `guardCanSpend`; posts drawer `In · VendorRefund` (counterpart payable) and payable `Out · VendorRefund` (counterpart drawer).
- `ReverseVendorPayment` for a `Refund`: `guardCanSpend` on the drawer for the amount (money leaves it).
- Response unchanged (`VendorPaymentResource`).

- [ ] **Step 1: Write failing tests:** `test_a_refund_brings_cash_into_the_drawer_and_clears_the_due` (drawer +200, payable back to 0, `refund_due 0.00`); `test_a_refund_in_parts`; `test_a_refund_above_the_due_is_refused`; `test_a_refund_without_an_order_is_refused`; `test_a_dollar_refund_lands_in_a_dollar_drawer`; `test_reversing_a_refund_needs_the_money_in_the_drawer`; `test_the_same_client_token_records_one_refund`; `test_after_the_refund_the_other_order_can_be_paid_in_full` (spec §6 two-order example ends at 500 allowed).
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Treasury/VendorRefundTest.php` — FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** it, then `tests/Feature/Treasury` folder, then `tests/Feature/Investors` (they read vendor payments) — PASS.
- [ ] **Step 5: Stop.** Suggested: `feat(treasury): record a vendor's cash refund into a drawer`

### Task 8: Backend gate and docs

- [ ] **Step 1:** `vendor/bin/pint` on every touched PHP file; `php artisan scramble:analyze` clean.
- [ ] **Step 2:** `composer spec` (writes `Docs/openapi.json`); check the diff only adds the new paths/fields.
- [ ] **Step 3:** Run, one at a time, foreground: `tests/Feature/Api`, `tests/Feature/Inventory`, `tests/Feature/Treasury`, `tests/Feature/Investors`, `tests/Feature/Audit`. All PASS; report counts.
- [ ] **Step 4:** Spec status line → «Implemented (backend)». `Docs/BACKLOG.md`: new entry «إرجاع بضاعة ممولة للصندوق» (returning funded lines, money back to the fund — spec §12), plus the other §12 items.
- [ ] **Step 5: Stop.** Suggested: `docs(purchase-orders): document purchase returns and regenerate the spec`

## App

### Task 9: Models, repository, use cases, permission

**Files:** `purchase_order.dart`, new `purchase_order_returnables.dart`, repository + impl,
`purchase_order_usecases.dart`, `api_endpoints.dart`, `app_permission.dart`, `injector.dart`,
`vendor_payment.dart`, treasury repository + impl + use cases.
Test: `test/features/purchase_orders/purchase_order_returns_wire_test.dart`,
`test/features/treasury/vendor_refund_test.dart` (wire part).

**Interfaces — Produces:**
- `PurchaseOrder` gains `@Default([]) List<PurchaseOrderReturn> returns`,
  `@JsonKey(name: 'return_state') @Default('none') String returnState`,
  `@JsonKey(name: 'can_return') @Default(false) bool canReturn`; getters
  `isPartlyReturned`, `isFullyReturned`. `PurchaseOrderItem` gains
  `@JsonKey(name: 'quantity_returned') @Default('0') String quantityReturned`.
- `@freezed PurchaseOrderReturn` (fields = `PurchaseOrderReturnResource`, modelled on
  `PurchaseOrderCostRefund`) and `PurchaseOrderReturnLine`.
- `purchase_order_returnables.dart`: `@freezed PurchaseOrderReturnables { currency, refundCap, List<ReturnableWarehouse> warehouses }`, `ReturnableWarehouse { id, name, List<ReturnableLine> lines }`, `ReturnableLine { purchaseOrderItemId, stockItemId, returnableQuantity, unitPrice, unitCostShare, isFunded }`.
- `PurchaseOrderEndpoints.returnables(id)` = `/purchase-orders/$id/returnables`, `returns(id)`, `returnReversal(id, returnId)`.
- Repository:
  ```
  Future<Either<Failure, PurchaseOrderReturnables>> returnables(int purchaseOrderId);
  Future<Either<Failure, PurchaseOrder>> createReturn(int purchaseOrderId, {required int warehouseId, required List<ReturnedLine> lines, required String refundMode, String? amount, required String reason, required String clientToken});
  Future<Either<Failure, PurchaseOrder>> reverseReturn(int purchaseOrderId, int returnId, {required String reason});
  ```
  `class ReturnedLine { const ReturnedLine({required this.purchaseOrderItemId, required this.quantity}); Map<String, dynamic> toJson(); }` beside `ReceivedLine`.
- Use cases `GetReturnables`, `ReturnToVendor` (quantities through `_number`, drops non-positive, `amount` through `_number`, reason `.trim()`), `ReverseReturn`; registered in `_registerPurchaseOrders()`.
- `AppPermission.returnPurchaseOrders('purchase_orders.return', 'إرجاع بضاعة للمورد')`.
- `VendorPayment`: `isReturn`, `isRefund`. `PurchaseOrderPayments`: `returned`, `refunded`,
  `refundDue` (default `'0.00'`); `settles` counts `return`; `withPayment` handles `refund`.
- `TreasuryRepository.refundFromVendor({required int vendorId, required int purchaseOrderId, required String amount, required String method, required int accountId, String? reference, String? notes, String? clientToken})` → POST with `'type': 'refund'`; use case `RefundFromVendor`.

- [ ] **Step 1: Write failing wire tests** (capturing-interceptor style of `purchase_order_wire_test.dart`): `createReturn` posts to `/purchase-orders/7/returns` with `{'warehouse_id':3,'lines':[{'purchase_order_item_id':41,'quantity':'20'}],'refund_mode':'item_price','reason':'لون خطأ','client_token':…}` and no `amount` key; `ReturnToVendor` turns `'٢٠'` into `'20'` and drops a `'0'` line; `refundFromVendor` posts `type: refund`; `PurchaseOrder.fromJson` reads `returns`, `return_state`, `can_return`; `PurchaseOrderPayments.fromJson` reads `refund_due`.
- [ ] **Step 2: Run** `C:\Users\ONYX\dev\flutter\bin\flutter.bat test test/features/purchase_orders/purchase_order_returns_wire_test.dart` — FAIL.
- [ ] **Step 3: Implement**, then unfiltered build_runner and the `git status` check from Global Constraints.
- [ ] **Step 4: Run** the wire tests and `permission_contract_test.dart` (contract now PASS) — PASS.
- [ ] **Step 5: Stop.** Suggested: `feat(purchase-orders): add the app's return and refund models and calls`

### Task 10: The return sheet and the returns list

**Files:** new `return_to_vendor_sheet.dart`, `purchase_order_returns.dart`; modify
`purchase_order_detail_cubit.dart`, `purchase_order_detail_page.dart`, `injector.dart`, and the
existing tests that build the cubit. Tests: `return_to_vendor_sheet_test.dart`,
`purchase_order_returns_cubit_test.dart`.

**Interfaces:**
- Consumes: Task 9 use cases.
- Produces:
  - Cubit gains required named args `getReturnables`, `returnToVendorUseCase`, `reverseReturnUseCase`; methods `Future<Either<Failure, PurchaseOrderReturnables>> returnables()`, `Future<Failure?> returnToVendor({...same as the use case})` and `Future<Failure?> reverseReturn(int returnId, {required String reason})`, both through `_write`.
  - `Future<bool?> showReturnToVendorSheet({required BuildContext context, required PurchaseOrder order, required PurchaseOrderReturnables returnables, required Future<Failure?> Function(ReturnDraft draft) onConfirm})` — the reverse-receipt sheet pattern (stays open on failure, pops `true` on success). Layout per spec §11 sketch: warehouse dropdown (only if > 1), one box per line with «متاح للإرجاع» and «الكل», funded lines greyed with «ممول — لا يُرجَع», three-way refund choice with live totals, stock value and loss, reason (required, min 3). Keys: `return-line-<itemId>`, `return-mode-<mode>`, `return-amount`, `return-reason`, `return-confirm`. The preview uses the same per-line rounding as the server; the server's figure is authoritative.
  - `ReturnDraft { warehouseId, Map<int, String> quantities, String refundMode, String? amount, String reason, String clientToken }` — `clientToken = uuidV4()` made once when the sheet opens.
  - `PurchaseOrderReturnsSection({required PurchaseOrder order, required Future<void> Function(PurchaseOrderReturn) onReverse})` modelled on `cost_refunds.dart`: date, lines, refund and its mode label, loss, reason, who, struck-through when reversed; «إلغاء المرتجع» per standing row behind `AppPermission.returnPurchaseOrders`.
  - Page: `AppAction(label: 'إرجاع للمورد', icon: AppIcons.undo, tone: AppActionTone.warning, permission: AppPermission.returnPurchaseOrders, onTap: _returnToVendor)` when `order.canReturn`; the handler loads returnables, opens the sheet, then `context.showSuccess('تم تسجيل المرتجع')`. Badge «مرتجع جزئي» / «مرتجع بالكامل» in the header. Line rows show returned quantity when > 0. `PurchaseOrderPaymentsSection` gets `key: ValueKey(order.returns.map((r) => '${r.id}:${r.isReversed}').join(','))` so it reloads after a return.

- [ ] **Step 1: Write failing tests:** cubit — `returnToVendor` success reloads (`verify(...purchaseOrder(7)).called(2)`), failure returns the `Failure` and keeps `ready`. Sheet — caps a line at its returnable quantity («الكل» fills it), Arabic digits `٢٠` accepted, `item_price`/`with_cost_share` previews show `200.00`/`220.00` for the spec example, a funded line has no input, empty reason blocks confirm, a 422 keeps the sheet open showing the message.
- [ ] **Step 2: Run** `C:\Users\ONYX\dev\flutter\bin\flutter.bat test test/features/purchase_orders` — new tests FAIL.
- [ ] **Step 3: Implement**; build_runner if the state changed; fix the existing tests' cubit constructors.
- [ ] **Step 4: Run** `test/features/purchase_orders` — all PASS.
- [ ] **Step 5: Stop.** Suggested: `feat(purchase-orders): return items to the vendor from the order page`

### Task 11: Refund due in the payments section

**Files:** `purchase_order_payments_section.dart`, its cubit, `injector.dart`, existing payments
tests. Test: `test/features/treasury/vendor_refund_test.dart` (widget/cubit part).

**Interfaces — Produces:**
- `PurchaseOrderPaymentsCubit` gains `required RefundFromVendor refundFromVendor` and `Future<Failure?> refund({required String amount, required String method, required int accountId, String? reference, String? notes, String? clientToken})`; on success reloads (`load()`), since `refund_due` and `remaining` both move.
- Figures card: lines «المرتجع» (`returned`, when > 0) beside «المدفوع» and «خصم من المورد»; when `refundDue > 0` the emphasis becomes («للاسترداد من المورد», refundDue) instead of «المتبقي للمورد».
- Button `AppButton.tonal(label: 'تسجيل استرداد', …)` only when `refundDue > 0` and `recordVendorPayments`; «دفعة للمورد» and «خصم من المورد» hidden while a refund is due. Opens `_RefundForm` (copy of `_PayVendorForm`): amount pre-filled with `refundDue`, `TreasuryAccountPicker(incoming: true, currency: …)`, same dollar method rule.
- Payment history shows `return` and `refund` rows with their labels; `return` rows have no reverse action.
- The vendor's account section (`VendorAccountSection`) lists `refunds_due` as
  «لنا عند المورد {amount} على أمر الشراء {id}», each tappable to the order, so a capped payment
  elsewhere explains itself.

- [ ] **Step 1: Write failing tests:** refund due shows the emphasis and the button; pay/credit buttons hidden then; the form posts the drawer and pre-filled amount; a 422 `amount` error shows under the field; a `return` row has no reverse button.
- [ ] **Step 2: Run** `C:\Users\ONYX\dev\flutter\bin\flutter.bat test test/features/treasury` — new tests FAIL.
- [ ] **Step 3: Implement**; fix existing cubit constructors in tests.
- [ ] **Step 4: Run** `test/features/treasury` and `test/features/purchase_orders` — PASS; `flutter.bat analyze` clean for touched files.
- [ ] **Step 5: Stop.** Suggested: `feat(treasury): record a vendor refund from the order page`

### Task 12: Whole-branch review (Opus)

- [ ] **Step 1:** Dispatch the final reviewer on **Opus** with the spec, this plan and
  `git diff main --stat` + the diff. Ask specifically about: money signs on the payable
  (Task 4/7), the order lock in Task 5, the share split agreeing with `vendor_amount`, and the
  Review Focus list.
- [ ] **Step 2:** Fix what it confirms (Sonnet implementer), rerun the affected suites.
- [ ] **Step 3: Stop.** Hand the owner the list of changed files and the suggested commit
  messages, grouped server/app.
