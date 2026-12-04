# Customer Follow-up — API for the app

**For:** whoever builds or redesigns the «متابعة العملاء» screens.
**Backend:** `backend/app/Domain/Followup`, controller `FollowupController`.
**Business rules and why:** `CUSTOMER-FOLLOWUP-PLAN.md` (decisions D1–D15). This file is only
what the screens can call and what comes back.

Everything here is already built and tested. A redesign changes screens, not the API — if a
screen needs something the API does not give, ask for it rather than working around it.

---

## 1. Conventions

- Base path: `/api/v1`. Auth: `Authorization: Bearer <token>`.
- Every response is an envelope:

  ```json
  { "status": true, "message": "…", "data": … }
  ```

  Paginated lists add `meta`: `{ "current_page", "per_page", "last_page", "total" }`.
- Errors:
  - **422** with `message` in Arabic — show it as is. Validation errors also carry
    `errors: { field: ["…"] }`. Rule refusals (closed task, bad callback date …) carry only
    `message`.
  - **403** — the user lacks the permission. Hide the button instead of letting it 403.
- Dates: a **day** is `YYYY-MM-DD` (Tripoli calendar day, no time). A **moment** is ISO 8601
  with offset — convert to local before showing.
- Every enum arrives as `{ "key": "…", "label": "…" }`. Branch on `key`, show `label`.
- Money is a string with two decimals (`"1250.00"`).

## 2. Permissions

| Permission | Who | Opens |
|---|---|---|
| `customer_followups.work` | The employees who call | «مهام اليوم», the home box, recording outcomes, the customer's log |
| `customer_followups.view_all` | Supervisors | The board, the employees screen, any employee's list, the customer's log |
| `customer_followups.manage` | Managers | Everything in view_all + settings, moving tasks, opt-out switch |

**Admins** pass every permission check but **never get tasks** (the morning run only gives
tasks to real holders of `work`). The current app hides «مهام اليوم» and the home box from
admins; keep that.

## 3. Enums

**Reason** (why the customer is on the list) — also the list's priority, highest first:

| key | label |
|---|---|
| `callback` | موعد متفق عليه |
| `delivered` | بعد الاستلام |
| `lapsed` | عميل منقطع |

**Outcome** (what the employee records) — show in this order:

| key | label | Closes the task? | Next date (`callback_on`) |
|---|---|---|---|
| `no_answer` | لم يرد | No — moves to the next working day; closes after N tries (setting) | Not allowed |
| `interested` | مهتم | Yes | Optional |
| `follow_up_later` | متابعة لاحقاً | Yes | **Required** |
| `order_created` | تم إنشاء طلب | Yes | Optional; can carry `order_id` |
| `complaint` | لديه شكوى | Yes | Optional |
| `not_interested` | غير مهتم | Yes | Not allowed |
| `do_not_contact` | لا يرغب بالتواصل | Yes, and opts the customer out | Not allowed |

`no_answer` is an **attempt**, not a **contact**. Every other outcome counts as a real contact.

**Task status:** `open` (مفتوحة) · `done` (منجزة) · `cancelled` (ملغاة — closed by the system:
the customer ordered by themselves, the delivery was undone, opted out, or deactivated).

## 4. Screens and the calls behind them

| Screen | Permission | Calls |
|---|---|---|
| «مهام اليوم» (two tabs: «المتبقية», «المنجزة اليوم») | work | `GET followups/today` |
| Home box «متابعة العملاء اليوم» | work | `GET followups/today` (same call) |
| Outcome sheet on a task | work | `POST followups/{id}/attempts`; for «تم إنشاء طلب»: `GET customers/{id}/followup-orders` |
| Customer page → «سجل المتابعة» | any of the three | `GET customers/{id}/followups`; work: `POST customers/{id}/followup-attempts`; manage: `PATCH customers/{id}/marketing-opt-out` |
| «لوحة المتابعة» | view_all / manage | `GET followups/board` |
| Board → the attempts behind a number | view_all / manage | `GET followups/board/attempts` |
| «موظفو المتابعة» | view_all / manage | `GET followups/workers`; a row opens `GET followups/today?assignee_id=` |
| «إعدادات المتابعة» | manage | `GET/PUT settings/followups` |
| «نقل المهام» | manage | `GET followups/workers`, `GET followups/open/{user}`, `POST followups/reassign`; one task: `PATCH followups/{id}/assignee` |
| Message texts | settings.view / settings.manage | `GET/PUT settings/customer-messages` (keys `followup_lapsed`, `followup_delivered`, `followup_callback`) |

## 5. Shared shapes

### Task

```json
{
  "id": 21,
  "reason": { "key": "lapsed", "label": "عميل منقطع" },
  "status": { "key": "open", "label": "مفتوحة" },
  "outcome": null,
  "closed_at": null,
  "due_on": "2026-11-28",
  "agreed_on": null,
  "days_late": 0,
  "no_answer_count": 0,
  "customer": {
    "id": 712, "code": "C-712", "name": "أحمد", "phone": "0911234567",
    "marketing_opt_out": false,
    "social_links": [{ "id": 3, "url": "https://facebook.com/…" }]
  },
  "order": null,
  "assignee": { "id": 5, "name": "ريم" },
  "last_order_at": "2026-08-01T08:00:00+00:00",
  "last_attempt": null,
  "message": "مرحباً أحمد، …"
}
```

- `days_late` > 0 → show it as late («متأخرة يوم» …).
- `agreed_on` is set when an off day moved a callback: the customer agreed Friday, it shows
  Saturday. Show «الموعد المتفق: …».
- `message` is the suggested text with the customer's name already in. **Copying it or
  opening WhatsApp records nothing** — only the outcome sheet does.
- `social_links` — the app detects the platform from the URL (WhatsApp / Facebook / …).
- `order` — the order a post-delivery task is about (`{ id, code }`); null on the other reasons.
- `last_order_at` and `last_attempt` are present on «مهام اليوم», «المنجزة اليوم» and the log's
  open task; not on `followups/open/{user}`.
- On a **closed** task (`done` tab) `outcome`, `closed_at` and `last_attempt` (the closing
  attempt, with note and order) are filled.

### Attempt

```json
{
  "id": 31,
  "followup_id": 21,
  "reason": { "key": "lapsed", "label": "عميل منقطع" },
  "outcome": { "key": "complaint", "label": "لديه شكوى" },
  "note": "الطباعة باهتة",
  "callback_on": null,
  "order": { "id": 1338, "code": "1338" },
  "customer": { "id": 712, "code": "C-712", "name": "أحمد" },
  "contacted_at": "2026-11-27T09:00:00+00:00",
  "user": { "id": 5, "name": "ريم" }
}
```

- `reason` and `followup_id` are null when it was recorded from the customer page with no task
  open — show «من ملف العميل».
- `order` is the order linked by «تم إنشاء طلب». Make it a link only for holders of
  `orders.view`.
- `customer` is sent only by `followups/board/attempts` (the one list that spans customers).

## 6. Endpoints

### `GET followups/today`

The employee's list. **Also runs the day's task generation if it has not run yet** — so the
home box and «مهام اليوم» must call this, not a cached copy, on first open of the day.

| Query | |
|---|---|
| `assignee_id` | optional — a colleague's list (view_all / manage only) |

```json
{
  "date": "2026-11-28",
  "tasks": [Task, …],
  "open_count": 7,
  "late_count": 2,
  "done_today": 3,
  "done": [Task, …]
}
```

`tasks` = «المتبقية», already sorted: oldest due first, then callback → delivered → lapsed.
`done` = «المنجزة اليوم», latest first. Do not re-sort.

### `POST followups/{id}/attempts` — record on a task
### `POST customers/{id}/followup-attempts` — record from the customer page

Same body. From the customer page it lands on the customer's open task if there is one.

```json
{ "outcome": "follow_up_later", "note": "…", "callback_on": "2026-12-05", "order_id": 1338 }
```

| Field | Rule |
|---|---|
| `outcome` | required, a key from §3 |
| `note` | optional, ≤ 2000 chars |
| `callback_on` | required with `follow_up_later`; refused with `no_answer`, `not_interested`, `do_not_contact`; from tomorrow up to a year |
| `order_id` | only with `order_created`; must come from `followup-orders` |

Response 201:

```json
{ "attempt": Attempt, "open_task": Task | null, "marketing_opt_out": false }
```

`open_task` is what the customer has open **now** (e.g. the new callback, or the same task
moved to tomorrow after «لم يرد»). Redraw from it; do not guess.

Refusals (422, Arabic `message`): task already closed; callback missing / not allowed / not
ahead; a callback for a customer who opted out (a contact without a date is still logged — the
customer may be the one who called); order not linkable.

**«طلبية جديدة» on a task:** open the normal order form for that customer; when it returns the
new order, post `order_created` with that `order_id` on the task, then open the order.

### `GET customers/{id}/followup-orders` (work)

Orders «تم إنشاء طلب» may link: this customer's, placed within the window setting, not
cancelled or refused, not linked yet. Newest first.

```json
[{ "id": 1338, "code": "1338", "status": { "key": "new", "label": "جديدة" }, "placed_at": "…", "grand_total": "1250.00" }]
```

### `GET customers/{id}/followups` — «سجل المتابعة»

```json
{
  "marketing_opt_out": false,
  "marketing_opt_out_at": null,
  "open_task": Task | null,
  "attempts": [Attempt, …]
}
```

Newest first, last 100.

### `PATCH customers/{id}/marketing-opt-out` (manage)

```json
{ "opt_out": false }
```

Returns `{ "marketing_opt_out", "marketing_opt_out_at" }`. Turning it on closes every open task
of the customer.

### `GET followups/board` (view_all / manage)

| Query | |
|---|---|
| `from`, `to` | required days; at most a year apart (366 days) |
| `user_id` | optional — one employee |

```json
{
  "from": "2026-11-01",
  "to": "2026-11-28",
  "order_window_days": 14,
  "totals": Figures,
  "employees": [Figures, …],
  "orders": [
    { "id": 1338, "code": "1338", "customer_name": "أحمد", "placed_at": "…",
      "grand_total": "1250.00", "kind": "direct", "user": { "id": 5, "name": "ريم" } }
  ]
}
```

`Figures`:

```json
{
  "user": { "id": 5, "name": "ريم" },
  "due": 10, "done": 7, "open": 3, "late": 1,
  "attempts": 12, "contacts": 8, "customers_contacted": 7,
  "outcomes": [{ "key": "no_answer", "label": "لم يرد", "count": 4 }, …],
  "orders": {
    "direct": { "count": 2, "value": "2500.00" },
    "after_contact": { "count": 1, "value": "900.00" }
  }
}
```

- `totals` has no `user`.
- `done` — tasks she closed with an outcome inside the period.
- `open` — tasks on her list now, due by `to`.
- `late` — her open ones due before today, **and** tasks that left her already late: moved
  (by a manager, or by the run when she lost `work`) on or after `from`, past their due day,
  due by `to` (D9). Huda on leave, her late tasks go to Reem: they stay Huda's late, and are
  Reem's too while she holds them late.
- `due` — done, open and those moved-away late tasks, each task once. It can be more than
  `done + open`.
- `outcomes` always lists all seven, zeros included.
- `kind`: `direct` = linked by «تم إنشاء طلب»; `after_contact` = first confirmed order within
  `order_window_days` after a real contact. Each order counted once.
- Totals count each task, customer and order once, so they are not always the sum of the rows
  (a moved late task is in two rows, once in the totals).

### `GET followups/board/attempts` (view_all / manage) — the list behind a number

Same `from`, `to`, `user_id` as the board, plus:

| Query | |
|---|---|
| `scope` | `attempts` (default) · `contacts` · `done` |
| `outcome` | optional, a key from §3 |
| `page`, `per_page` | paging, `per_page` ≤ 100, default 20 |

Paginated list of **Attempt** (with `customer`), newest first.

Which board number opens which call — the list's `meta.total` equals the number:

| Board number | Query |
|---|---|
| «منجزة» | `scope=done` |
| «محاولات» | `scope=attempts` |
| «تواصل فعلي» | `scope=contacts` |
| An outcome row, e.g. «لديه شكوى» | `outcome=complaint` |
| On an employee's card | the same, plus `user_id` |

«مستحقة» and «متأخرة» are open tasks — they are on the employee's own list
(`followups/today?assignee_id=`), not here.

### `GET followups/workers` (view_all / manage)

```json
[{ "id": 5, "name": "ريم", "employee_code": "E-05", "open_followups": 6, "late_followups": 2, "done_today": 3 }]
```

Adding an employee = giving them `customer_followups.work` through «الأدوار» or «الموظفون».
There is no endpoint that adds one here.

### Moving tasks (manage)

- `GET followups/open/{user}` — every open task of that employee (late, today's, callbacks
  ahead), oldest due first. `[Task, …]`.
- `POST followups/reassign`

  ```json
  { "from_user_id": 5, "to_user_id": 4, "followup_ids": [21, 22] }
  ```

  Without `followup_ids`, every open task moves. Returns `{ "moved": 2 }`. Ids that are not
  hers or no longer open are skipped, so `moved` can be smaller than what was sent.
- `PATCH followups/{id}/assignee` — `{ "assignee_id": 4 }` — one task. Returns the Task.
  Refused if the target does not hold `work`.
- Every move is logged (`customer_followup_moves`). The due day does not change, so a late task
  is late with its new holder too; the board keeps it as late work of the one it left (D9).

### `GET / PUT settings/followups` (manage)

```json
{
  "daily_quota": 5,
  "lapsed_days": 60,
  "delivered_after_days": 2,
  "lapsed_cooldown_days": 30,
  "not_interested_cooldown_days": 90,
  "delivered_cooldown_days": 3,
  "no_answer_tries": 3,
  "owner_days": 90,
  "off_days": [5],
  "order_window_days": 14
}
```

PUT sends only what changed; returns the full set.

| Key | Meaning | Range |
|---|---|---|
| `daily_quota` | New lapsed customers per employee per day (callbacks and post-delivery are on top) | 0–50 |
| `lapsed_days` | No real order for this long = lapsed | 7–730 |
| `delivered_after_days` | Call this many days after delivery | 0–30 |
| `lapsed_cooldown_days` | No lapsed task this long after any attempt | 0–365 |
| `not_interested_cooldown_days` | … after «غير مهتم» | 0–730 |
| `delivered_cooldown_days` | No post-delivery call if contacted this recently | 0–60 |
| `no_answer_tries` | «لم يرد» tries before the task closes | 1–10 |
| `owner_days` | A customer followed by someone this recently goes back to them | 0–365 |
| `off_days` | ISO weekdays with no tasks: 1 = Monday … 5 = Friday … 7 = Sunday; at least one working day | max 6 |
| `order_window_days` | Days after a contact an order counts for the employee; also the order picker's window | 1–60 |

Changes apply from the next morning's run; tasks already made are not recalculated. Say so on
the screen. A later run the same day — somebody granted `work` at noon, a missed morning — keeps
the settings the day's first run used (`customer_followup_days`), so a quota raised at noon
reaches everybody, the new worker too, the next morning (D7).

## 7. Rules the screens must respect

1. Never record anything on copy / WhatsApp / call taps. Only the outcome sheet records.
2. Hide the date field for `no_answer`, `not_interested`, `do_not_contact`; require it for
   `follow_up_later`. The server refuses otherwise.
3. After any write, redraw from the response (`open_task`), not from local guesses.
4. Do not hold «مهام اليوم» across days in memory — the first call of the day generates tasks.
   The app reads the list again when it comes back on a later day (`FollowupDayWatch`).
5. Show the server's Arabic error message as is.

## 8. Current app code (reference)

`frontend/lib/features/followups/` — `models/followup_models.dart` (all shapes above),
`repositories/followup_repository_impl.dart` (every call), `presentation/views/` (the screens),
`presentation/widgets/` (task card, done card, outcome sheet, home box, order link).
Endpoints are in `frontend/lib/core/network/api_endpoints.dart` → `FollowupEndpoints`.
