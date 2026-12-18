# Order bundles — مجموعات الطلبيات

> **Status: built on 2026-12-09** (server and staff app; uncommitted until the owner commits).
> Written in English by request; the shipped UI strings stay Arabic like the rest.
> This is a fresh design. It does not resume the dropped "multi-section orders" work: no
> sub-codes like 1800-1, and no change to how an order works.

---

## 1. Why

A customer often wants several things at once: printed bags we make, plain stock, and products
an outside vendor makes, sometimes from two vendors. Today that has to be several unrelated
orders, and the new-order screen refuses the mix with:

> المنتجات التي ينفّذها مورد خارجي تُطلب في طلبية مستقلة — افصلها عن باقي المنتجات

("Products made by an external vendor are ordered in a separate order — split them from the
other products.")

The owner wants:

- the orders to stay ordinary orders, each working exactly as today;
- a **group** that ties them together for one customer;
- to create the group **while taking the order**, so the clerk never meets that error;
- to also create a group **on its own** and add orders to it later;
- to ship the group **as one Nawris parcel**, or ship its orders separately.

## 2. Goals, non-goals, anti-goals

**Goals**

1. A bundle entity: one customer, any number of orders of any kind (standard, no-production,
   outsourced from any vendors).
2. The new-order screen splits the products into several orders automatically when they
   cannot share one, and lets the clerk move products between those orders by hand.
3. Saving that screen creates the bundle and all its orders in one go, all or nothing.
4. A bundle page: its orders, their statuses, money totals, adding and removing orders, and
   "ship together".
5. Bundles can be created without the new-order screen, and existing orders attached to them.

**Non-goals (this round)**

- One payment spread across the bundle's orders. Payments stay per order (§9, phase 4).
- One invoice PDF or one customer message for the whole bundle.
- The customer app. Its basket keeps refusing mixed products (`CartRefusal.differentGroup`).
- Editing several orders on one screen after creation. Each order is edited on its own page,
  as today.
- A "usual vendor" on products, which would let the split go by vendor too (§9, later).

**Anti-goals (failure even if it "works")**

- Any change to how a single order behaves: its status flow, its production flow, its vendor,
  its payments, its stock, its reports. A bundle only *links* orders.
- Weakening `GuardOneBench` or `OutsourcedOrderNeedsAVendor`. The server still checks every
  order with today's rules; the screen just never builds an order those rules would refuse.
- A clerk who takes a plain single order seeing anything new in their way.

## 3. What exists today (and is reused)

| Piece | Where | Role in this design |
|---|---|---|
| One bench per order | `Domain/Order/Actions/GuardOneBench.php`, `ProductionMode::orderGroup()` (`shared` / `exclusive`) | The split rule. Kept as is. |
| One vendor per order | `orders.vendor_id`, `OutsourcedOrderNeedsAVendor` | Each outsourced order in a bundle has its own vendor. |
| Order creation | `CreateOrder` (own `DB::transaction`), `StoreOrderRequest`, `OrderData` | Called once per order inside the bundle transaction. |
| Shared Nawris parcel | `POST /carrier/parcels {order_ids}` → `CarrierService::dispatchGroup` → `DispatchToNawris::group` | "Ship together" calls this, unchanged. Its guards stay: same customer, same city and region, same phone, same delivery payer, every order Ready or Resend, Delivery fulfilment, no open parcel. |
| Send-together picking | `frontend/.../orders/presentation/views/orders_page.dart`, `widgets/send_together.dart`, `carrier/usecases/lodge_order.dart` (`LodgeOrdersTogether`) | The bundle page reuses `LodgeOrdersTogether` and the same client-side checks. |
| Staff app bench checks | `frontend/.../orders/models/one_bench.dart`, `vendor_requirement.dart`, `products/models/production_mode.dart` (`isOrderedAlone`) | The split logic in the new screen is built on these. |

**Delivery is not touched.** `orders.delivery_price` is the city's rate copied onto the order,
outside `grand_total`; the courier collects the real fee per parcel. Bundled orders keep the
city rate each, exactly like orders shipped in a shared parcel today. Whatever a shared parcel
does with `delivery_cost` when we pay delivery stays as it is.

**Name clash.** `order_group` already means `shared`/`exclusive` on products (and is sent to the
customer app), and the treasury screen has a Flutter class `OrderGroup`
(`frontend/lib/features/treasury/presentation/viewmodel/account_order_cubit.dart`). So the code
name is **bundle** everywhere: table `order_bundles`, model `OrderBundle`, column
`orders.order_bundle_id`, routes `order-bundles`. The UI says «مجموعة».

## 4. Data

### `order_bundles` (new)

| Column | Notes |
|---|---|
| `id` | |
| `code` | Shown to staff. Format **`G` + id** (G12), allocated like customer and product codes. *Builder's call, see §10.* |
| `customer_id` | FK customers, restrict. Every order in the bundle belongs to this customer. |
| `notes` | nullable text |
| `client_token` | nullable, unique with `customer_id`. Same idea as `PlaceOrderOnce`: a resent create returns the first bundle instead of making a second set of orders. |
| `created_by` | FK users, nullable |
| timestamps, `deleted_at` | Soft delete, like orders. |

No stored status and no stored money. Both are derived from the orders (§6).

### `orders.order_bundle_id` (new column)

Nullable FK to `order_bundles`, `nullOnDelete`, indexed. An order is in at most one bundle.

### Rules

1. **One customer.** An order joins a bundle only if `order.customer_id = bundle.customer_id`.
2. **Joining and leaving** are allowed while the order is not closed
   (`OrderStatus::isClosed()`) and has no open Nawris parcel. After that the order stays where
   it is, so the bundle keeps telling the truth about what was shipped together.
3. **Instant orders** (`order_type = instant`) cannot join. They are counter sales, handed over
   on the spot.
4. **Compensation orders** stay a single-order flow. An existing compensation order may be
   attached to a bundle later, but none is *created* inside one:
   - `POST /order-bundles`, `POST /order-bundles/{bundle}/orders` and `POST /orders` with an
     `order_bundle_id` refuse `is_compensation: true` with a 422.
   - On the new-order screen, turning compensation on hides the group field and freezes the
     screen at one card: mixing benches shows today's refusal, exactly as now. While the screen
     has two cards or a group is chosen, the compensation switch is hidden.
   *My call: compensation orders point at one original order and are free; splitting them adds
   cases with no clear use.*
5. **Requested orders** (from the customer app, status `requested`) may be attached by staff.
6. **Empty bundles** are allowed (a bundle made on its own, orders to come).
7. **Deleting a bundle** soft-deletes it and sets `order_bundle_id` to null on its orders. It
   never deletes an order. It is allowed only while **every** order in it could still leave
   under rule 2 (none closed, none in an open Nawris parcel), so it cannot erase the record rule 2
   protects. Otherwise it is refused with a message naming the orders that hold it. *My call.*
8. **Deleting an order** leaves its `order_bundle_id` as it is. The bundle shows its live orders
   only, as every list does.

## 5. Server API

Permissions: reading follows the existing order-view permission; creating, attaching,
detaching and deleting need `orders.manage`. Ship together needs `carrier.manage`, as today.

| Method & path | What it does |
|---|---|
| `GET /order-bundles` | List. Filters: `search` (code, customer name or phone), `customer_id`, `has_open_orders`. Each row: code, customer, order count, counts by status, money totals (§6). |
| `GET /order-bundles/{bundle}` | One bundle with its orders, each in the same shape as the orders list rows (including `nawris_parcel`). |
| `POST /order-bundles` | Create. Body: the **shared fields once at the top level** (`customer_id`, branch, city, area, recipient name and phone, address, delivery payer), the bundle's own `notes`, `client_token`, and **optional** `orders[]`, each holding only the per-order fields of §7 (lines, vendor, design source and designs, design fee, discount, additional cost, notes, urgent, tracking number). The compensation keys are prohibited there. One transaction: create the bundle, then call `CreateOrder` for each order with the shared fields copied in and `order_bundle_id` set. Any refusal rolls everything back, and the 422 names which order failed (`orders.1.items`, `orders.2.vendor_id` …). |
| `GET /order-bundles/{bundle}/logs` | The bundle's history, behind `logs.view` like every other `/logs` route. |
| `PATCH /order-bundles/{bundle}` | Edit `notes`. |
| `DELETE /order-bundles/{bundle}` | Rule 7. |
| `POST /order-bundles/{bundle}/orders` | Create **new** orders inside an existing bundle. Same `orders[]` body and transaction as above. |
| `POST /order-bundles/{bundle}/attach` | Body `order_ids[]`. Attach existing orders (rules 1–5). All or nothing. |
| `DELETE /order-bundles/{bundle}/orders/{order}` | Detach one order (rule 2). |

`StoreOrderRequest` also gains an optional `order_bundle_id`, so a single order can be created
straight into a bundle from today's endpoint.

`OrderResource` gains `bundle: {id, code, orders_count} | null`, and `OrderFilters` gains
`bundle_id`.

Every create, attach, detach and delete is written to the audit trail the way other order
changes are.

## 6. Derived figures

Computed from the bundle's live (not soft-deleted) orders:

- **Which orders count for money:** every live order **except** Cancelled and Request rejected.
  Those still appear in the list and the status counts, but a cancelled order that was never
  paid would otherwise show as debt the customer does not owe. *My call.*
- **Totals:** sum of `grand_total`, sum of `paid_amount`, sum of `remainingAmount()`.
  Remaining is summed **after clamping each order at 0**, the same way
  `BuildNawrisPayload::amountToCollectFor` does, so one overpaid order does not hide another's
  debt.
- **Progress:** counts of orders by status; "all ready" when every open order is Ready or Resend.
- **Can ship together:** at least two orders pass the shared-parcel guards in §3. Worked out
  **in the app**, with the same `whyNotSendTogether` checks the orders list already uses: the
  `Order` context may not depend on `Carrier` (backend RULES §3), and the server still refuses
  anything wrong when the parcel is sent. When only some orders pass, the page offers to ship
  those and says why each other order is left out.

**How a failing order is named.** `CreateOrder` throws failures keyed `vendor_id`, `items` …,
and `app/` may not catch them to re-key. So the bundle action announces the order's index to a
request-scoped `FailureScope` before each order, and the one exception renderer in
`bootstrap/app.php` prefixes the keys (`orders.2.vendor_id`); a failure with no field becomes
`orders.2`. *My call; plan Task 2.*

## 7. The new-order screen

File today: `frontend/lib/features/orders/presentation/views/new_order_page.dart`.

### Shape

```
Customer · Branch · City / Area · Recipient · Phone · Address · Who pays delivery
Group: [ None ▾ | New group | G12 (existing, this customer) ]

┌ Order 1 · In-house ───────────────────────────────┐
│ Printed bags ×500                 [Move to… ▾]    │
│ Plain boxes ×200                  [Move to… ▾]    │
│ Design source · Designs · Design fee              │
│ Discount · Additional cost · Notes · Urgent       │
├ Order 2 · Outsourced · Vendor [Al-Fajr ▾] ────────┤
│ Mugs ×100                         [Move to… ▾]    │
├ Order 3 · Outsourced · Vendor [Nour ▾] ───────────┤
│ Pens ×300                         [Move to… ▾]    │
└ [+ Add order]        [ Save: 3 orders, 1 group ] ─┘
```

**Entered once, copied to every order:** customer, branch, city and area (fulfilment), recipient
name and phone, address, delivery payer. Keeping these identical is what lets the bundle ship as
one parcel later.

**Entered per order card:** lines, vendor (outsourced cards only), design source and designs,
design fee, discount, additional cost, notes, urgent, tracking number.

### How lines are placed

A card's *bench* is the `orderGroup()` of its lines: `shared` (in-house and no-production) or
`exclusive` (outsourced). A line fits a card when the bench matches, or the card is empty.

1. **Adding a product** puts it in the card the clerk is working in if it fits; otherwise in
   the first card it fits; otherwise in a **new card**, created automatically, with a short note
   «ستُحفظ كطلبيتين في مجموعة واحدة» ("will be saved as 2 orders in one group").
2. **Move to…** on a line lists the other cards it fits, plus «طلبية جديدة» ("New order").
   Cards it does not fit are not listed, so the screen cannot build an order the server
   refuses.
3. **Two vendors:** products carry no vendor, so all outsourced lines first land in one
   outsourced card. The clerk moves some to "New order" and picks a vendor on each card.
4. **"+ Add order"** adds an empty card, for example to split two in-house jobs with different
   deadlines.
5. An empty card is removed when it loses its last line; a card that was never filled is
   dropped on save.
6. When a card turns outsourced or back, its vendor field appears or disappears, using
   `vendorRequirementFor()` as today.

### What Save sends

| Cards | Group field | Call |
|---|---|---|
| 1 | None | `POST /orders` — **exactly today's call; nothing new for a plain order** |
| 1 | Existing bundle | `POST /orders` with `order_bundle_id` |
| 1 | New group | `POST /order-bundles` with one order |
| 2+ | None or New group | `POST /order-bundles` with all orders (the group field switches itself to "New group" when the second card appears) |
| 2+ | Existing bundle | `POST /order-bundles/{bundle}/orders` |

Save stays disabled until every card is complete (lines, vendor where required), the same
`_isComplete` idea as today, per card. On a 422 the failing card is highlighted with its message.
On success with one order, open that order as today; with several, open the bundle page.

## 8. Other screens

- **Bundle page (new):** code, customer, notes; the orders with status, production flow,
  vendor, total and remaining; the totals from §6. Actions: add a new order (opens the new-order
  screen with the customer and bundle filled in), attach existing orders (a picker of this
  customer's open, unbundled orders), remove an order, ship together, edit notes, delete.
- **Ship together:** picks the bundle's orders that pass the guards and calls
  `LodgeOrdersTogether`. The server's refusal messages are shown as they are.
- **Bundles list (new):** reached from the orders area. Search, filter by customer, "has open
  orders".
- **Order detail:** a chip «مجموعة G12 · ٣ طلبيات» linking to the bundle page, plus "Add to a
  group" / "Remove from group" while rule 2 allows.
- **Orders list:** the same chip on the order card. The server accepts `bundle_id` as an orders
  filter, but the app shows a bundle's orders on the bundle page rather than as a list filter.
- **Customer page:** not this round.

## 9. Phases

1. **Server:** migration, model, rules, endpoints, `OrderResource.bundle`, the filter, tests.
2. **Staff app, bundle basics:** bundle page, bundles list, chips, attach and detach, ship
   together.
3. **Staff app, new-order screen:** the cards, the automatic split, Move to…, and the Save
   matrix in §7.
4. **Later, not in this round:** one payment spread across the bundle's orders; one invoice for
   the bundle; a "usual vendor" on products so outsourced lines split by vendor on their own;
   the customer app.

## 10. Left to the builder

- The exact code format of a bundle (proposed `G12`) and how it is allocated.
- Route and controller names, within the shapes in §5.
- How the bundle list counts are queried (a subquery or `withCount`), as long as the list stays
  one query plus eager loads.
- The Flutter structure of the card-based form: extending `new_order_page.dart` or splitting it
  into widgets. The single-card case must look and behave like today's screen.
- Wording of the new Arabic strings, following the tone of the existing ones.

## 11. One set of delivery details per bundle

*Added 2026-12-11, owner's decision, after Primula's `GroupContactSync`.* Orders in a bundle keep
the same delivery details, so the bundle can always ship as one parcel or be collected together.

**The details:** the address (city, region, and so office pickup or delivery, and the street, moved
as one field), the recipient's name, the recipient's phone, and who pays delivery.

**When one order changes them, the others follow** (`SyncBundleDelivery`, in the same transaction):

| Change | Path | The other orders |
|---|---|---|
| Edit form | `PUT /orders/{order}` | Take the fields that edit moved, and only those. |
| Who pays delivery | `PATCH /orders/{order}/delivery-payer` | Take the new payer. |
| Attach | `POST /order-bundles/{bundle}/attach` | The joining orders take the details of the bundle's oldest open order. |
| New orders into a bundle | `POST /order-bundles/{bundle}/orders`, `POST /orders` with `order_bundle_id` | Same: the oldest open order's details are written over what the request sent. |

**Each other order meets the rules it would meet if it were edited directly.** A field it cannot
take is kept, and the order is named in `meta.bundle_sync.skipped` with why:

- a closed order (delivered, settled, cancelled, rejected) takes nothing;
- an order out for delivery keeps its city, region and phone (its name and, if the city does not
  move, its street still follow);
- an order waiting at the counter that would get a delivery city moves to «إعادة إرسال», as the
  edit form moves it today, and is skipped when the user lacks that status's permission;
- an order in an open courier parcel keeps its payer: the parcel's payer changes for all its
  orders at once, through the existing parcel path.

These are decided before anything is written; nothing catches an exception (RULES: throw, never
catch). Every copied change is in that order's audit trail.

**Attach is all or nothing.** A joining order that cannot take a detail refuses the whole attach
with a 422 on `order_ids`, so a bundle never gains an order that travels under another address.

**Moving orders to «إعادة إرسال» needs a yes.** When the change would move another order of the
bundle from «استلام مكتب» to «إعادة إرسال», the request is refused with a 422 before anything is
written: `data.reason: bundle_resend_needs_confirmation` and `data.orders: [{id, code}]`. The app
shows them and sends the same request again with `confirm_bundle_resend: true`. An order alone
in the change moves as it always did, with no question.

**Response.** `meta.bundle_sync: {bundle_code, updated: [codes], skipped: [{code, reason}]}` on the
edit and payer responses, absent when nothing had to follow.

**Locks.** The bundle row first, then the changed order, then the others in ascending id, the
same order every bundle path takes.
