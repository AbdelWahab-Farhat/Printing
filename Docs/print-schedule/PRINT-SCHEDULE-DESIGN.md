# Print schedule — جدول الطباعة

> **Status: built.** The two tabs, the status colours and the rules marked 2026-12-23 below come from
> [PRINT-SCHEDULE-TABS-PLAN.md](PRINT-SCHEDULE-TABS-PLAN.md). Written in English by request; UI strings stay Arabic
> like the rest of the app. The owner's full requirements (sections 1–17, in Arabic) are the
> source; this document is how they map onto the system as it is today, and the calls made
> where the requirements were silent or contradicted themselves.

---

## 1. Why

Today the admin picks which orders go to the press, puts them in priority order by hand, and
sends the list to the print engineer on WhatsApp. The list is out of date the moment anything
moves, nobody can see progress, and there is no record of what was planned against what was
done.

The print schedule moves that list into the system: the admin builds and reorders it, the
engineer reads it live and works through it, and both see progress as it happens.

**It is a way to organise the work, nothing more.** It is not a new status road and not a
production-management system. Every order keeps walking the status machine it walks today; the
schedule only reads that machine.

## 2. Goals, non-goals, anti-goals

**Goals**

- One active schedule at a time, built from the «جاهزة للطباعة» list.
- Add, remove and reorder orders; the engineer sees changes without a refresh.
- Start a new schedule that carries the unfinished orders over, in one step.
- Closed schedules are kept, read-only, with their final figures frozen.
- Two progress figures, never merged: orders completed and bags printed.

**Non-goals**

- No new order status, and no status changed automatically by anything the schedule does.
- No fixed duration, no auto-close (not at 100%, not at end of day, not on date change, not
  when empty).
- No manual entry of partial quantities printed.
- No limit on how many orders may be «قيد الطباعة» at once.
- No enforced sequence: the order of the schedule is the admin's priority, not a rule that the
  engineer must finish #1 before starting #2.

**Anti-goals (would be a failure even if it works)**

- Any effect on stock, the ledger, deposits or settlements.
- A second card design for orders. The schedule reuses the existing order card.
- Historic figures of a closed schedule changing after it closed.
- An order lost because a close-and-carry-over failed halfway.
- The UI claiming success before the server has saved.

## 3. How it fits what exists

| Existing thing | What the schedule takes from it |
|---|---|
| `OrderStatus` state machine | The only source of an order's status. On the standard road «جاهزة» is reachable only from «قيد الطباعة», so «print completed» can be read from the status. |
| Status change screen + undo | How the engineer moves orders. Nothing new. Undoing «جاهزة» corrects the schedule's figures automatically, because they are computed live. |
| `OrderCard` (app) | The card inside the schedule. Already shows lines, quantities and design covers. |
| Order bundles (split orders) | Each part of a split order is already its own `Order` row, so each part is its own schedule entry. No special case. |
| Reverb + `dart_pusher_channels` | Live updates, the same way tickets refresh today (`routes/channels.php`, `Application/Realtime/Events`). |
| `PermissionName` + roles | Two new permissions, ticked on roles by the administrator like every other. |

**The home screen has no «التصميم والإنتاج» section today.** It has the quick actions and the
«حالات الطلبات» board. The entry goes in as its own small card (section 9.1).

## 4. Approaches considered

**A. A schedule table and an entries table (chosen).** `print_schedules` holds one row per
schedule, `print_schedule_entries` one row per order in it with its position and, once closed,
its frozen result. It gives history, carry-over and frozen figures directly, and touches no
order column.

**B. A priority column on `orders`.** Cheapest, but has no history, no schedule number, no
carry-over record and nowhere to freeze a closed schedule's results. It fails sections 6, 15
and 16 outright.

**C. Tables as in A, but every figure computed live, closed schedules included.** Less to
store, but a closed schedule's figures would change whenever a carried order later finished or
an order was edited. That breaks the rule that historic figures stay fixed.

**Live updates.** Broadcasting a «schedule changed» signal over the existing Reverb setup was
chosen over polling. The infrastructure is already there for tickets, and polling would either
lag or cost a request every few seconds per open screen.

## 5. Definitions

### 5.1 Eligible to be scheduled

An order may be **added** to the active schedule when, at the moment of the request:

- its status is «جاهزة للطباعة» or «قيد الطباعة»,
- it is not archived (soft-deleted),
- it is not already in the active schedule.

Being in a *closed* schedule does not matter: carried orders are, by definition, in one.

### 5.2 Print completed

An entry counts as **completed** when its order's status is «جاهزة» or anything after it on the
way out: «استلام مكتب», «جاري التوصيل», the three returns, «إعادة إرسال», «تم الاستلام», «تم
التسوية».

Not completed: «جاهزة للطباعة», «قيد الطباعة», «قيد التصميم» (sent back), «نواقص», «إلغاء تام»,
and an archived order. Moving to «قيد الطباعة» is never progress.

**Cancelled after printing still counts** (2026-12-23). «إلغاء تام» can follow «جاهزة», and the bags
were made. Such an order stays completed when it had reached «جاهزة» (`ready_at` is set, and undoing
«جاهزة» puts back its earlier value). An order cancelled before that is not completed.

This is computed live while the schedule is active, so an undo of «جاهزة» corrects the figures
on the next read with no extra code.

### 5.3 Bags and kilos

Only **printed lines** count (`OrderItem::isPrinted()`): the plain lines of a mixed order are
not printed and are excluded from both figures.

- **Bags** = the sum of the quantities to print on printed lines sold **by the piece**.
- **Kilos** = the same sum on printed lines sold **by the kilogram**. Shown separately, never
  added to bags (owner's decision, 2026-12-16).

"Quantity to print" is the line's quantity less any shortage that was not received: what
actually goes to the press. A partial-delivery leftover does **not** reduce it, because those
bags were printed. Which existing helper gives exactly that figure is the builder's to check
(`billableQuantity()` may subtract more than the shortage).

A line edited while the schedule is active (lines stay editable in «جاهزة للطباعة») changes the
figures on the next read.

### 5.4 The figures

| Figure | Formula |
|---|---|
| Total orders | Entries in the schedule |
| Completed orders | Entries whose order is completed (5.2) |
| Remaining orders | Total − completed |
| Orders progress | Completed ÷ total × 100, and **0%** when there are no entries |
| Total bags | Sum of bags (5.3) over all entries |
| Printed bags | Sum of bags over completed entries. The whole order counts once it is completed |
| Remaining bags | Total − printed |
| Bags progress | Printed ÷ total × 100, and **0%** when total is 0 |
| Kilos | Total kilos and printed kilos, as a text line with no bar |

Percentages carry one decimal (2026-12-23), and stop at 99.9 while anything is left. A whole one is
shown without the decimal: 28.6%, 67%.

The owner's worked example must hold as a test: 5 orders, 2,000 bags; 4 completed carrying 800
bags → orders 80%, bags 40%, 1 order and 1,200 bags remaining.

## 6. Data

### `print_schedules`

| Column | Notes |
|---|---|
| `id` | |
| `number` | Sequential schedule number shown to staff, assigned on create |
| `status` | `active` / `closed` |
| `opened_by`, `opened_at` | Who created it, when |
| `closed_by`, `closed_at` | Null while active |
| `version` | Integer, incremented by every write. Used to detect edits from another session (7.6) |
| Frozen totals | Total and completed orders, total and printed bags, total and printed kilos, carried-out count. Null while active, written once at close |

**At most one active row**, enforced by the database (a partial unique index on the active
status), not only by application code. Two admins pressing «إنشاء» at the same moment produce
one schedule and one clear refusal.

### `print_schedule_entries`

| Column | Notes |
|---|---|
| `id` | |
| `print_schedule_id`, `order_id` | Unique together: an order is in a given schedule once |
| `position` | 1-based, contiguous within the schedule |
| `carried_from_entry_id` | Set when the entry came over from the previous schedule |
| `added_by`, `added_at` | |
| Frozen result | Written at close: `status_at_close`, `completed_at_close` (bool), `bags_at_close`, `kilos_at_close`, `carried_over` (bool) |

Removing an order from the **active** schedule deletes its entry. That is what "the order
becomes unscheduled" means. Entries of closed schedules are never deleted or changed.

## 7. Behaviour

### 7.1 Create (no active schedule)

From «جاهزة للطباعة» in select mode the admin picks one or more orders and presses «إنشاء جدول
الطباعة». The server, in one transaction: checks there is no active schedule, checks each order
is eligible (5.1), creates the schedule with the next number, and adds the entries in the
order they were selected. The app opens the new schedule. No name, no end date, no form.

### 7.2 Add to the active schedule

From «جاهزة للطباعة» in select mode, or from «إضافة طلبات» inside the schedule. The latter opens
the eligible orders (both statuses, unscheduled only) in select mode. New entries go to the end.
Each order is checked for eligibility on the server at that moment. If any one fails, nothing is
added and the reply names which order and why.

### 7.3 New schedule and carry over

Offered in two places: in the select-mode bar when a schedule is active («إضافة إلى الجدول
الحالي» or «جدول جديد وترحيل المتبقي»), and from the schedule's ⋮ menu with no new orders.

One transaction, all or nothing:

1. Freeze every entry's result and the schedule's totals (7.5), and close it.
2. Create the new schedule with the next number and a new start time.
3. Carry over, in their existing order, every entry that is not completed **and** whose order
   is still «جاهزة للطباعة» or «قيد الطباعة» and not archived. «قيد الطباعة» is carried like
   anything else: it may only mean the screen was exposed, not that bags are being printed.
4. Append the newly selected orders after them, if any.

Entries not carried (sent back to design, in shortage, cancelled, archived) become unscheduled
and keep their status. The confirmation names each of them with its status. In the closed schedule they stay on record as not completed. Completed
entries are never carried. No status changes anywhere.

Finishing every order is not required first.

### 7.4 Manage mode

«إدارة الجدول» shows, on each incomplete entry, a drag handle and a remove action. It works on the
«جاري التنفيذ» tab only (9.2).

- **Reorder:** drag and drop among incomplete entries. Completed entries keep their positions and
  cannot be dragged. The app sends the full new sequence. The server refuses it if a completed
  entry moved, if an entry is missing or foreign, or if the version is stale. Status changes
  never reorder anything.
- **Remove:** any entry that is **not completed**, after a confirmation. This deliberately covers
  orders that went back to design, into shortage or were cancelled, so the admin can clear them
  (owner's requirement 13). The stricter "only «جاهزة للطباعة» or «قيد الطباعة»" wording in
  section 7 of the requirements would make those impossible to clear. The order keeps its status
  and can be added again. The positions after it close up.
- Completed entries cannot be removed. The server refuses.

### 7.5 Close

«إغلاق الجدول», in the ⋮ menu, admin only. Before confirming, the dialog says how many orders are
not completed and that they will become unscheduled. Closing is allowed with orders still
«قيد الطباعة».

On close: each entry's frozen result is written from the order **as it is at that moment**, the
schedule's frozen totals are written, and `closed_at` / `closed_by` are set. From then on the
closed schedule is read only from its frozen columns, never recomputed.

When every order is completed the schedule stays active and still accepts orders. Only a person
closes it.

### 7.6 Concurrency and failure

- Every write carries the schedule's `version`. A stale version is refused with an Arabic message.
  The app reloads the schedule and shows what changed.
- Eligibility, completion and "is the schedule still active" are checked on the server inside the
  write's transaction, with the schedule row locked, never trusted from the screen.
- The app shows success only after the server replies. A drag that fails to save snaps back.
- A closed schedule refuses every write.

### 7.7 Double counting

A carried order is frozen as **not completed** in the schedule it left, and counts as completed
only in the schedule where it finished. A report summing schedules from their frozen columns
therefore counts each order's production once.

## 8. Permissions

| Permission | Allows |
|---|---|
| `print_schedule.view` — جدول الطباعة — اطلاع | The home entry, the active schedule, its orders, order and figures |
| `print_schedule.manage` — جدول الطباعة — إدارة | Create, add, remove, reorder, new schedule and carry over, close, **and the past schedules** |

Manage includes view: every view check accepts either. Both are checked on the server for every
endpoint and on the broadcast channel, not only by hiding buttons.

**Neither grants anything over orders.** Changing a status still costs that status's own
permission. Money on the card follows whatever the orders list already shows the reader. Opening
an order's own screen still needs what it needs today.

## 9. Screens

### 9.1 Home entry

A compact card above «حالات الطلبات», shown only with view permission:

```
┌──────────────────────────────────────────┐
│ جدول الطباعة  #12            نشط  ›     │
│ الطلبات ▓▓▓▓▓▓▓▓░░ 80%   الأكياس ▓▓▓▓░░ 40% │
└──────────────────────────────────────────┘
```

With no active schedule it reads «لا يوجد جدول نشط». It opens the schedule screen.

### 9.2 The schedule screen

```
┌ جدول الطباعة #12 · بدأ ١٦/١٢ ٠٩:١٥ · نشط        ⋮ ┐
│ ┌──────────────────────────────────────────────┐ │
│ │ ٥ طلبات · ٢٬٠٠٠ كيس                         │ │
│ │ الطلبات  ▓▓▓▓▓▓▓▓░░ 80%  ٤ مكتملة · ١ متبقية │ │
│ │ الأكياس  ▓▓▓▓░░░░░░ 40%  ٨٠٠ مطبوع · ١٬٢٠٠ متبقٍ │ │
│ │ + ١٥ كغ (٥ كغ مطبوع)                        │ │
│ └──────────────────────────────────────────────┘ │
│ [ إضافة طلبات ]   [ إدارة الجدول ]                │
│                                                  │
│ #1  INV-1042 · C-118 · ٥٠٠ كيس · [قيد الطباعة] ▾ │
│ #2  INV-1050 · C-090 · ٣٠٠ كيس · [جاهزة]       ▾ │
│ …                                                │
└──────────────────────────────────────────────────┘
```

- **Header:** number, start date and time, active or closed.
- **One summary card** with the figures of 5.4. Not one card per figure.
- **Admin bar:** «إضافة طلبات» and «إدارة الجدول». «جدول جديد وترحيل المتبقي», «إغلاق الجدول» and
  «الجداول السابقة» go in the ⋮ menu. The engineer sees none of these.
- **Two tabs** (2026-12-23): «جاري التنفيذ» (first, open by default) and «تم التنفيذ», each with its
  count and its bags. An entry is in the second when it is completed (5.2). They are a way to show the
  entries, not a status. A closed schedule has the same two from its frozen results, and its first tab
  reads «غير منفذة».
- **Status colours of its own** (2026-12-23): one colour and one icon per status, inside this screen
  only. Every other screen keeps the shared chip.
- **Entries in schedule order**, never by date. Each is foldable:
  - **folded:** position, invoice number (order `code`), customer code, bags (and kilos if any),
    current status chip;
  - **unfolded:** the existing `OrderCard`, unchanged, with the position above it. Tapping the
    card opens the order screen, where status changes happen as today.
- Each entry shows the order's **real** status, whatever it is: «جاهزة للطباعة», «قيد
  الطباعة», «جاهزة», back in design, shortage, cancelled, or anything after delivery.
- Pull to refresh, plus live refresh (section 10).

### 9.3 Select mode on «جاهزة للطباعة»

For holders of manage permission, the list gets a «تحديد» action. In select mode:

- tapping a card toggles it, and already-scheduled orders cannot be selected;
- a bottom bar shows the count selected and their total bags (and kilos);
- with no active schedule the bar offers «إنشاء جدول الطباعة». With one it offers «إضافة إلى
  الجدول الحالي» and «جدول جديد وترحيل المتبقي»;
- a shortcut to open the active schedule is always on the list.

«إضافة طلبات» inside the schedule opens the same select mode over both eligible statuses.

### 9.4 Tag in the normal lists

Wherever the order card is drawn, an order in the **active** schedule carries a small chip, for
example «جدول ١٢ · #٢». The order resource exposes the schedule number and position, eager-loaded
so the list stays one query per relation.

### 9.5 Past schedules

Manage permission only. A list of closed schedules, newest first: number, start and end, total
orders and bags, final orders and bags percentages, how many were carried over. Opening one shows
its entries with their **frozen** status and result, read-only, with no admin bar.

## 10. Live updates

A private channel for the schedule, authorised by the view permission (either grant), in
`routes/channels.php`. A signal-only event (schedule id and a reason, like
`StaffInternalTicketsChanged`), and the app refetches.

It fires on:

- every schedule write (create, add, remove, reorder, carry over, close);
- an order in the active schedule changing status or being undone (`OrderStatusChanged`,
  `OrderStatusUndone`);
- an order in the active schedule having its lines edited or being archived or restored.

The app also refetches when the screen regains focus, so a missed signal costs at most one tap.

## 11. What the schedule must never touch

No write of the schedule may change an order's status, stock movements, ledger entries, deposits,
payments or settlements. A test performs every schedule action against an order with stock drawn
and a deposit recorded, then asserts that those tables are unchanged.

## 12. Validation the server must give (Arabic messages)

- A second active schedule. Refused, including at the same instant.
- An order already in the active schedule, or one not eligible (5.1). The reply names the order.
- Any write to a closed schedule.
- Removing or moving a completed entry.
- A stale `version`.
- A reorder whose sequence does not match the schedule's entries exactly.

## 13. Left to the builder

- Endpoint shapes and names, following the existing API conventions.
- The exact partial-index form for "one active schedule".
- Which quantity helper gives "quantity to print" (5.3), or a new one beside it.
- How the figures are queried without one query per entry.
- Whether schedule writes also go through the existing audit log (recommended).
- The drag-and-drop widget in Flutter.
- Splitting the work into server and app slices, each test-first.
