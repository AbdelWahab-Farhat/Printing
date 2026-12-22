# Cash refund in the same step as a purchase return: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The return sheet lets the user record the vendor's cash refund now, into a chosen drawer,
in the same request as the return, or leave it for later as today.

**Architecture:** `POST /purchase-orders/{id}/returns` takes an optional `cash_refund` block.
`CreatePurchaseReturn` records the return, then calls the existing `RecordVendorPayment` with
`type = refund` inside its own transaction, so both stand or neither does. `returnables` also
answers the order's `remaining`, so the sheet can show the cash the return will make due.

**Tech Stack:** Laravel 12 / PHPUnit (backend), Flutter + bloc + freezed (frontend).

**Spec:** [Docs/superpowers/specs/2026-12-19-return-refund-now-design.md](../specs/2026-12-19-return-refund-now-design.md)

## Global Constraints

- Code comments in English only; user-facing strings in Arabic (CLAUDE.md).
- No commits and no branches: leave every change uncommitted; the user commits (memory).
- Backend tests: `php -d memory_limit=1G vendor/bin/phpunit <path>` from `backend/`, foreground,
  one suite at a time. Never `php artisan migrate`.
- Flutter SDK: `C:\Users\ONYX\dev\flutter\bin\flutter.bat` / `dart.bat` (not on PATH).
- build_runner: **no `--build-filter`**. After a run, `git status --short frontend | grep "^ D"`
  must be empty, and only `purchase_order_returnables.freezed.dart` / `.g.dart` may change among
  generated files. Other generated files are already modified by another session: do not revert
  or touch them.
- Cash due after the return = `max(0, -(remaining - refund))`; `remaining` may already be negative.
- The refund is dated `returned_at`, in the order's currency, through `accountFor(..., incoming: true)`.

## Review Focus

1. **A refund refused after the return was written** (locked drawer checkpoint, inactive account,
   wrong currency): the whole request is refused and **no return is saved**. Test in Task 1.
2. **Double tap with `cash_refund`**: the same `client_token` gives one return and one refund row,
   not two refunds. Test in Task 1.
3. **Partly paid order** (owed 1,300, paid 1,200, return 200): the cash due is 100. Asking 200 is
   refused with the refund-exceeds-due message and nothing is saved. Test in Task 1; the sheet
   shows 100 (Task 2).
4. **User without `vendors.payments.record`** sending `cash_refund`: 403, nothing saved. The sheet
   hides the choice for them. Tests in Tasks 1 and 2.
5. **Quantities or mode changed after choosing «الآن»**: the amount box follows the new cash due
   while the user has not typed in it, and the choice disappears if the due drops to zero.
   Test in Task 2.

---

### Task 1: Server: `cash_refund` on the return, `remaining` on returnables

**Files:**
- Modify: `backend/app/Application/Api/V1/Requests/PurchaseOrder/CreatePurchaseReturnRequest.php`
- Modify: `backend/app/Domain/PurchaseOrder/DTOs/CreatePurchaseReturnData.php`
- Modify: `backend/app/Domain/PurchaseOrder/Actions/CreatePurchaseReturn.php`
- Modify: `backend/app/Domain/PurchaseOrder/Queries/PurchaseOrderReturnables.php`
- Modify: `backend/app/Application/Api/V1/Controllers/PurchaseOrderReturnController.php` (doc comment only)
- Create: `backend/tests/Feature/Api/V1/PurchaseOrderReturnCashRefundTest.php`
- Modify: `Docs/purchase-orders/PURCHASE-ORDER-RETURNS.md`, `Docs/openapi.json`

**Interfaces:**
- Consumes: `RecordVendorPayment::__invoke(Vendor, VendorPaymentData, ?User): VendorPayment`;
  `VendorPaymentSummary::forPurchaseOrder(PurchaseOrder)['remaining']`.
- Produces:
  - Request body: `cash_refund` (nullable object): `method` (required with it,
    `PaymentMethod` except `wallet`), `treasury_account_id` (required, integer, exists, not
    deleted), `amount` (required, `decimal:0,2`, `min:0.01`), `reference` (nullable, max 100).
  - `CreatePurchaseReturnData::$cashRefund` of type `?ReturnCashRefund`, a new
    `final readonly class ReturnCashRefund { PaymentMethod $method; int $treasuryAccountId;
    string $amount; ?string $reference; }` in the same DTOs folder.
  - `returnables` JSON gains `"remaining": string|null` (the summary's figure, before any new
    return).

- [ ] **Step 1: Write the failing tests** in `PurchaseOrderReturnCashRefundTest`. Reuse the
  order/stock setup of `PurchaseOrderReturnTest` (copy its private helpers; do not make them
  shared). PO in dinars, vendor amount 1,000, one line of 100 units at 10.
  - `test_returnables_answers_the_remaining`: paid 1,000 → `remaining` `"0.00"`; unpaid →
    `"1000.00"`.
  - `test_a_return_with_cash_refund_records_both_and_fills_the_drawer`: paid 1,000, return 20
    units `item_price` with `cash_refund {method: cash, treasury_account_id: drawer, amount: 200}`
    → 201; one `return` row of 200 and one `refund` row of 200 on drawer with `paid_at` equal to
    the return's `returned_at`; drawer balance +200; summary `refund_due` `"0.00"`.
  - `test_part_now_leaves_the_rest_due`: same, `amount: 50` → `refund_due` `"150.00"`.
  - `test_a_partly_paid_order_allows_only_the_overpaid_part`: billed 1,000, paid 900, return
    20 units (200) → asking `amount: 200` is 422 on `amount`, `purchase_order_returns` count 0,
    stock unchanged; asking `amount: 100` → 201 and `refund_due` `"0.00"`.
  - `test_a_refused_refund_saves_no_return`: `treasury_account_id` of an inactive account → 422,
    no `purchase_order_returns` row, no `vendor_payments` rows added, stock unchanged.
  - `test_the_same_client_token_makes_one_return_and_one_refund`: post twice with the same token
    → one return, one refund row.
  - `test_cash_refund_without_the_payments_permission_is_forbidden`: user with
    `purchase_orders.return` and `purchase_orders.view` only → 403, nothing saved; the same body
    without `cash_refund` → 201.
  - `test_a_dollar_order_needs_a_dollar_account`: USD order, dinar drawer → 422 on
    `treasury_account_id`, nothing saved.

- [ ] **Step 2: Run them to see them fail**

  Run: `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Api/V1/PurchaseOrderReturnCashRefundTest.php`
  Expected: FAIL (`remaining` missing, `cash_refund` ignored).

- [ ] **Step 3: Implement**
  - Request: the rules above under `cash_refund.*`; `authorize()` returns true unless
    `cash_refund` is present and the user cannot `PermissionName::RecordVendorPayments->value`.
    Arabic messages in the style of `StoreVendorPaymentRequest`.
  - DTO: `fromArray` builds `ReturnCashRefund` when `cash_refund` is present; amount through
    `Money::round(...)` like `VendorPaymentData::fromArray`.
  - Action: when `cashRefund` is set, after the `lowerTheDebt` branch (a zero refund leaves
    nothing due, and `RecordVendorPayment`'s own guard refuses it), call `RecordVendorPayment` with
    `VendorPaymentData(type: Refund, amount, method, purchaseOrderId: order id,
    treasuryAccountId, reference, paidAt: $data->returnedAt, notes: $data->reason,
    clientToken: null, currency: $order->currency)` and the actor
    `User::query()->findOrFail($data->recordedBy)`. Idempotency comes from the return's own
    token: a replay returns before this point. Postgres row locks are re-entrant inside the same
    transaction, so the vendor lock taken again by `RecordVendorPayment` does not wait.
    Update the class doc comment: "no money moves" becomes "no money moves unless the request
    carries `cash_refund`".
  - Returnables: `'remaining' => $this->summary->forPurchaseOrder($order)['remaining']`; update the
    `@return` shape.

- [ ] **Step 4: Run the new tests and the existing return suites**

  Run: `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Api/V1/PurchaseOrderReturnCashRefundTest.php`
  then the same for `PurchaseOrderReturnTest.php`, `PurchaseOrderReturnablesTest.php`,
  `PurchaseOrderReturnReversalTest.php`, one at a time.
  Expected: all PASS.

- [ ] **Step 5: Docs.** PURCHASE-ORDER-RETURNS.md: a short section "Refund in the same step"
  (the rule, the permission, the date, atomicity), and `remaining` in the returnables answer.
  `Docs/openapi.json`: `cash_refund` on the returns POST body and `remaining` on returnables.
  Leave uncommitted.

### Task 2: App: «لاحقاً / الآن» on the return sheet

**Files:**
- Modify: `frontend/lib/features/purchase_orders/models/purchase_order_returnables.dart` (+ regenerated `.freezed.dart`, `.g.dart`)
- Modify: `frontend/lib/features/purchase_orders/presentation/widgets/return_to_vendor_sheet.dart`
- Modify: `frontend/lib/features/purchase_orders/presentation/views/purchase_order_detail_page.dart`
- Modify: `frontend/lib/features/purchase_orders/presentation/viewmodel/purchase_order_detail_cubit.dart`
- Modify: `frontend/lib/features/purchase_orders/usecases/purchase_order_usecases.dart`
- Modify: `frontend/lib/features/purchase_orders/repositories/purchase_order_repository.dart`, `purchase_order_repository_impl.dart`
- Test: `frontend/test/features/purchase_orders/return_to_vendor_sheet_test.dart`, `purchase_order_returns_wire_test.dart`

**Interfaces:**
- Consumes: Task 1's `remaining` and `cash_refund` body.
- Produces:
  - `PurchaseOrderReturnables.remaining`: `@JsonKey(name: 'remaining') String? remaining`.
  - `class ReturnCashRefundDraft { String method; int accountId; String amount; String? reference; }`
    in `return_to_vendor_sheet.dart`; `ReturnDraft.cashRefund` of type `ReturnCashRefundDraft?`.
  - `cashDueAfter({required String? remaining, required String refund}) → String?`: a static on
    `ReturnRefundPreview`. Null when `remaining` is null; otherwise `max(0, refund - remaining)`
    in cents, as `"0.00"` text. Same BigInt scaling as the class already uses.
  - `cashRefund` (named, nullable) threaded through `PurchaseOrderDetailCubit.returnToVendor`,
    `ReturnToVendor.call` (Arabic digits to western, like `amount`) and
    `PurchaseOrderRepository.createReturn`, which sends
    `'cash_refund': {'method', 'treasury_account_id', 'amount', 'reference'?}` only when set.

- [ ] **Step 1: Write the failing tests**
  - wire test `createReturn sends cash_refund only when set`: body without it has no
    `cash_refund` key; with it, `{'method': 'cash', 'treasury_account_id': 7, 'amount': '200.00'}`.
  - wire test `PurchaseOrderReturnables reads remaining`: `"remaining": "-50.00"` → `'-50.00'`;
    missing → null.
  - preview tests: `cashDueAfter(remaining: '0.00', refund: '306.66')` → `'306.66'`;
    `('100.00', '200.00')` → `'100.00'`; `('1000.00', '200.00')` → `'0.00'`;
    `('-50.00', '20.00')` → `'70.00'`; `(null, '20.00')` → null.
  - sheet: `no refund-now choice when the return makes nothing due` (remaining `1000.00`): no
    `Key('return-cash-now')`.
  - sheet: `no refund-now choice without the payments permission` (Session without
    `vendors.payments.record`, remaining `0.00`).
  - sheet: `«الآن» needs a drawer, then sends it` (remaining `0.00`, 20 units at 10): tap
    `return-cash-now`; amount box `return-cash-amount` reads `200.00`; confirm without a drawer
    shows `اختر الدرج الذي دخل إليه المبلغ` and does not send; pick the account; confirm →
    `sent.cashRefund` has `accountId`, `amount '200.00'`, `method` of the dropdown.
  - sheet: `the amount follows the quantities until typed in`: 20 units → `200.00`, change to 10 →
    `100.00`; type `80` then change to 20 → stays `80`; an amount above the due shows
    `أكثر من المستحق من المورد` and blocks confirm.
  - sheet: `«لاحقاً» sends no cash refund` (default selection).
  Register `Session`, `GetAccountOptions` and `GetTreasuryAccounts` in the sheet tests the way
  `test/features/treasury/purchase_order_payments_section_test.dart` does (lines 106 to 127).

- [ ] **Step 2: Run them to see them fail**

  Run (from `frontend/`): `C:\Users\ONYX\dev\flutter\bin\flutter.bat test test/features/purchase_orders/return_to_vendor_sheet_test.dart test/features/purchase_orders/purchase_order_returns_wire_test.dart`
  Expected: FAIL (no `remaining`, no `cashRefund`).

- [ ] **Step 3: Implement**
  - Model field, then `C:\Users\ONYX\dev\flutter\bin\dart.bat run build_runner build --delete-conflicting-outputs`
    (no filter) and the generated-files check from Global Constraints.
  - Sheet: below the refund-mode options, when `cashDueAfter(...)` is above zero and
    `sl<Session>().can(AppPermission.recordVendorPayments)`, show a label
    `المستحق نقداً من المورد: <amount>`, then two `ChoiceChip`s keyed `return-cash-later`
    («لاحقاً», selected first) and `return-cash-now` («الآن»). With «الآن»: method dropdown
    (dollar orders: bank transfer and cash only, like `_RefundForm`), `TreasuryAccountPicker`
    (`incoming: true`, `currency` USD on a dollar order, unset label as `_RefundForm`), amount
    field `return-cash-amount` and optional reference. Changing the method clears the drawer.
    The refund used for the due is the preview of the chosen mode, or the typed custom amount.
  - Detail page: pass `draft.cashRefund` through `cubit.returnToVendor`.
  - Server errors under `cash_refund.*` print under their fields (`fieldError('cash_refund.amount')` etc.).

- [ ] **Step 4: Run the tests**

  Run: the command from Step 2, then `flutter.bat test test/features/purchase_orders test/features/treasury`
  and `flutter.bat analyze lib/features/purchase_orders`.
  Expected: all PASS, no analyzer issues.

- [ ] **Step 5: Leave uncommitted.** Report the files for the user to commit as two commits
  (server, app), e.g. `feat(purchase-orders): record the vendor's cash refund with the return`.
