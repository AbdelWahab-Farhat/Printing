# Purchase order money back to the investment fund: design and implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** When goods the fund paid for go back to the vendor, or their order is cancelled, the money
goes back into the fund's cash.

**Architecture:** The vendor still deals with the company only. In the same transaction as a return,
the company credits the fund with the refund on the fund's lines (a new `vendor_return` row in
`investment_cash_entries`). Cancelling an order reverses the fund's `purchase` rows on it. Both go
through small Investor actions behind `InvestorService`, which `PurchaseOrder` already depends on.

**Tech Stack:** Laravel / PHPUnit / PostgreSQL (backend), Flutter + freezed (staff app).

**Spec:** the Design section below. It amends decision 4 and §12 of
[PURCHASE-ORDER-RETURNS.md](../../purchase-orders/PURCHASE-ORDER-RETURNS.md) and builds on
[CONTINUOUS-FUND-DESIGN.md](../../investor-deals/CONTINUOUS-FUND-DESIGN.md) and
[FUND-EXPENSE-ON-GOODS.md](../../investor-deals/FUND-EXPENSE-ON-GOODS.md).

---

## Design

### What is wrong today

| Case | Today | Checked |
|---|---|---|
| Return goods the fund paid for | Refused (`PurchaseReturnRefused::lineFunded`) | Existing test |
| Cancel an order the fund paid 12,500 for | Fund value drops from 20,000 to 7,500 for good | Probe test, 2026-12-21 |
| Fund two lines of one order in two steps (12,500, then 2,000) | Only the first is charged: cash is 7,500, not 5,500 | Probe test, 2026-12-21 |

The third was found while planning. `RecordCashEntry` keys a row by (source, sequence), and
`PurchaseFromFund` always sends sequence 1, so the second purchase finds the first row and writes
nothing. It comes first here: otherwise the fund would be refunded for goods it never paid for.

### Decisions

1 to 4 and 6 are the owner's, 2026-12-21. The rest follow from them:

1. Fund lines can be returned, and the refund goes to the fund's cash.
2. When the refund is less than the goods cost, **the person recording the return chooses who takes
   the loss: the fund or the company.** The fund is the default.
3. Cancelling an order gives the fund back everything it paid on it.
4. The fund is credited **when the return is recorded**, whether or not the vendor has handed over
   the cash. The fund paid the company in full up front, so waiting for the vendor is the company's
   risk. Approved 2026-12-21.
5. Nothing is written to investor wallets and no units change. A loss shows as a lower unit price.
6. On a dollar order the fund is credited at the order's `funding_rate`, the rate it paid at, not
   the arrival rate. The company keeps the exchange difference, as it does at arrival. Approved
   2026-12-21.
7. Undoing a return takes the money back out of the fund. It is refused if the fund no longer has
   that much cash, or if a fund expense has changed the cost of those goods since.
8. Older investor deals (صفقات) stay blocked. They have no cash ledger and need their own rule.
9. When the company takes the loss, the fund also gets the difference between what its goods cost and
   its refund, as a separate cash row. The fund's value does not move. It is not a movement in the
   treasury, exactly like the company covering a write-off or an expense today.
10. The choice covers the fund's lines only. A loss on the company's own lines is always the
    company's. Anyone who may record a return may choose; there is no new permission.

### Worked example

The fund has 5,000 and buys 100 bags for 1,000. 20 bags go back.

| | Cash | Shelf | Fund value | Unit price |
|---|---:|---:|---:|---:|
| After receiving | 4,000 | 1,000 | 5,000 | 1.000000 |
| Refund 200 (item price) | 4,200 | 800 | 5,000 | 1.000000 |
| Refund 150, the fund takes the loss | 4,150 | 800 | 4,950 | 0.990000 |
| Refund 150, the company takes the loss | 4,200 (150 + 50) | 800 | 5,000 | 1.000000 |

### Out of scope

- Returning lines of older investor deals.
- Refunding an extra cost (shipping, customs) to the fund. That refund still goes to the account
  that paid it, even when the fund's price included the cost.
- A "returns loss" line on the investment period. The cash row's note names the loss for now.
- Correcting past double fundings. Task 1 fixes new ones only.

---

## Global Constraints

- Code comments in **English only**; user-facing strings in **Arabic** (CLAUDE.md).
- **No commits, no branches.** Leave all changes uncommitted; the user commits.
- Backend tests run from `backend/` in **PowerShell** (`php` is not on the Git Bash PATH):
  `php -d memory_limit=1G vendor/bin/phpunit <path>`. Foreground only, one suite at a time.
- **Never run `php artisan migrate`.** `RefreshDatabase` migrates the test database.
- Flutter: `C:\Users\ONYX\dev\flutter\bin\flutter.bat` / `dart.bat`. Run build_runner **without**
  `--build-filter`; afterwards `git status --short frontend | grep "^ D"` must be empty.
- Money uses bcmath and the existing `Money` helpers, never floats. Fund cash is always dinars.
- Lock order: vendor → order → return → stock → fund.
- Investor actions must not depend on `PurchaseOrderService` (container loop).

## Review Focus

1. **Order with fund and company lines returned together:** only the fund lines' share of the refund
   reaches the fund. Test in Task 2.
2. **Undo after the fund spent the money:** refused in Arabic, nothing changes, cash never goes
   negative. Test in Task 3.
3. **Expense linked to the order after part was returned:** it falls only on the units that stayed.
   Test in Task 4.
4. **Funding and cancelling at the same moment:** the order never ends up cancelled with the fund's
   money still out. Locked re-check in Task 5.
5. **Same return sent twice** (`client_token`): the fund is credited once. Test in Task 2.

## Files

| File | Responsibility |
|---|---|
| `backend/app/Domain/Investor/Actions/RecordFundVendorReturn.php` (new) | Credit the fund for a return, and undo it |
| `backend/app/Domain/Investor/Actions/ReturnCancelledFundPurchase.php` (new) | Reverse what the fund paid on a cancelled order |
| `backend/app/Console/Commands/ReturnCancelledFundPurchasesCommand.php` (new) | Repair orders cancelled before this fix |
| `backend/database/migrations/2026_12_22_100000_let_returned_goods_pay_the_fund_back.php` (new) | Allow the `vendor_return` cash type |
| `backend/database/migrations/2026_12_22_100001_add_loss_borne_by_to_purchase_order_returns_table.php` (new) | Keep who took the loss on the return |
| `backend/app/Domain/PurchaseOrder/Enums/ReturnLossBearer.php` (new) | `fund` or `company` |
| `CreatePurchaseReturn`, `ReversePurchaseReturn`, `CancelPurchaseOrder` | Call the fund in their own transaction |

---

### Task 1: Charge the fund for every purchase on an order

**Files:**
- Modify: `backend/app/Domain/Investor/Actions/PurchaseFromFund.php`
- Modify: `backend/tests/Feature/Investors/DollarFundingTest.php` (comment in
  `test_a_second_funding_keeps_the_rate_of_the_first`)
- Test: `backend/tests/Feature/Investors/FundGoodsOnOrderTest.php`

**Interfaces:**
- Produces: an order may hold several standing `purchase` rows, with `source_sequence` 1, 2, …

- [ ] **Step 1: Write the failing test** with the file's own helpers:

```php
public function test_a_second_purchase_on_the_same_order_is_paid_for_too(): void
{
    $headers = $this->manager();
    $this->fundHolding('20000.00');
    [$order, $bags, $rolls] = $this->purchaseOrder();

    $this->fundBuys($headers, $order, $bags);
    $this->fundBuys($headers, $order, $rolls);

    $value = app(FundValuation::class)();
    $this->assertSame('5500.00', $value['cash']);
    $this->assertSame('20000.00', $value['total']);
}
```

- [ ] **Step 2: Run it.** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Investors/FundGoodsOnOrderTest.php`.
  Expected: FAIL, cash is `7500.00`.
- [ ] **Step 3: Pass `sourceSequence`** to the treasury call: 1 + the highest `source_sequence` for
  this order in `investment_cash_entries` (as `PostFundProceedsForOrder::reconcile()` does). The
  order row is already locked there, and a repeated request is still refused by the supply claims.
- [ ] **Step 4:** Delete the now-false note in `DollarFundingTest` ("What the second purchase takes
  … not this feature's to change") and assert there that the two purchases left two `purchase` rows.
- [ ] **Step 5: Run both files.** Expected: PASS.

---

### Task 2: Return fund lines and credit the fund

**Files:**
- Create: both migrations, `ReturnLossBearer.php` and `RecordFundVendorReturn.php` from the Files table
- Modify: `CreatePurchaseReturnRequest.php`, `CreatePurchaseReturnData.php`, `PurchaseOrderReturn.php`,
  `PurchaseOrderReturnResource.php`, `AuditAttributeLabels.php`
- Modify: `backend/app/Domain/Investor/Enums/CashEntryType.php`
- Modify: `backend/app/Domain/Investor/InvestorService.php`
- Modify: `backend/app/Domain/Investor/Queries/FundCashLedger.php`
- Modify: `backend/app/Domain/Investor/Queries/DealStockPosition.php`
- Modify: `backend/app/Domain/PurchaseOrder/Queries/PurchaseOrderReturnables.php`
- Modify: `backend/app/Domain/PurchaseOrder/Actions/CreatePurchaseReturn.php`
- Modify: `backend/app/Domain/PurchaseOrder/Exceptions/PurchaseReturnRefused.php`
- Test: create `backend/tests/Feature/Investors/FundVendorReturnTest.php`

**Interfaces:**
- Produces:
  - `CashEntryType::VendorReturn = 'vendor_return'`, label `مرتجع للمورد`, `isInflow()` true,
    `movesThroughAnAccount()` false.
  - `CashEntryType::ReturnLossByCompany = 'return_loss_by_company'`, label `خسارة مرتجع على الشركة`,
    inflow, not through an account.
  - `RecordFundVendorReturn::__invoke(int $returnId, string $refund, string $coveredByCompany, DateTimeInterface $returnedAt, string $notes, ?int $actorId): void`.
    Writes `vendor_return` (sequence 1) and `return_loss_by_company` (sequence 2); a zero amount
    writes no row. Source: `AuditSubject::PurchaseOrderReturn`, the return's id.
  - `ReturnLossBearer`: `Fund = 'fund'` (`الصندوق`), `Company = 'company'` (`الشركة`).
  - Request field `loss_borne_by`: optional, `fund` or `company`, default `fund`. Kept in the new
    column `purchase_order_returns.loss_borne_by`, null when the return has no fund line. The
    resource adds `loss_borne_by` and `loss_borne_by_label`.
  - `InvestorService::recordFundVendorReturn(...)` with the same signature.
  - `InvestorService::isFund(int $dealId): bool`, from `FundDeal::idOrNull()`.
  - Each `returnables` line: `is_funded` now means "an older deal's line, cannot be returned";
    new `is_fund_line: bool` means "the fund's line, can be returned".

- [ ] **Step 1: Write the failing tests.** Create the order through the API as
  `PurchaseOrderReturnTest` does, with `additional_costs: []`: 100 bags for 1,000. The shelf must be
  investable (`FundGoodsOnOrderTest::investableShelf`). The fund holds 5,000 and buys the bags, then
  all 100 are received. Copy the private helpers; do not share them.

| Test | Action | Assert |
|---|---|---|
| `test_a_fund_line_returned_at_cost_leaves_the_fund_value_unchanged` | Return 20, `item_price` | 201; cash `4200.00`, shelf `800.00`, total `5000.00`, unit price `1.000000`; no new wallet or unit rows |
| `test_the_fund_carries_the_loss` | Return 20, `custom` 150 | cash `4150.00`, total `4950.00`, unit price `0.990000`, return `lost_value` `50.00` |
| `test_the_company_can_take_the_loss_instead` | Return 20, `custom` 150, `loss_borne_by` `company` | cash `4200.00`, total `5000.00`, unit price `1.000000`; rows `vendor_return` `150.00` and `return_loss_by_company` `50.00`; `lost_value` still `50.00` |
| `test_no_cover_row_when_nothing_was_lost` | Return 20, `item_price`, `company` | no `return_loss_by_company` row |
| `test_a_company_only_return_keeps_no_loss_bearer` | Return a company line with `company` | `loss_borne_by` null, no fund rows |
| `test_an_unknown_loss_bearer_is_refused` | `loss_borne_by` `vendor` | 422 on `loss_borne_by` |
| `test_only_the_fund_lines_share_reaches_the_fund` | Add a company line, 100 rolls for 500; return 20 of each | refund `300.00`, one `vendor_return` row of `200.00` |
| `test_a_zero_refund_writes_no_cash_row` | Record a vendor credit of 1,000 on the order (the refund cap is then 0), return 20, `item_price` | 201; `refund_amount` `0.00`; no `vendor_return` row; total `4800.00` |
| `test_the_same_return_twice_credits_the_fund_once` | Same `client_token` twice | one return, one `vendor_return` row |
| `test_a_dollar_order_credits_the_fund_at_the_funding_rate` | Fund 10,000; order $1,000; funding rate 7, arrival rate 8; return 20 | row `1400.00`, total `10000.00`, `lost_value` `0.00` |
| `test_an_older_deals_line_is_still_refused` | Claim held by a normal deal | 422 on `lines`; stock unchanged |
| `test_returnables_marks_fund_lines` | GET `returnables` | fund line: `is_fund_line` true, `is_funded` false; deal line: the opposite |
| `test_the_cash_ledger_names_the_return` | GET `investment/fund/cash` | row type `vendor_return`, `purchase_order_id` set, description starts `مرتجع أمر شراء #` |

- [ ] **Step 2: Run the file.** Expected: FAIL (422 `ممول من مستثمر أو صندوق`).
- [ ] **Step 3: Migration.** Drop and re-add `investment_cash_entries_shape` with the current type
  list plus `'vendor_return'` and `'return_loss_by_company'`. Copy `cashShapeWith()` from
  `2026_11_14_200000_add_compensation_to_orders_table.php`; the current list is its `CASH` constant
  plus `'compensation_by_company'`. `down()` soft-deletes rows of the two new types first, as that one does.
- [ ] **Step 4: Enum, action and service methods** as in Interfaces. Lock the fund's
  `investor_deals` row before writing. `occurred_at` is
  `InvestorDealExpense::momentFor($returnedAt, now())`, so a return made today sorts after today's
  purchase.
- [ ] **Step 5: `PurchaseOrderReturnables::linesIn()`** sets the two flags with one
  `dealForSupply()` call per line.
- [ ] **Step 6: `CreatePurchaseReturn`.** Refuse only `is_funded` lines, and change the message to
  `«{$item}» ممول من صفقة مستثمر — لا يُرجَع`. After the lines are saved, inside the transaction:
  - Fund amount = sum of the fund lines' `refund_amount`; on a dollar order × (`funding_rate`, or
    `arrival_rate` when null), rounded once.
  - Refund in dinars = company lines' refund (at `arrival_rate` in dollars) + fund amount.
    `lost_value` = `stock_value` − that. Orders without fund lines must give the same figures as today.
  - Note: `بضاعة بتكلفة {stock} د.ل`, plus ` — خسارة على الصندوق {loss} د.ل` when the fund lines'
    stock value is above the fund amount and the fund takes the loss.
  - When the company takes the loss, `coveredByCompany` = the fund lines' stock value − the fund
    amount, never below zero.
- [ ] **Step 7: `FundCashLedger::sourcesOf()`** describes a `PurchaseOrderReturn` source as
  `مرتجع أمر شراء #{id} · {vendor}` with `purchase_order_id`, in one query.
- [ ] **Step 8: `DealStockPosition`** gets a `returned` bucket for `purchase_return`, with
  `quantity_returned` and `cost_returned`, included in `quantity_received`. Without it the fund's
  page shows fewer goods received than arrived. Add
  `test_returned_goods_still_count_as_received`: received `100.000`, returned `20.000`.
- [ ] **Step 9: Run** `tests/Feature/Investors/FundVendorReturnTest.php`, then
  `tests/Feature/Api/V1 --filter PurchaseOrderReturn`. Expected: PASS.

---

### Task 3: Undo a return of fund goods

**Files:**
- Modify: `RecordFundVendorReturn.php`, `InvestorService.php`, `PurchaseReturnRefused.php`
- Modify: `backend/app/Domain/PurchaseOrder/Actions/ReversePurchaseReturn.php`
- Test: `backend/tests/Feature/Investors/FundVendorReturnTest.php`

**Interfaces:**
- Consumes: the two rows from Task 2; `RecordCashEntry::reverse()`; `FundCash`.
- Produces:
  - `RecordFundVendorReturn::undo(int $returnId, string $reason, ?int $actorId): void`, throwing
    `FundHasNotGotTheCash`. Does nothing when the return has no fund row.
  - `InvestorService::undoFundVendorReturn(...)` with the same signature.
  - `PurchaseReturnRefused::costChangedSince(string $item)`, field `return`, message
    `تغيّرت تكلفة «{$item}» بعد هذا المرتجع — تراجع أولاً عن مصروف الصندوق المسجَّل بعده`.

- [ ] **Step 1: Write the failing tests** (after returning 20 at item price):
  - `test_undoing_a_return_takes_the_money_back_out`: cash `4000.00`, shelf `1000.00`, total
    `5000.00`, and the ledger shows no `vendor_return` row.
  - `test_undoing_a_return_the_company_covered_takes_both_rows_back`: `custom` 150, `company`, undo →
    cash `4000.00`, total `5000.00`.
  - `test_undo_is_refused_when_the_fund_has_spent_the_money`: the fund buys another order for 4,100
    (cash `100.00`), undo → 422; cash, shelf, the return and the vendor debt are unchanged.
  - `test_undo_is_refused_after_an_expense_changed_the_cost`: record a fund expense of 80 on this
    order, undo → 422; reverse the expense, undo → 200 and total `5000.00`.
  - `test_goods_with_a_press_price_go_back_to_the_funds_shelf`: buy with a plain-bag price, return,
    undo → the 20 bags are on the same fund layer, and no company layer was opened.
- [ ] **Step 2: Run.** Expected: the first four FAIL; the last may already pass.
> **Changed while building:** the undo is refused when a fund expense landed on the goods after the
> return and still stands (`PurchaseReturnRefused::expenseLandedSince`), not by comparing unit costs:
> that would block an undo forever once an earlier expense was reversed. And `ReverseDealExpense`
> refuses to reverse an expense while a later return whose loss the company covered still stands,
> because the fund would get that share twice.

- [ ] **Step 3: `undo()`.** Lock the fund row, find every standing row of this return, compare their sum
  with `FundCash`, then reverse each.
- [ ] **Step 4: `ReversePurchaseReturn`.** Before the stock moves, for each fund line compare every
  consumption's `unit_cost` on the return's movement with its layer's current `unit_cost`; any
  difference throws `costChangedSince`. After the stock moves, call `undoFundVendorReturn`.
- [ ] **Step 5: Run** `FundVendorReturnTest.php` and `PurchaseOrderReturnReversalTest.php`.
  Expected: PASS.

---

### Task 4: Fund expenses skip units that went back

Example: 100 arrived, 20 went back, then an expense of 80 is linked to the order. It belongs to the
80 that stayed (1.00 each). Today it divides by 100 and charges the rest to the period.

**Files:**
- Modify: `backend/app/Domain/Investor/Queries/PurchaseOrderFundUnits.php`
- Modify: `backend/app/Domain/Investor/Queries/FundPurchaseOrdersQuery.php`
- Test: `backend/tests/Feature/Investors/FundVendorReturnTest.php`

**Interfaces:**
- Produces: `PurchaseOrderFundUnits::linesOf()['received']` and `weight_cents` are net of standing
  returns (`purchase_order_return_items` whose return has `reversed_at` null).

- [ ] **Step 1: Write the failing tests:**
  - `test_an_expense_after_a_return_falls_on_the_units_that_stayed`: layer `unit_cost` `11.000`,
    one shelf charge of `80.00`, no rounding charge.
  - `test_reversing_an_earlier_expense_after_a_return_gives_the_fund_all_of_it_back`: expense 100 on
    all 100 units, return 20 at item price, reverse the expense → total `5000.00`.
  - `test_an_order_returned_in_full_takes_no_expense`: return all 100 → recording an expense gives
    422, and `GET investment/purchase-orders` does not list the order.
- [ ] **Step 2: Run.** Expected: the first and third FAIL. The second guards behaviour that should
  already work.
- [ ] **Step 3:** Net the quantities in `linesOf()`; a line at zero is skipped, as an unreceived one
  is. Exclude orders with nothing left from `FundPurchaseOrdersQuery` by the same rule.
- [ ] **Step 4: Run** `FundVendorReturnTest.php` and `FundExpenseOnGoodsTest.php`. Expected: PASS.

---

### Task 5: Cancelling an order pays the fund back

**Files:**
- Create: `ReturnCancelledFundPurchase.php` and `ReturnCancelledFundPurchasesCommand.php`
- Modify: `InvestorService.php`, `CancelPurchaseOrder.php`, `PurchaseOrderService.php` (`cancel`),
  `PurchaseOrderController.php` (`changeStatus`)
- Test: create `backend/tests/Feature/Investors/CancelFundedPurchaseOrderTest.php`

**Interfaces:**
- Consumes: several `purchase` rows per order (Task 1).
- Produces:
  - `ReturnCancelledFundPurchase::__invoke(int $purchaseOrderId, string $reason, ?int $actorId): string`:
    reverses every standing `purchase` row of the order and returns the total, `'0.00'` if none.
  - `InvestorService::returnFundPurchase(...)` with the same signature.
  - `CancelPurchaseOrder::__invoke(PurchaseOrder $order, ?int $actorId = null)` and
    `PurchaseOrderService::cancel(PurchaseOrder $order, ?int $actorId = null)`.
  - `php artisan investment:return-cancelled-purchases {--apply}`.

- [ ] **Step 1: Write the failing tests**, using the `FundGoodsOnOrderTest` setup (fund 20,000, bags
  12,500, rolls 2,000):
  - `test_cancelling_gives_the_fund_back_what_it_paid`: cash and total `20000.00`, unit price
    `1.000000`.
  - `test_an_order_already_sent_to_the_vendor_does_the_same`: status `arrived`, then cancelled.
  - `test_two_purchases_on_one_order_both_come_back`: cash `20000.00`.
  - `test_cancelling_a_company_order_writes_nothing_to_the_fund`.
  - `test_the_command_only_lists_without_apply` and
    `test_the_command_with_apply_repairs_an_old_cancelled_order_once`: set the status to `cancelled`
    directly in the database; `--apply` twice leaves cash at `20000.00`.
- [ ] **Step 2: Run.** Expected: FAIL, total `7500.00`.
- [ ] **Step 3: Action and service method.**
- [ ] **Step 4: `CancelPurchaseOrder`.** Inside the transaction, lock the vendor and then the order,
  and run both existing checks (allowed status, nothing paid) on the locked row. Then change the
  status, sync the debt and call `returnFundPurchase` with reason
  `إلغاء أمر الشراء {id}`. `PurchaseFromFund` locks the same row and requires status `new`, so
  whichever runs second sees the other. The controller passes the user's id.
- [ ] **Step 5: Command,** following `PostCapitalisedProfitCommand`: without `--apply` it prints
  order, vendor, amount and total, and writes nothing.
- [ ] **Step 6: Run** the new file and `tests/Feature/Api/V1 --filter PurchaseOrder`. Expected: PASS.

---

### Task 6: Staff app

**Files:**
- Modify: `frontend/lib/features/purchase_orders/models/purchase_order_returnables.dart` (+ generated)
- Modify: `frontend/lib/features/purchase_orders/presentation/widgets/return_to_vendor_sheet.dart`
- Modify: `frontend/lib/features/investment_fund/presentation/widgets/fund_cash_row.dart`
- Test: `frontend/test/features/purchase_orders/return_to_vendor_sheet_test.dart`,
  `purchase_order_returns_wire_test.dart`

**Interfaces:**
- Consumes: `is_fund_line`, `loss_borne_by` and the two cash types from Task 2.
- Produces: `ReturnableLine.isFundLine`, `@JsonKey(name: 'is_fund_line') @Default(false) bool`;
  `ReturnDraft.lossBorneBy` (`'fund'`/`'company'`, null when no fund line has a quantity), passed
  through page, cubit, use case and repository into the request as `loss_borne_by`;
  `PurchaseOrderReturn.lossBorneByLabel` in the app model.

- [ ] **Step 1: Write the failing tests:**
  - Wire: `is_fund_line: true` parses; a missing key gives `false`.
  - Sheet: a fund line shows its quantity box and
    `بضاعة الصندوق — المبلغ المسترد يدخل نقد الصندوق`; an older deal's line still shows
    `ممول — لا يُرجَع` and no box.
  - Sheet: `إن قلّ المبلغ عن تكلفة بضاعة الصندوق، فالخسارة على:` with `الصندوق` (chosen) and
    `الشركة` appears once a fund line has a quantity, and not for company lines. The draft carries
    the choice, `fund` when untouched.
  - Wire: the POST body carries `loss_borne_by`, and leaves it out when null.
  - The returns history shows `الخسارة على: الشركة` only when the return lost value and has a bearer.
- [ ] **Step 2: Run** `flutter.bat test test/features/purchase_orders`. Expected: the new tests FAIL.
- [ ] **Step 3:** Add the field, run build_runner, and check that no generated file was deleted.
- [ ] **Step 4:** Add the note and the choice to the sheet, carry it to the request, and add icons
  for both cash types to `fund_cash_row.dart`.
- [ ] **Step 5: Run** the purchase order and investment fund test folders, then `flutter.bat analyze`.
  Expected: PASS, no new issues.

---

### Task 7: Docs and final check

- [ ] **Step 1: `PURCHASE-ORDER-RETURNS.md`:** amend decision 4 and the §3 table (only older deals are
  blocked), add a "Fund lines" section from the Design above, and leave only older deals in §12.
- [ ] **Step 2: `CONTINUOUS-FUND-DESIGN.md`:** add a dated note at the top about the new cash type and
  cancellation.
- [ ] **Step 3: `BACKLOG.md`:** remove «إلغاءُ أمر شراءٍ دفع الصندوقُ ثمنَه»; narrow «إرجاع بضاعة ممولة
  للصندوق» to older deals; add entries for the extra-cost refund and the period "returns loss" line.
- [ ] **Step 4: `openapi.json`:** add `is_fund_line`, `loss_borne_by` and the new meaning of `is_funded`.
- [ ] **Step 5: Run** `tests/Feature/Investors`, then `tests/Feature/Treasury`, then
  `tests/Feature/Api/V1 --filter PurchaseOrder`, one after another. Expected: PASS. Report any
  failure with its output.

## Going live

1. Deploy the server with its migration before the new app version.
2. Run `php artisan investment:return-cancelled-purchases` and read the list.
3. The owner decides whether to run it with `--apply`. It raises the unit price for **today's**
   partners, so anyone who joined after the cancellation shares in it.
4. Until the new app is out, the current app can already return fund lines, but without the note.
