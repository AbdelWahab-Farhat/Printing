# Order bundles: readiness, search and a shorter page

> **Status: approved and built on 2026-12-23. The server must be deployed before the app.**
> Extends [ORDER-BUNDLES-DESIGN.md](ORDER-BUNDLES-DESIGN.md). Written in English like that document;
> the UI strings stay Arabic. "Bundle" in the code is «مجموعة» on screen.

## 1. Why

Staff open every order of a bundle to learn whether it can be handed over. After this change the
bundle tag on any order card answers that by itself, the bundles list can be searched and filtered
by it, and the bundle page is short enough to read at a glance.

**Goals**

1. One readiness answer per bundle, the same on every screen.
2. A coloured tag, `مجموعة G7 · 2/3 جاهزة`, on every order of the bundle.
3. Four list filters, and search that also finds a bundle by the number of an order in it.
4. A compact bundle page with folded orders and short reasons for a blocked shipment.

**Non-goals:** new order statuses, a manual bundle status, a bundles tab in the bottom bar, a second
bundles page, bundle notifications or statistics, bundle results in the general orders search.

**Failure even if it "works":** any change to order statuses, money, stock, shipments, the Nawris
integration, or who can do what.

## 2. Decisions

| # | Decision | Chosen by the owner | Rejected |
|---|---|---|---|
| 1 | Where readiness is worked out | On the server, at each read, never stored | A stored column: many paths move an order (undo, reinstate, unsettle, carrier updates, delete, restore) and one missed path leaves a wrong colour. Working it out in the app: a second copy of the rule. |
| 2 | Permissions | Reuse `orders.view` and `orders.manage` | New bundle permissions |
| 3 | Searching a number | Exact: bundle `G7` or order `7` | Partial matching |
| 4 | Cancelled orders | Left out of the count, still listed | Counted |
| 5 | Empty and fully cancelled bundles | Grey with a clear label, only under «الكل» | Also under «المفتوحة» |

**No migration.** Existing bundles are covered the moment the server is deployed.

## 3. The readiness rule

Each live (not deleted) order of a bundle is read three ways:

| Question | Yes for |
|---|---|
| **Does it count?** | Every status except `cancelled` and `request_rejected` |
| **Is it ready?** | `ready`, `office_pickup`, `out_for_delivery`, `returned_courier`, `returned_carrier`, `returned_office`, `resend`, `delivered`, `settled` |
| **Is it delivered?** | `delivered`, `settled` |

The bundle's state follows, first match wins:

| State | When | Tag text | Colour |
|---|---|---|---|
| `empty` | It has no orders | لا توجد طلبيات | Grey |
| `all_cancelled` | It has orders, none counts | كل الطلبيات ملغاة | Grey |
| `delivered` | Every counted order is delivered | مكتملة التسليم | Blue |
| `ready` | Every counted order is ready | 3/3 جاهزة | Green |
| `partially_ready` | At least one is ready | 1/3 جاهزة | Yellow |
| `not_ready` | None is ready | 0/3 جاهزة | Grey |

What follows from it:

- **Partial receipt** is not a status. It is a mark on a delivered order, so the order counts as
  ready and delivered.
- **A returned order** stays ready, and keeps the bundle open.
- **Mixed-item orders** need nothing extra: an order has one status and reaches `ready` as a whole.
- **Settlement is not required** for `delivered`.
- **Undo, cancel, reinstate, attach, remove, delete and restore** need no code of their own: the
  next read gives the new answer.
- **Ready does not mean shippable.** The ship button keeps its own checks (§7).

**In code:** two exhaustive `match` methods on `OrderStatus`, with no `default`, so a status added
later cannot be forgotten. One class in `Domain/Order/Support` turns the counts into a state. The SQL
in §4 and §5 builds its status lists from those same methods, never from typed-out values.

## 4. Server API

All changes add to the API. Installed app versions keep working.

**`readiness`** is added to each bundle (list and detail) and to the `bundle` object on each order:

```json
"readiness": { "state": "partially_ready", "ready_count": 2, "active_count": 3, "delivered_count": 0 }
```

- `active_count` is the denominator on the tag. `orders_count` keeps its meaning (every live order),
  so a bundle of 3 with one cancelled sends `orders_count: 3`, `active_count: 2`.
- On orders, the figures are extra conditional counts on the existing eager load of `bundle`, in one
  shared definition used by both the orders list and the single order. No extra query per row.
- On bundles, they are read from the orders already loaded for the totals.

**`GET /order-bundles?state=`**

| Value | Label | Bundles with |
|---|---|---|
| `open` | المفتوحة | at least one counted order not delivered |
| `not_ready` | غير جاهزة | at least one counted order not ready |
| `ready` | جاهزة | all counted orders ready, at least one not delivered |
| absent | الكل | no restriction |

`not_ready` and `ready` together make up exactly `open`. An unknown value is ignored, like the other
filters. `has_open_orders` stays: the bundle picker and older app versions use it.

**Permissions:** unchanged. Reading needs `orders.view`, managing needs `orders.manage`, shipping
needs `carrier.manage`, all enforced on the routes today. There is no permission that hides order
prices from someone with `orders.view`, so bundle totals have no hidden figures to protect.

## 5. Search

The bundles search sorts the term the way the orders search does (`OrderSearchTerm`), which already
handles spaces and Arabic digits:

| Typed | Finds |
|---|---|
| `7`, `1879` | Bundle `G7` / `G1879`, or the bundle holding live order `7` / `1879`. Exact. |
| `G7`, `g7`, `g 7`, `A991` | The bundle with that code, or bundles of the customer with that code. Exact. |
| `0911…` | Bundles of customers whose phone starts with it |
| Anything else | Bundles of customers whose name contains it |

- Repeated spaces inside a name are collapsed first, in the bundles search only. `OrderSearchTerm`
  itself is not changed, so the general orders search behaves as before.
- A bundle appears once however many of its orders match. Order stays newest first.
- Search combines with the chosen filter, across all pages.
- **Lost compared with today:** finding a bundle by the middle of a phone number, or by a number
  inside a customer's name. The orders search has the same limits.

## 6. App: tag and list

### Colours

One extension on `ColorScheme` in `core/theme/app_tones.dart`, and one mapping from state to tone,
used by the tag, the list icon and the bundle page.

| Tone | Dark text / fill | Light text / fill |
|---|---|---|
| Grey | `#94A3B8` / `#293337` | `#475569` / `#E2E8F0` |
| Yellow | `#FACC15` / `#39351C` | **`#856600`** / `#FEF3C7` |
| Green | `#4ADE80` / `#18392A` | `#15803D` / `#DCFCE7` |
| Blue | `#93C5FD` / `#25364B` | `#1D4ED8` / `#DBEAFE` |

The spec's light yellow `#927000` has a contrast of 4.15 on its fill. `#856600` has 4.84, above the
usual minimum of 4.5. Order status colours do not change.

### Tag

- Shown wherever the order card shows it today, and on the order page. A tap opens the bundle.
- **The code and the count are separate text widgets.** In one Arabic string, `G7 · 2/3` becomes a
  single left-to-right run and the count is drawn on the wrong side of the code.
- If `readiness` is missing (app newer than server), the tag is grey with today's text.

### Keeping the tags on screen in step

Today, coming back from an order replaces only that order's row. In the orders list and the filtered
orders list:

| What happened | What the list does |
|---|---|
| Came back from an order still in the same bundle, or newly in one | Copies that bundle's fresh figures to every loaded row of the bundle. No request. |
| Came back from an order that left its bundle or changed it, or whose bundle gained or lost orders meanwhile | Reads the list again; the old bundle's new figures are not in the answer |
| Came back from the bundle page, opened from a tag | Updates the loaded rows from the orders the bundle page was holding, and takes the tag off those no longer in it. No request, and the list keeps its place. Left with a move or a re-read still unanswered, the page does not know the result, so the list reads itself again. |

Changes made by other staff show at the next refresh, as today. No live sync is added.

### List page

> **The look below was replaced on 2026-12-25** by
> [the list redesign](../superpowers/specs/2026-12-25-order-bundles-list-redesign-design.md): a ring for
> readiness, one filter bar, and only the opened bundle's row changing on the way back. The filters,
> the search and the empty result still hold.

```
[ رقم المجموعة · العميل · الهاتف · رقم طلبية        🔍 ]
( المفتوحة )  ( غير جاهزة )  ( جاهزة )  ( الكل )

┌───────────────────────────────────────────────┐
│ [layers]  G7                  المتبقي 250.00  ‹ │
│           Eyad Fhima · 3 طلبيات                 │
│           2/3 جاهزة                             │
└───────────────────────────────────────────────┘
```

- The chips replace the switch. «المفتوحة» is the default, and the choice survives opening a bundle
  and coming back.
- Only the icon and the readiness text take the readiness colour. The remaining amount keeps its own.
- **Nothing found under a filter other than «الكل»:** the page says the bundle may be among the
  completed ones and offers «ابحث في الكل», which keeps the search term.

## 7. App: bundle page

```
مجموعة G7                                     ⋮
┌───────────────────────────────────────────────┐
│ Eyad Fhima · A991                  [1/2 جاهزة] │
│ ملاحظات المجموعة …                          ✎ │
├───────────────────────────────────────────────┤
│   الإجمالي         المدفوع         المتبقي     │
└───────────────────────────────────────────────┘
[ + طلب جديد ]          [ ربط طلبات ]
[ إرسال معاً للنورس ]
طلبية #1880: لم تجهز بعد

الطلبيات (2)
#1879  مطبوع        [جاهزة]        150.00      ⌄
#1880  تصنيع        [قيد التصنيع]   300.00      ⌄
```

- **Header:** the bundle number appears only in the title bar. Totals keep today's figures.
- **Delete** moves into the ⋮ menu, shown only with `orders.manage`. The confirmation keeps saying
  that the orders stay.
- **Orders** start folded, in today's order. Several can be open at once, and they stay open when the
  page reloads. An open row shows the existing order card unchanged; tapping that card opens the
  order. «إزالة من المجموعة» sits under the open card, with today's conditions. This follows the
  print schedule's folded rows.
- **Empty bundle:** «لا توجد طلبيات في هذه المجموعة», with the management buttons still there.

### Why it cannot ship

The choice of which orders ship together, the confirmation and the request do not change. Only the
explanation does:

- Orders held back for the same reason share one line. Not ready yet reads
  «بانتظار جاهزية 3 طلبيات». A tap on the line lists the order numbers.
- A single order keeps its number in the line: «طلبية #1879: …».
- **A disabled button always has a reason.** One ready order with nothing else waiting reads
  «الإرسال معاً يحتاج طلبيتين على الأقل». No order left to send reads «لا توجد طلبيات قابلة للإرسال».
- The server still checks customer, address, phone, delivery payer, status and open parcels, and
  refuses a second send.

## 8. Kept as they are

- Closed orders (delivered, settled, cancelled, rejected) and orders in an open Nawris parcel cannot
  be removed from a bundle, and a bundle holding one cannot be deleted.
- One bundle per order, one customer per bundle, and shared delivery details across the bundle.
- A new order can be added to a completed bundle, which reopens it.

## 9. Build order

Tests come first in every step. **The server is deployed before the app.**

1. **Readiness rule (server):** the `OrderStatus` methods and the readiness class.
   *Tests:* every status, each state, the mixed cases in §3.
2. **API (server):** `readiness` on bundles and orders, the `state` filter, the search, the
   regenerated `Docs/openapi.json`.
   *Tests:* each filter, `not_ready` + `ready` = `open`, each kind of search, no duplicates, query
   counts that do not grow with rows, permissions, and readiness after undo, cancel, reinstate,
   attach, remove and delete.
3. **Colours, model and tag (app).**
   *Tests:* each state in dark and light, code and count in the right order in RTL, missing
   `readiness`.
4. **List (app):** chips, row, empty result, and tags kept in step.
   *Tests:* default filter, search with a filter, «ابحث في الكل», each row of the table in §6.
5. **Bundle page (app):** header, menu, short buttons, folded orders, grouped reasons.
   *Tests:* button labels uncut on a narrow phone, folds kept after a reload, each reason line,
   controls hidden without `orders.manage`.
6. **Check:** both full test suites and static analysis, with the existing bundle tests still passing
   apart from those that describe the replaced switch, labels or layout.

## 10. Left to the builder

Class and method names, whether the list row extends `PlaceCard` or becomes its own widget, and the
final wording of new Arabic strings in the tone of the existing ones.
