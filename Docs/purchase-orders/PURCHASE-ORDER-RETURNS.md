# Returning goods to the vendor

> **Backend and app implemented.** Approved in conversation with the owner on 2026-12-18.
>
> Companion docs: [PURCHASE-ORDERS-DESIGN.md](PURCHASE-ORDERS-DESIGN.md) for the order,
> [PURCHASE-ORDER-RECEIPT-REVERSAL.md](PURCHASE-ORDER-RECEIPT-REVERSAL.md) for the error-undo this
> is *not*, [PURCHASE-ORDER-ARRIVAL-COSTS.md](PURCHASE-ORDER-ARRIVAL-COSTS.md) for where extra
> costs land, [TREASURY-DESIGN.md §٢٠](../treasury/TREASURY-DESIGN.md) for the vendor's payable.

---

## 1. Why

Goods that arrived and were received are sometimes sent back to the vendor: some of them or all
of them, often after part of the shipment was already used. Today there is no way to say so.

- **Receipt reversal does not fit.** It means "this receipt never happened": the whole receipt,
  within 24 hours, and only while not one unit has been drawn. A return is a real event that
  happens *after* a receipt that did happen, usually after some of it was used.
- **The manual workaround breaks the books.** A stock adjustment draws FIFO (the oldest layer, at
  the wrong cost), and a «خصم من المورد» is capped at what is still owed, so a paid order has no
  way to get its money back at all. Nothing links the two.

A purchase return is one document that takes the goods off the shelf and settles the money with
the vendor, in one transaction.

---

## 2. Decisions

### The owner's (2026-12-18)

1. **A return is its own record on the purchase order** (option A). Some lines or all, some
   quantity or all, and more than one return per order.
2. **When the vendor was already paid, the vendor pays the money back in cash into a drawer.**
   No running credit carried to the vendor's next order.
3. **The refund amount** (§4): it starts at the **item price** of the returned units. A switch
   adds **a fair share of the costs on the vendor's own bill**. Or the user **types the amount**.
4. ~~Lines funded by an investor deal or by the fund cannot be returned in version 1.~~
   **Changed 2026-12-21:** lines bought by the **fund** can be returned, and the money goes back to
   the fund (§8.1). Lines funded by an **older investor deal** are still refused (§12).
5. **Dollar orders work the same way**, refunded in dollars to a dollar drawer.
6. **No offsetting between orders: wait for the cash.** When a vendor owes us on one order and we
   owe them on another, the vendor-wide "owed" nets the two, and paying the other order in full
   stays blocked until the refund is recorded in cash (§6, "One vendor, two orders").

### Calls made in the design (easy to change)

- The order's **totals do not change** (`total_amount`, `vendor_amount`). The return lowers what
  is owed through its own row on the vendor's account, the same way «خصم من المورد» does. This
  keeps the "never edit a total below what was paid" guards intact and keeps the order a true
  record of what was bought. This matches the cost-refund decision of 2026-11-04 (money only).
- **No new order status.** The order stays `completed`; a derived badge says «مرتجع جزئي» or
  «مرتجع بالكامل».
- **The lost value is recorded on the return**, not spread onto the units still on the shelf
  (§5). It is shown on the order; a P&L line for it is out of scope.
- **A return can be reversed** (§8), with no time window.

---

## 3. What may be returned

A return is allowed only when all of these hold:

| Rule | Why |
|---|---|
| The order is `completed` (it has a standing receipt) | Before receipt there is nothing on the shelf; the order is edited or cancelled instead |
| The order does not `predate_treasury` | Its debt was never posted, so there is no account for the return to lower. Refused in v1 |
| No returned line is funded by an older investor deal (lines the fund bought are fine) | Decision 4 |
| Per line: quantity ≤ what is **still on the shelf from this order's own layers** in the chosen warehouse | Units already used are costed into orders; nothing brings them back |
| Quantity > 0 on at least one line, and every line belongs to the order | |
| The return date is not inside a locked month (`guardNotLocked`) | |

**"This order's own layers"** are the `stock_batches` opened by the order's standing arrival
movement (`stock_movement_id`), the same way `WithdrawArrivalStockBatches` finds them. That id is
copied onto layers an internal transfer recreates in another warehouse, so the return names a
**warehouse** (default: the order's receiving warehouse) and draws only on that warehouse's layers.

**Returnable quantity** of a line = `SUM(quantity_remaining)` of those layers. It is published on
the order line (§10) so the screen can cap the input.

---

## 4. The refund amount

Worked example, the one agreed with the owner:

| Cost | Amount | Paid to |
|---|---|---|
| 100 bags × 10 | 1,000 | vendor |
| Delivery fee **on the vendor's bill** | 100 | vendor |
| Shipping company, **paid from a drawer** | 200 | somebody else |
| Total: each bag cost **13** | 1,300 | |

Return 20 bags:

| Mode | Refund | Lost value |
|---|---|---|
| **Item price** (the default) | 20 × 10 = **200** | 60 |
| **Item price + fair share** (switch on) | 20 × (10 + 1) = **220** | 40 |
| **Typed by hand** | whatever the vendor agreed | stock value − refund |

Definitions, all in the **order's currency**:

- **Item price per unit** = the line's total ÷ its ordered quantity, at eight decimals. Not
  `base_unit_cost`, which keeps three: 3,000 bags for 1,000 would come back as 999.
- **Fair share per unit** = the line's share of every additional cost that sits on the vendor's
  bill (`! isPaidElsewhere()`), planned and typed on arrival, divided by the line's
  `quantity_received`. Costs paid to somebody else (a drawer, a manual payable) are never in it:
  the vendor never had that money.
- **Typed amount**: `0 < amount ≤ the "item price + fair share" figure` for the returned units.
  The vendor cannot refund more than they were billed for those units.
- All three are **less the units that were never billed** (below).

**Order-level cap, for every mode:** the refunds of all standing returns on the order together
stay `≤ vendor_amount − credited`. When a mode's figure would pass it, the server lowers it to what
is left and the page says so («المتبقي من فاتورة المورد …»). It covers a case the per-unit figure
gets wrong: **a credit was given.** «خصم من المورد» is order-level and tied to no line. Owed 1,100,
credit 110, paid 990: returning all 100 bags at item price would make 1,000 due, more than was
paid. The cap makes it 990.

### The vendor sent more than was ordered (2026-12-25)

The bill comes from the ordered quantity, so units past it cost nothing, although they sit on the
shelf at `base_unit_cost`. They **may be returned** like any other unit. They go back first and
bring nothing (`UnbilledGoods`). Ordered 100 for 1,000, received 120:

| Return | Refund | Still owed |
|---|---|---|
| 20 | 0 | 1,000 |
| 50 | 300 | 700 |
| 120 | 1,000 | 0 |

Two limits decide what is free, and the smaller one holds:

- **The line's own surplus**: received − ordered, less what already went back. Returning billed
  goods of one line is refunded in full while another line is over-shipped.
- **The order's surplus in money**: Σ (received − ordered) × item price over all lines, a short
  line counting as minus. 15 extra of one size against 15 missing of another at the same price is
  a swap the bill paid for, so returning those 15 is refunded.

Only standing returns count as gone back, so undoing a return gives its units back their place.
The free units are no loss either: §5.

Known gap: undo a free return while a later, refunded one stands, and the later refund keeps the
figure it was recorded with. The vendor is then owed too little. Undo the later one too, and
record it again.

The request carries `refund_mode: item_price | with_cost_share | custom` and, for `custom`, the
`amount`. The server computes the first two itself and never trusts a client figure for them.
The mode is stored on the return so the screen can say how the figure was reached.

---

## 5. What it does to stock

One transaction, all of it or none:

- Each returned line becomes a `stock_movements` row of a **new type `purchase_return`**
  («مرتجع للمورد»), outbound, through `InventoryService::recordMovement()`, the only path stock
  moves through.
- It draws **this order's own layers** in the chosen warehouse, **not FIFO**, oldest layer of
  them first. Each draw writes a `stock_batch_consumptions` row, like any other draw. A layer
  revalued by hand is drawn at its current `unit_cost`.
- **Stock value removed** = Σ drawn quantity × layer `unit_cost` (dinars: layers are always in
  dinars).
- **Lost value** = stock value removed − the units that were never billed (§4) − the refund, in
  dinars. For a dollar order both are converted at the order's `arrival_rate`, the rate that priced
  the stock. It may be negative if the vendor gives back more than the units cost us (a typed
  amount, or the fractions a layer's three-decimal cost drops); it is stored as it is.
- `purchase_order_items.quantity_received` **does not change**. The line gains a derived
  `quantity_returned` (Σ of its standing return lines).

Side effect to keep: because a return draws on the arrival's layers, **receipt reversal is
already refused** afterwards (`ArrivalBatchAlreadyDrawnOn`). That is correct; it needs no new
guard, only a test and a clear message.

---

## 6. What it does to money

### On the vendor's account

Two new `VendorPaymentType` cases, so `VendorPaymentSummary` stays the one place the numbers are
read from:

| Type | Label | Moves money? | Effect on "owed" | Treasury |
|---|---|---|---|---|
| `return` | «مرتجع للمورد» | no | −refund | `in` · new `MovementKind::VendorReturn` on the vendor's payable |
| `refund` | «استرداد من المورد» | **yes, into a drawer** | +amount | `in` on the drawer + `out` · new `MovementKind::VendorRefund` on the vendor's payable |

The `return` row is written by the return itself, linked to it, never by hand.

**The order's summary becomes:**

```
remaining  = vendor_amount − paid − credited − returned + refunded
refund_due = max(0, −remaining)     // the vendor owes us
```

So:

- **Order not fully paid:** the return lowers `remaining`. Nothing else happens. Example: owed
  1,300, paid 500, return 200: remaining 600.
- **Order already paid:** `remaining` goes below zero and `refund_due` appears. Example: owed
  1,300, paid 1,300, return 200: refund due 200. If the vendor has nothing else open, the payable
  shows «لنا عنده ٢٠٠» (already supported, §٢٠).
- **Mixed:** owed 1,300, paid 1,200, return 200: remaining −100, refund due 100.

### One vendor, two orders (decision 6)

There is one payable per vendor per currency, and `RecordVendorPayment::guardNoAdvance()` caps a
payment at the **vendor-wide** owed figure (`VendorPaymentSummary::forVendor()['owed']`), which
nets every order. So:

- Order A: fully paid, 200 returned, so the vendor owes us 200 on it.
- Order B: 500 still owed to the vendor.
- The vendor-wide owed is **300**, and the payable reads «علينا ٣٠٠», not «لنا عنده ٢٠٠».
- Paying B is capped at 300 until A's refund is recorded. Then the cap is back to 500.

**This is intended**, and it needs no change to the guard: the payable and `VendorPaymentSummary`
keep mirroring each other, and `treasury:post-vendor-payables` keeps agreeing. What it does need:

- `forVendor()` takes `returned` and `refunded` into its owed figure, the same way as the order's.
- **A clear refusal message** when a payment hits the cap because of a refund still due, naming
  the order: «لنا عند المورد ٢٠٠ على أمر الشراء ١٢٤ — سجّل الاسترداد أولاً». The general
  "no advance payment" message would leave the user guessing.
- The vendor's account section lists the orders with a refund due, so the user sees why the
  figure is lower.

### Recording the cash coming back

«استرداد من المورد» on the order's payments section (only while `refund_due > 0`), through the
existing `POST /vendors/{vendor}/payments` with `type = refund`, `purchase_order_id`, a drawer
(`treasury_account_id`) in the order's currency, `amount`, `paid_at`, and an optional receipt
photo. It can be recorded at once or days later, in one go or in parts.

Rules, under the vendor's lock like every payment:

- `amount ≤ refund_due` of the named order.
- The drawer is chosen by the same rule as any money coming in (`accountFor(…, incoming: true)`),
  so cash may land in the receiver's own custody, as a collected payment does; it must be in the
  order's currency.
- `client_token` makes a double tap the same refund.
- Reversed through the existing `POST /vendors/{vendor}/payments/{payment}/reverse`.

### Refund in the same step (2026-12-19)

When the vendor hands the cash back with the goods, the return page records both at once: the
user picks «استلمته الآن» instead of «ليس بعد», then the method, the drawer and the amount. Design:
`Docs/superpowers/specs/2026-12-19-return-refund-now-design.md`.

- The create body carries `cash_refund` (`method`, `treasury_account_id`, `amount`, optional
  `reference`). Without it nothing changes.
- **Cash due after the return** = `max(0, -(remaining - refund))`. The page shows the choice only
  when that is above zero, and only to a user with `vendors.payments.record`, which the request
  also asks for when `cash_refund` is present (403 otherwise).
- The amount opens on the whole cash due and may be lowered; the rest stays `refund_due` for
  «تسجيل استرداد» later.
- The refund is a normal `refund` row, dated `returned_at`, through `RecordVendorPayment`: same
  drawer rule, same guards. The drawer and the amount are checked first under
  `cash_refund.treasury_account_id` and `cash_refund.amount`.
- **One transaction:** a refused refund leaves no return. A repeated `client_token` answers with
  the first return and adds no second refund.
- Undoing the return still needs the refund reversed first.

**"No advance payment" still holds:** a payment or a credit on an order is capped at
`max(0, remaining)`, so nobody can pay the vendor for goods that went back.

---

## 7. What the order shows

- **Lines:** received, returned, returnable.
- **Badge:** «مرتجع جزئي» when something was returned, «مرتجع بالكامل» when every received unit
  of every line was returned.
- **Returns list:** date, lines and quantities, refund and its mode, lost value, reason, who, and
  whether it was reversed.
- **Payments section:** a "returned" figure beside paid and credited, and «للاسترداد» (refund due)
  with the "record refund" button.

---

## 8. Reversing a return

`POST /purchase-orders/{po}/returns/{return}/reversal` with a reason.

- Puts the units back on **the same layers** they left, through `CreditBackStockBatches`, as a
  new `return_reversal` movement whose `reverses_movement_id` is the `purchase_return` movement
  (each return movement is reversed at most once, so the partial UNIQUE on that column holds).
  The `purchase_return` movement itself **cannot** use `reverses_movement_id` to point at the
  arrival: that column is unique, and one arrival line can be returned several times. The link
  to the arrival lives on the return line instead.
- Reverses the return's `return` row on the vendor's account.
- **Refused if reversing it would leave the vendor having refunded more than is due.** Since
  `remaining` already includes `+ refunded`, that is: refused when `refunded > 0` and
  `remaining after reversal > 0`. The user reverses the cash refund first. (Example: paid 1,000,
  returns A 200 and B 200, refund 200 → remaining −200; reversing A gives 0 → allowed.)
- Refused inside a locked month. Nothing is deleted; the return is stamped `reversed_at`,
  `reversed_by`, `reversal_reason`, the same pattern `stock_arrivals` uses.

A wrong return is fixed by reversing it and entering a new one. Returns are never edited.

---

## 8.1 Lines the fund bought (2026-12-21)

The goods belong to the fund, so the refund does too. The return writes to the fund's cash ledger
(`investment_cash_entries`) in the same transaction, on the day the return is recorded. It does not
wait for the vendor's cash: the vendor owes the company, and the company settles with the fund.

| Row | When | Amount, in dinars |
|---|---|---|
| `vendor_return` «مرتجع للمورد» | the fund lines have a refund | that refund |
| `return_loss_by_company` | the company takes the loss, and there is one | stock value − never-billed units (§4) − refund, of the fund lines |

**Who takes the loss** is chosen on the return (`loss_borne_by`):

- `fund` (default): the fund gets the refund only. Its value falls by the difference, so the unit
  price falls for the partners of that day.
- `company`: the company adds the difference, and the fund ends where it started.

The choice only covers the fund's own lines. A loss on the company's lines is the company's anyway,
and a refund above the stock value is no loss: the fund keeps the gain either way.

**A dollar order** pays the fund back at `funding_rate`, the rate it paid at, not today's rate.

**Undoing the return** takes both rows back. On top of the rules in §8 it is refused when:

- the fund no longer has the cash (it was withdrawn or spent since), or
- a fund expense landed on these goods after the return and still stands. That expense was spread
  over fewer units, so putting units back would misprice them. Reverse the expense first.

**Reversing a fund expense** on goods is refused while a later return whose loss the company covered
still stands. The company already paid the fund for that share, so the fund would get it twice. Undo
the return first.

**Extra costs refunded by the vendor** still go to the company, not to the fund (backlog).

**Cancelling an order the fund paid for** returns the whole purchase to the fund as reversal rows.
Orders cancelled before this existed are repaired by hand with
`php artisan investment:return-cancelled-purchases`: it only lists them until `--apply` is given.

---

## 9. Database

**`purchase_order_returns`**

| Column | Notes |
|---|---|
| `id` | |
| `purchase_order_id` | FK |
| `warehouse_id` | FK, the warehouse the goods left |
| `currency` | the order's |
| `refund_mode` | `item_price` · `with_cost_share` · `custom` |
| `refund_amount` | decimal(…,2), in the order's currency |
| `stock_value` | decimal, dinars: what left the shelf at layer cost |
| `lost_value` | decimal, dinars, may be negative |
| `rate` | nullable, the rate used for a dollar order |
| `loss_borne_by` | nullable, `fund` · `company`: who takes the loss on the fund's lines (§8.1); null when the return holds none |
| `fund_lost_value` | nullable, decimal, dinars: the fund lines' part of `lost_value` |
| `reason` | string(500), required |
| `returned_at` | timestamp |
| `recorded_by` | FK users, nullOnDelete |
| `client_token` | nullable, unique per order: a double tap is the same return |
| `reversed_at` · `reversed_by` · `reversal_reason` | CHECK: `reversed_at` and `reversal_reason` both set or both null |

**`purchase_order_return_items`**

| Column | Notes |
|---|---|
| `purchase_order_return_id` | FK, cascade |
| `purchase_order_item_id` | FK |
| `stock_item_id` | |
| `quantity` | decimal(…,3), > 0 |
| `unit_price` · `unit_cost_share` | what the server computed, frozen |
| `refund_amount` | this line's part of the refund (largest remainder for `custom`, §11) |
| `stock_value` | dinars |
| `stock_movement_id` | FK, the `purchase_return` movement |

**`vendor_payments`**: nullable `purchase_order_return_id` (FK) on the `return` row; the type
column takes the two new values.

---

## 10. API

| Method | Path | Permission |
|---|---|---|
| `POST` | `/purchase-orders/{po}/returns` | `purchase_orders.return` (new) + `purchase_orders.view` |
| `POST` | `/purchase-orders/{po}/returns/{return}/reversal` | `purchase_orders.return` |
| `GET` | `/purchase-orders/{po}/returnables` | `purchase_orders.return` |
| `POST` | `/vendors/{vendor}/payments` with `type=refund` | `vendors.payments.record` (existing) |

`returnables` answers the page in one call: `refund_cap`, `currency`, `remaining` (the order's
figure before any new return, null on an order that does not count), `unbilled_value` (what is still
here beyond the bill, in money: §4), and per warehouse that still holds this order's layers, per
line: `returnable_quantity`, `unbilled_quantity`, `unit_price`, `unit_cost_share`,
`is_funded` (an older investor deal funds it, so it cannot be returned) and `is_fund_line` (the
fund bought it: returnable, and the refund goes to the fund). The page switches warehouse locally.

Create body:

```json
{
  "warehouse_id": 3,
  "lines": [{ "purchase_order_item_id": 41, "quantity": "20" }],
  "refund_mode": "item_price",
  "amount": null,
  "loss_borne_by": "fund",
  "reason": "Wrong print colour",
  "returned_at": "2026-12-18",
  "client_token": "…",
  "cash_refund": { "method": "cash", "treasury_account_id": 1, "amount": "200.00" }
}
```

`cash_refund` is optional: §6, "Refund in the same step". `loss_borne_by` is optional and defaults
to `fund`: §8.1.

Read side:

- `PurchaseOrderResource` gains `returns[]` and `return_state` (`none` · `partial` · `full`).
- `PurchaseOrderResource` also gains `can_return`; `PurchaseOrderItemResource` gains
  `quantity_returned`. The page's figures come from `returnables`, so the order resource stays
  cheap to load.
- The order's payments summary gains `returned`, `refunded` and `refund_due`.
- Audit: a new `AuditSubject` for returns; the order's log shows them.
- `Docs/openapi.json` updated.

---

## 11. The app

**«إرجاع للمورد»** button on the purchase order page, for a `completed` order with something
returnable and the `purchase_orders.return` permission. It stands next to «التراجع عن الاستلام»,
so each one carries a line that says when to use it:

| Button | Line under it | When |
|---|---|---|
| «التراجع عن الاستلام» | «الاستلام سُجّل بالخطأ» | The receipt itself was a mistake |
| «إرجاع للمورد» | «البضاعة وصلت ثم أُعيدت» | The goods arrived and are going back |

It opens a page of its own, `/purchase-orders/return` (`ReturnToVendorPage`). The page asks only
what this return needs:

```
إرجاع للمورد
مطبعة النور، أمر الشراء ١٢٤

من المخزن الرئيسي                          إرجاع الكل
أكياس ٣٠×٤٠                       [ 20 ]  من ٨٠ كجم
أكياس ٢٠×٣٠        ممول من صفقة مستثمر، لا يُرجَع

يردّ المورد                                مبلغ آخر
200.00 د.ل
بسعر الشراء
مع حصته من تكاليف الفاتورة، 20.00 د.ل          ( )

يُخصم 100.00 د.ل من المستحق للمورد
هل استلمت 100.00 د.ل؟      [ليس بعد | استلمته الآن]

سبب الإرجاع
[                                               ]
─────────────────────────────────────────────────
[            إرجاع ٢٠ كجم للمورد                 ]
```

- **Goods first.** The money shows once a quantity is typed. The warehouse picker shows only when
  the order's goods are in more than one warehouse.
- **The refund** opens on the purchase price. The switch for the bill's costs shows only where it
  changes the figure; «مبلغ آخر» swaps the figure for a box, and «العودة لسعر الشراء» goes back.
  The cap is mentioned only when it lowers the figure on screen. Units that were never billed are
  said the same way, so a refund of zero has its reason under it.
- **Where the refund goes** is said in one line (off what is owed), and the question about cash
  shows only when some is due (§6). A reference is asked for a bank transfer alone.
- Lines of an older investor deal are shown greyed with the reason, not hidden.
- Lines the fund bought can be picked and say so. When one is being returned, the page asks who
  takes a loss: «الصندوق» (chosen at first) or «الشركة».
- The button stays in reach and names what goes back. Pressing it with an answer missing scrolls
  to that answer. A refusal from the server is printed above it, and nothing typed is lost.
- The page cannot be left while the return is being sent.
- After saving, the order is read again. If cash is still due, the payments section shows
  «للاسترداد ٢٠٠ د.ل» with «تسجيل استرداد» (drawer picker in the order's currency, amount
  pre-filled with the amount due).

---

## 12. Out of scope for version 1 (backlog)

- **Returning lines funded by an older investor deal.** Fund lines are done (§8.1).
- Paying the fund its part when the vendor refunds an extra cost.
- Keeping a returned amount as credit toward the vendor's next order.
- A «خسارة المرتجعات» line in the P&L losses section.
- Returns on orders that predate the treasury.
- Replacing the returned goods (exchange): that is a new purchase order today.

The two BACKLOG entries on customer returns («المرتجع بعد الاستلام», «المرتجع يعيد بضاعة الصفقة»)
are about **customer** returns and are not touched by this.

---

## 13. Tests the build must have

Backend (feature tests):

- Partial return of one line; a return across two lines; two returns on the same order until
  nothing is left; a third is refused.
- Returning more than is on the shelf (units already used or moved to another warehouse) is
  refused.
- Draws the order's own layers, never an older layer of the same item from another order.
- The three refund modes, including the cost share only counting vendor-bill costs, and `custom`
  above the cap refused.
- Order-level cap: after a credit, the refund stops at `vendor_amount − credited`.
- A price with fractions: returning everything refunds the whole bill.
- An over-shipped order: the surplus alone refunds nothing, past it the rest is paid for, over two
  returns and after an undone one; a surplus that makes up for a short line is refunded; the
  company covers no loss on it for the fund.
- Unpaid order: `remaining` drops, no refund due. Paid order: refund due appears, payable reads
  «لنا عنده» when the vendor has nothing else open. Mixed case.
- One vendor, two orders: paying the other order is capped at the net figure with the
  refund-due message, and the full amount is allowed once the refund is recorded.
- Refund into a drawer: drawer up, payable back to zero, capped at refund due; reversal of it.
- Paying the vendor after a return is capped at the new remaining.
- Funded line refused; order predating the treasury refused; not `completed` refused.
- Receipt reversal is refused after a return.
- Reversing a return puts stock back on the same layers; refused while a refund depends on it.
- Dollar order: refund in dollars, lost value in dinars at `arrival_rate`.
- Permissions: without `purchase_orders.return`, 403.
- Double tap with the same `client_token` makes one return.

App: the page's caps and three-mode preview, funded lines greyed, the refund button only while
something is due.

---

## 14. Left to the builder

- Where the actions live (`PurchaseOrder` domain, through `PurchaseOrderService`, using
  `VendorService` / `InventoryService` for stock, as receipt and reversal do).
- The exact form of the reversal movement (§8).
- How a line's vendor-bill cost share is read: from the allocation already stored, or recomputed
  from the costs. It must agree with `vendor_amount`.
- How `custom` is split over lines (largest remainder by each line's "with share" value).
- `MovementType` flags for `purchase_return` (inbound/outbound, investor buckets): it is an
  outbound draw that is none of sold, damaged or short.
- Index and decimal precision choices, matching the existing tables.
