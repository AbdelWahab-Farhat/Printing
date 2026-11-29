# Customer Follow-up — Plan

**Project:** Daya — staff app
**Source:** «طلب تطوير: نظام متابعة العملاء» from Marketing & Sales, plus the owner's answers of
2026-11-28.
**Status:** decided, not built. Every number below is an admin setting, not a constant.

Worked examples use today = **Saturday 2026-11-28**, and two follow-up employees, **Huda** and
**Reem**.

---

## 1. What the request asks for

| # | Requirement |
|---|---|
| R1 | A «متابعة العملاء» section: each employee's daily task list, with the reason for every task |
| R2 | Automatic picking and sharing: 5 lapsed customers per employee per day (not-recently-followed first), recently delivered customers, and agreed callbacks that are due |
| R3 | No duplicate task for one customer and reason; no contact too soon after the last; never anyone who opted out |
| R4 | Record the outcome from the task or the customer page: لم يرد · مهتم · متابعة لاحقاً · تم إنشاء طلب · لديه شكوى · غير مهتم · لا يرغب بالتواصل — optional note, new callback date when needed |
| R5 | Editable suggested messages per reason, copied into WhatsApp/Messenger. Opening the app is **not** proof of contact |
| R6 | A follow-up log on each customer (employee, date, reason, outcome, note, next date); existing notes stay |
| R7 | A management board by period and employee: due / done / overdue tasks, customers contacted, outcomes, confirmed orders — **direct** vs **after contact**, each order counted once |
| R8 | Reuse what exists; no overlap between the employees (the request says two; the plan works for any number — whoever holds `customer_followups.work`); daily quota editable by admin; few taps; no automatic messages |

## 2. What already exists, and what is missing

| Need | Exists today | Missing |
|---|---|---|
| Lapsed customers | Customer list: «لديهم طلبات» filter + «الأقدم طلباً» sort, «منذ شهرين» on the card (`CUSTOMERS-ACTIVITY-FILTER.md`, `CustomerOrderActivity` port) | A threshold; it counts **cancelled** orders as activity; it is a list, not tasks |
| Recently delivered | Orders list filtered by «تم الاستلام», sorted by date; `orders.delivered_at` (cleared by `UndoOrderDelivery`) | Turning a delivery into a task |
| Notes | Generic `comments` (signed, moderated) on the customer | **Kept untouched.** The follow-up log is a separate record |
| Message texts | `CustomerMessage` enum + overrides in `company_settings` + «نصوص الرسائل» screen | Three follow-up texts and a `{اسم_العميل}` placeholder |
| Open a chat | Customer phone, social links with the platform detected, `launchUrl` on the customer page | A WhatsApp / Messenger / call button on the task |
| Daily automation | Scheduler in `bootstrap/app.php` (salaries, internal-ticket reminders) | `followups:generate` |
| Permissions | `PermissionName`, roles editable by admin | Three follow-up permissions |
| Order ↔ follow-up | `orders.customer_id`, `created_by`, `placed_at` | `orders.followup_id` |
| Reports | `Reporting` domain (sales board) | The follow-up board |
| Opt-out | Only `is_active` (account off) | `customers.marketing_opt_out` |

Nothing existing duplicates this feature.

## 3. Decisions, each with a worked example

### D1 — Who is «lapsed»

A customer whose last **non-cancelled, non-rejected** order was placed more than **60 days** ago.
Customers who never ordered are out of scope (they have their own filter). Among candidates, the
one **contacted longest ago (or never)** comes first; ties go to the longest silence.

| Customer | Orders | Lapsed? |
|---|---|---|
| Ahmed | last order 2026-09-10 (79 days) | **Yes** |
| Sara | last order 2026-10-20 (39 days) | No |
| Ali | cancelled order 2026-11-15; before it, a real order 2026-08-01 (119 days) | **Yes** — the customer list today says «منذ أسبوعين», wrong for this purpose |
| Mona | never ordered | No |

Priority: Ahmed (79 days, never contacted) comes **before** Khaled (200 days, contacted 40 days ago).

### D2 — «Recently delivered»

A task due **2 days** after `delivered_at`. One open post-delivery task per customer however many
orders were delivered. Compensation orders make none. Instant (counter) orders count like any
delivery — their customer always has a phone, because the order is opened by phone number.

- Order delivered Thu 11-26 → task due **Sat 11-28**.
- Two orders delivered 11-25 and 11-26 → **one** task, due 11-27.
- Compensation order delivered 11-26 → no task.
- Delivery undone on 11-27 (`delivered_at` cleared) while the task is still open → the task closes
  by itself as «أُلغيت — تراجع عن التسليم».

### D3 — «Not too soon» (cool-down)

| Reason | Not created if… |
|---|---|
| Lapsed | any attempt in the last **30 days**; **90 days** if the last outcome was «غير مهتم» |
| Post-delivery | an attempt in the last **3 days** |
| Callback | never blocked — the customer chose the date |

- Huda rang Ahmed on 11-10 («مهتم») → Ahmed is not a lapsed candidate again before **12-10**.
- Reem rang Khaled on 11-01 («غير مهتم») → not again before **2027-01-30**.
- Sara was called on 11-27 about something else; her order is delivered 11-26 → the post-delivery
  task due 11-28 is **skipped** (called yesterday). Had the call been on 11-20, it is created.

### D4 — Skip rules

No task at all for a customer who is deactivated (`is_active = false`) or opted out (D5).
No **lapsed** task for a customer with an open order or a «Requested» order from the customer app.
An open lapsed task closes by itself (as «طلب من نفسه») when the customer places a confirmed order.

- Ali (119 days) ordered from the customer app this morning, still «Requested» → not picked today.
- Ahmed is on Huda's list today; at 11:00 he orders through the office → his task closes; the order
  counts as **after contact** only if Huda had recorded a real contact (D12), otherwise as nothing.

### D5 — Opt-out

The outcome «لا يرغب بالتواصل» sets `customers.marketing_opt_out`, stamped with who and when, and
closes every open task of that customer, callbacks included. Admin can switch it off from the
customer page. Orders, ready messages and return messages are unaffected — those are service, not
marketing.

- 11-28 Reem records «لا يرغب بالتواصل» for Khaled → his 12-05 callback disappears; no task ever.
- 12-10 admin switches it off → Khaled is back in the pool the next morning (D3 still applies:
  last attempt 11-28 → lapsed not before 12-28).

### D6 — Sharing between the employees

Tasks go to active holders of `customer_followups.work`. **Only one open task per customer**,
enforced by a unique index, so the two can never hold the same customer.

1. A callback goes to whoever set it (to the other if she is deactivated).
2. A customer someone followed in the last 90 days goes back to her.
3. Everyone else goes to whoever has fewer tasks today.

When two reasons fall due for one customer on the same day, one task is made, with the strongest
reason: **callback > post-delivery > lapsed**.

Today's pool: 3 callbacks (2 set by Huda, 1 by Reem), 4 deliveries (1 customer last followed by
Reem, 3 new), 10 lapsed:

| | Callbacks | Post-delivery | Lapsed | Total |
|---|---|---|---|---|
| Huda | 2 | 2 (by balance) | 5 | 9 |
| Reem | 1 | 2 (1 hers + 1 by balance) | 5 | 8 |

(Before the 3 new deliveries each has 2 tasks, so they alternate: Huda, Reem, Huda. Lapsed is
always the quota, 5 each, whatever the balance.)

- Sara has a callback with Reem and a delivery on the same date → **one** task, reason callback.

### D7 — Daily quota

`followup_daily_quota = 5` lapsed tasks per employee. Callbacks and post-delivery tasks are **on
top** and never capped (they are owed). Lapsed tasks left from earlier days count towards the 5,
so a list cannot snowball.

- Monday Huda finishes 3 of her 5 lapsed → Tuesday she gets **2 carried + 3 new = 5** lapsed, plus
  that day's callbacks and deliveries.
- Admin raises the quota to 8 on Tuesday afternoon → Wednesday morning each gets up to 8.

### D8 — «لم يرد»

The attempt is saved, the task stays open and moves to **tomorrow**. After **3** «لم يرد» attempts
the task closes as «لم يرد».

- Mon «لم يرد» → back Tue → «لم يرد» → back Wed → «لم يرد» → **closed**. Cool-down (D3) counts from
  Wednesday.
- Mon «لم يرد», Tue «مهتم» → closed as «مهتم»; Huda's board shows 2 attempts, 1 contact.

### D9 — Overdue

A task whose due date has passed with no closing outcome. It stays at the top of the list, marked
late. A «لم يرد» moves the due date, so it is not overdue. Admin can reassign.

- Task due 11-28, nothing recorded → on 11-29 it shows «متأخرة يوم».
- Huda is on leave for a week → admin moves her 7 open tasks to Reem in one action; the board keeps
  them as Huda's overdue for the days they sat with her.

### D10 — «Confirmed order»

An order that reached **«تم دفع العربون» / «بدون عربون»** or any later status, and is not cancelled.
A cancelled order drops out of the board totals.

- Order opened 11-20 in «جديدة», moved to «بدون عربون» 11-21 → confirmed on **11-21**.
- Customer-app order rejected → never confirmed.
- Confirmed 11-21, cancelled 11-25 → removed from the board.
- Instant orders are confirmed on creation.

### D11 — «Directly linked» order

Two ways in:

1. **«طلبية جديدة» on the task** → the order form opens on that customer; the order carries
   `followup_id`, and the outcome «تم إنشاء طلب» is recorded by itself.
2. **The outcome «تم إنشاء طلب»** → the employee picks the order from that customer's orders
   placed from the contact day up to 14 days later, not linked to any other follow-up.

- 11-28 Reem calls Ahmed; he wants 1,000 bags → «طلبية جديدة» from the task → direct, Reem.
- 11-28 Huda calls Sara; Sara orders herself in the customer app on 11-29 → Huda opens the task
  log, «تم إنشاء طلب», picks that order → direct, Huda.

### D12 — «Order after contact»

The customer's first confirmed order within **14 days** after a **real contact** (any outcome
except «لم يرد»), when that order is not directly linked.

- Huda reaches Sara 11-10 («مهتم»); Sara orders 11-18 (8 days) → **after contact**, Huda.
- Same, but Sara orders 11-30 (20 days) → not counted.
- Huda's only attempt was «لم يرد» on 11-10; Sara orders 11-12 → not counted (nobody spoke to her).

### D13 — Each order counted once

An order belongs to at most one follow-up. **Direct beats after-contact**; between two contacts, the
**latest** before the order wins.

- Huda reached Sara 11-05 and 11-12; Sara orders 11-15 → counted once, for the 11-12 contact.
- Huda reached Ahmed 11-20 («مهتم»); Reem links his 11-25 order directly to her callback → Reem
  direct **1**, Huda after-contact **0**. Board total: **1** order.

### D14 — When tasks are made

`followups:generate` runs daily at **07:00** and is idempotent. If the server missed it, the first
employee who opens the screen triggers the same run.

- Run at 07:00 and again at 07:05 → still 8 tasks for Huda, not 16.
- Cron down; Huda opens the screen at 09:10 → today's tasks are made then.

### D15 — Days off

No tasks are made on **Friday** (a setting: list of off days). A callback or post-delivery task
that falls due on Friday shows on **Saturday**. The lapsed quota is not doubled on Saturday.

- Delivered Wed 11-25 → due Fri 11-27 → shows Sat 11-28.
- Customer asks for a call «on Friday 12-04» → shows Sat 12-05, marked as agreed for 12-04.

## 4. Build

Phase 1 and the messages ship together — the messages are small.

### Part A — Tasks, outcomes, log and messages (R1–R6, R8)

**Backend**

- `customer_followups` — the task: customer, reason, assignee, due date, status, attempts count,
  source task (for callbacks), closed outcome.
- `customer_followup_attempts` — each attempt: employee, time, outcome, note, callback date.
- `customers.marketing_opt_out` + who / when.
- `company_settings`: quota, lapsed days, post-delivery days, cool-downs, no-answer tries, off days.
- `followups:generate` with D1–D9, D14, D15.
- APIs: my tasks today, record an attempt, a customer's log, opt-out on/off, admin reassign.
- Permissions: `customer_followups.work`, `customer_followups.manage`, `customer_followups.view_all`.
- `CustomerMessage`: `FollowupLapsed`, `FollowupDelivered`, `FollowupCallback`, with
  `{اسم_العميل}`; edited on «نصوص الرسائل».
- Feature tests for every decision above, using these examples.

**Staff app**

- «متابعة العملاء»: today's list — reason chip, last order, last contact, late mark.
- On a task: call · WhatsApp · Messenger · copy message → outcome sheet (7 chips, note, date
  picker on «متابعة لاحقاً»). Copying or opening a chat records nothing.
- Customer page: «سجل المتابعة» next to the notes, «تسجيل تواصل», and the opt-out switch.
- «إعدادات المتابعة» (holders of `customer_followups.manage`): every number in §3. A change takes
  effect from the next 07:00 run; tasks already made are not recalculated.

### Part B — Order link and management board (R7)

- `orders.followup_id`, «طلبية جديدة» on the task, order picker on «تم إنشاء طلب» (D11).
- Attribution query (D10, D12, D13).
- Board, by period and employee: due / done / overdue, customers contacted, outcomes, confirmed
  orders **direct** vs **after contact**, with count and value.
- Admin: reassign tasks.

**Out of scope:** automatic messages, WhatsApp API.

## 5. Where the work stands

- 2026-11-28 — plan written; decisions D1–D15 proposed with examples, waiting for the owner.
- 2026-11-28 — owner accepted D1–D15 as written; any number of workers, not two. **Part A built,
  uncommitted, on `main`.**

### Part A — what exists

**Backend** (`app/Domain/Followup`)

- Tables: `customer_followups` (partial unique index `customer_followups_one_open_per_customer`),
  `customer_followup_attempts`; `customers.marketing_opt_out_at/_by`; nine `followup_*` numbers
  and three `followup_*_message` texts on `company_settings`.
- `followups:generate` at 07:00 Tripoli (`bootstrap/app.php`). Idempotent under an advisory
  lock; the first `GET followups/today` of a day runs it if the scheduler missed it, and every
  read sweeps the reader's stale tasks.
- Permissions: `customer_followups.work` (gets a list), `.view_all`, `.manage`. Nobody holds them
  yet — give `work` to the employees who call.
- Routes:

  | Method | Path | Grant |
  |---|---|---|
  | GET | `followups/today` | work (own) · view_all/manage (`assignee_id`) |
  | POST | `followups/{id}/attempts` | work |
  | POST | `customers/{id}/followup-attempts` | work |
  | GET | `customers/{id}/followups` | any of the three |
  | PATCH | `customers/{id}/marketing-opt-out` | manage |
  | PATCH | `followups/{id}/assignee` | manage |
  | POST | `followups/reassign` | manage |
  | GET | `followups/workers` | manage |
  | GET/PUT | `settings/followups` | manage |

- The three message texts sit on «نصوص الرسائل» with `{اسم_العميل}`.
- Tests: `tests/Feature/Followups` — 35 tests, one per decision, on the examples above.

**Staff app** (`lib/features/followups`)

- Drawer heading «متابعة العملاء»: «مهام اليوم» (work) and «إعدادات المتابعة» (manage, includes
  «نقل المهام»).
- Task card: reason, lateness, last order, last contact, call · WhatsApp · Facebook · copy
  message, «تسجيل النتيجة» sheet.
- Customer page speed dial: «سجل المتابعة» — log, open task, «تسجيل تواصل», opt-out switch for
  manage.
- Tests: `test/features/followups`.

**Not done in Part A:** Part B (order link, board). No home-screen card. Not tried on a phone.
`Docs/openapi.json` not regenerated.

- 2026-11-28 — **Part B built, uncommitted, on `main`.**

### Part B — what exists

**One change from §4:** the direct link sits on the attempt (`customer_followup_attempts.order_id`,
one link per order by a partial unique index), not on `orders.followup_id`. Order creation is
untouched; «طلبية جديدة» on a task opens the normal order form, and when it hands the new order
back the app records «تم إنشاء طلب» on the task with that order.

- `followup_order_window_days` (14) on the settings screen — the D12 window and how far back the
  order picker looks.
- `GET customers/{id}/followup-orders` (work) — the picker: this customer's orders from the window,
  not cancelled or refused, not linked yet.
- `GET followups/board?from&to[&user_id]` (view_all / manage, a year at most) —
  `FollowupAttribution` and `FollowupBoardQuery`:
  - **confirmed** (D10) = past «جديدة» and the deposit question, not cancelled; an instant order
    from «جديدة». Read at query time, so a later cancel drops out by itself.
  - an order counts in the period it was **placed** in;
  - every contact is spent by the first order after it, whoever gets the credit (D12, D13);
  - due = done in the period + open now (due by the end of the period); late = open and before
    today.
- App: «لوحة المتابعة» in the drawer (view_all / manage); an employee row opens her list, where a
  manager can «نقل» one task. The outcome sheet lists the recent orders under «تم إنشاء طلب».
- Tests: `tests/Feature/Followups/FollowupOrdersTest.php` (D10–D13, board, permissions);
  `test/features/followups` (picking an order).

- 2026-11-28 — **fix: a worker added after the day's run got nothing until tomorrow.** The owner
  opened the list first (admins get no tasks), the run found no workers and marked the day done.
  The day's mark now remembers which workers it covered; a worker not among them gets a run on
  first opening her list. Safe to repeat — the quota counts what was handed out today.
- 2026-11-28 — **«مهام اليوم» has two tabs**: «المتبقية» and «المنجزة اليوم» — tasks the employee
  closed today with their answer, time, note, next date and linked order; tapping one opens the
  customer's log. Same on a colleague's list opened by a manager. `GET followups/today` now sends
  `done`, and every task carries `outcome` and `closed_at`.
- 2026-11-28 — **admins no longer see «مهام اليوم» or the home box**: they pass every check but the
  morning run never gives them tasks. The board, the employees screen, settings and the customer
  log stay theirs.
- 2026-11-28 — **fix (D7): «لم يرد» retries now count towards the next day's 5.** The quota
  counted leftovers by due day, and a «لم يرد» moves the due day to today — so two of them made a
  list of seven. Leftovers are now every open lapsed task from an earlier day. A list never
  worked gets nothing new; the same tasks stay, late, until somebody records an outcome or a
  manager moves them.
- 2026-11-28 — **«نقل المهام» moves only the ticked tasks.** Choosing «من» lists every open task
  of that employee (late, today's, callbacks ahead — `GET followups/open/{user}`, manage); nothing
  is ticked to start, «تحديد الكل» ticks all. `POST followups/reassign` takes `followup_ids`; ids
  not hers or no longer open stay where they are. «إلى» never offers the «من» employee, and a
  shortcut on the settings screen opens «نصوص الرسائل» for the follow-up texts.
- 2026-11-28 — **«موظفو المتابعة»** in the drawer (view_all / manage): every holder of
  `customer_followups.work` with today's open, late and done; a row opens her list. Not edited
  here — «إضافة موظف» explains the role and opens «الأدوار» or «الموظفون».
  `GET followups/workers` now also sends `late_followups` and `done_today`, and is open to
  view_all as well as manage.
- 2026-11-28 — **home box and API docs.**
  - «متابعة العملاء اليوم» on the home screen for holders of `customer_followups.work`: tasks
    left, late, done today, the next three customers; tap opens «مهام اليوم». It reads
    `followups/today`, so opening the app also runs a missed morning generation.
  - `Docs/openapi.json` regenerated with `scramble:export`. It had not been exported for a while:
    254 → 355 paths, the follow-up routes and about ninety from earlier features;
    `orders/{order}/payments/keep-excess` is gone because the route is.
 - 2026-11-29 — **fix (D11): «طلبية جديدة» on a task now records «تم إنشاء طلب».** The order form
   left by `pushReplacement` to the new order, and go_router never completes a replaced route, so
   the task list never got the order back and recorded nothing; the next read of the list then
   closed the lapsed task as «طلب من نفسه». The form now pops when its opener is waiting
   (`handBack` says so), the list records the outcome with the order, then opens the order. Any
   other opener still lands on the order as before. Widget tests drive both sides through a real
   router. Found on the phone: task 21 / order 1337, repaired by hand in the dev DB.
 - 2026-11-29 — **the linked order opens from «سجل المتابعة» and «المنجزة اليوم».** «الطلبية …»
   is a link for holders of `orders.view` and plain text for anybody else; on the done card it
   takes the tap, the rest of the card still opens the customer's log. App only — the attempt
   payload already carried `order.id`.
 - 2026-11-29 — **the board's numbers open the attempts behind them**, so a manager can review
   past work, not only today's. Asked for after «لديه شكوى: 4» on the board could not say which
   four customers.
   - `GET followups/board/attempts?from&to[&user_id][&scope][&outcome][&page]` (view_all /
     manage, same period checks as the board, paginated, newest first) —
     `FollowupAttemptsQuery`. `scope`: `attempts` (every attempt in the period), `contacts`
     (everything but «لم يرد»), `done` (the last attempt of every task closed in the period, read
     off the task's `closed_at`, so it matches the board's «منجزة»). `outcome` narrows any scope.
     Each line now carries `customer` (id, code, name).
   - App: on every card «منجزة», «محاولات» and «تواصل فعلي» are links; on «الكل» each outcome
     row with a count is one. They open «/followup-board/attempts» for the period and card's
     employee: customer, answer, employee, time, reason, next date, linked order, note. A line
     opens the customer's «سجل المتابعة». «مستحقة» / «متأخرة» stay plain — open tasks are on
     the employee's own list.
   - Tests: `FollowupOrdersTest` (each list's total equals the board number; «done» lists only
     the closing attempt; grants and bad filters); `test/features/followups/followup_attempts_page_test.dart`.
   - Not done: `Docs/openapi.json` not regenerated. Uncommitted.
