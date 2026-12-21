# Cash refund in the same step as a purchase return — design

Date: 2026-12-19. Extends [PURCHASE-ORDER-RETURNS.md](../../purchase-orders/PURCHASE-ORDER-RETURNS.md).

## Why

When goods go back to a vendor who was already paid, the vendor often hands the cash back on the
spot. Today that takes two steps: «مرتجع للمورد», then «تسجيل استرداد» on the payments section.
The owner wants to choose on the return sheet: **refund now** (pick the drawer here) or **later**
(today's flow, unchanged).

## Goals

- The return sheet offers «لاحقاً / الآن» for the cash part of the return.
- «الآن» asks for the method, the drawer and the amount, like the «تسجيل استرداد» form.
- The return and its cash refund are saved together, or neither is.

## Non-goals

- No change to «تسجيل استرداد» on the payments section. It still records any refund due later.
- No change to how the return amount is priced (the three modes and their caps stay).
- No offsetting against another order (still refused, §6 of the returns spec).

## Anti-goals

- A return saved without the refund the user asked for, or a refund without its return.
- A "now" option on an order where no cash comes back (an unpaid or partly paid order where the
  return only lowers the debt).

## Rules

- **Cash due after the return** = `max(0, -(remaining - refund))`, where `remaining` is the
  order's figure before the return (it may already be negative when an earlier refund is
  outstanding). PO 43: remaining 0, return 306.66, cash due 306.66. Owed 1,300, paid 1,200,
  return 200: cash due 100.
- The choice shows **only when the cash due is above zero** and the user holds
  `vendors.payments.record`. Otherwise the sheet is as it is today.
- The amount opens on the full cash due and may be lowered, never raised past it. What is left
  stays «للاسترداد من المورد» for the button later.
- The refund is dated with the return (`returned_at`), in the order's currency. A dollar order
  takes a dollar account, as «تسجيل استرداد» does.
- The drawer is chosen by the same rule as every refund (`accountFor(..., incoming: true)`), and
  the same guards apply: locked month, account checkpoint, inactive account.
- Undoing the return stays refused while that refund stands; the user undoes the refund first
  (unchanged).

## Approaches

1. **One request (chosen).** `POST /purchase-orders/{id}/returns` takes an optional
   `cash_refund` block (`method`, `treasury_account_id`, `amount`, `reference`).
   `CreatePurchaseReturn` records the return, then the refund through `RecordVendorPayment` in
   the same transaction. Atomic, one double-tap token, one error to show.
2. **Two requests from the app.** Save the return, then call the existing refund endpoint. No
   server change, but a refused refund (locked drawer, wrong account) leaves the return saved
   and the user confused about what happened.
3. **Refund first, then return.** Not possible: the refund is capped by the refund due, which
   only exists after the return.

Approach 1 was the call (the owner handed over the how): the anti-goal above rules out 2.

## What changes

- **Server:** `returnables` also answers the order's `remaining` so the sheet can show the cash
  due. `CreatePurchaseReturnRequest` / `CreatePurchaseReturnData` accept `cash_refund`, and the
  request asks for `vendors.payments.record` when it is present. `CreatePurchaseReturn` records the
  refund after `lowerTheDebt`, inside its transaction. The answer stays the order; the payments
  section reloads after a return and shows the refund row. Tests in a feature test next to `PurchaseOrderReturnReversalTest`.
- **App:** the return sheet gains the «لاحقاً / الآن» choice, with method, drawer
  (`TreasuryAccountPicker`, `incoming: true`) and amount, recomputed as quantities and mode
  change. The payments section already reloads after a return.
- **Docs:** PURCHASE-ORDER-RETURNS.md and `Docs/openapi.json`.

## Left to the builder

Field names inside `cash_refund`, the exact wording on the sheet, and how the refund's
`client_token` is derived from the return's.
