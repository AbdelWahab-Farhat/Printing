# Print schedule Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or
> superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`)
> syntax for tracking.

**Goal:** One active print schedule the admin builds from «جاهزة للطباعة», reorders and rolls over,
which the print engineer reads live with two progress figures, plus read-only past schedules.

**Architecture:** A new Laravel `PrintSchedule` domain (tables `print_schedules` and
`print_schedule_entries`) that reads orders and never writes them. Figures are computed live while
a schedule is active and frozen into columns at close. Every write locks the schedule row and
checks an integer `version`. Changes are broadcast as a signal on one private channel. In the staff
app, a new `print_schedule` feature reuses `OrderCard` inside foldable entries.

**Tech Stack:** Laravel 12 / PHP 8.4, PostgreSQL, PHPUnit, Spatie permission, Reverb, Scramble;
Flutter, freezed/json_serializable, flutter_bloc, Dio, dartz `Either`, get_it (`sl`), go_router,
`dart_pusher_channels` behind `RealtimeClient`.

**Spec:** [PRINT-SCHEDULE-DESIGN.md](PRINT-SCHEDULE-DESIGN.md). Read it before your task; §n below
points into it.

## Global Constraints

- **Never `git commit`, never create a branch.** Leave every change uncommitted. Never `git add -A`.
  Each task ends with a suggested commit message for the user (English, Conventional Commits,
  scope `print-schedule`, no Arabic).
- Code comments and doc comments: **English only**. User-facing strings: **Arabic**, exactly as
  given in this plan.
- Backend tests: `cd backend; php -d memory_limit=1G vendor/bin/phpunit <path>`. Foreground only,
  never two suites at once. **Never run `php artisan migrate`**: tests migrate their own DB.
  Format with `vendor/bin/pint <changed files>`.
- Flutter SDK is not on PATH: use `C:\Users\ONYX\dev\flutter\bin\flutter.bat` and `dart.bat`.
- Codegen: `dart.bat run build_runner build --delete-conflicting-outputs` **without**
  `--build-filter`. Then `git status --short` in `frontend/` and `git checkout -- <path>` any
  generated file you did not mean to change. Keep the `.freezed.dart`/`.g.dart` files your change
  produces (they are committed).
- Flutter gate for every app task: `flutter.bat analyze lib test` has no new issues and the task's
  tests pass. Follow `frontend/RULES.md` (no hard-coded colours in screens, `try/catch` only in
  `safe_request.dart`, `Either<Failure, T>` from repositories and use cases).
- Staff app only (`frontend/`, package `dayaa`). The customer app is not touched.
- **Dependencies run one way:** `PrintSchedule` may import `Order`; `Order` must never import
  `PrintSchedule`. The order list's schedule tag is joined in the controller, like `nawris_parcel`.
- **No schedule write may change** an order's status, stock, ledger, deposits, payments or
  settlements (§11).
- Exact values: eligible statuses `ready_to_print`, `printing`. Completed statuses (§5.2): `ready`,
  `office_pickup`, `out_for_delivery`, `returned_courier`, `returned_carrier`, `returned_office`,
  `resend`, `delivered`, `settled`. Percentages are integers, **floored**, 0 when the total is 0.
  Schedule number shown as 3 digits (`024`). 1–100 order ids per request.

## Review Focus

1. **Two admins press «إنشاء جدول الطباعة» at the same moment.** One schedule is created; the other
   gets the Arabic refusal, not a 500 from the unique index. (Task 3 test
   `test_a_unique_violation_on_create_reads_as_already_active`.)
2. **An order archived (soft-deleted) while it sits in the schedule.** The schedule still loads,
   the entry counts as not completed, and it can be removed. (Task 2 test
   `test_an_archived_order_still_loads_and_is_not_completed`, Task 4 test
   `test_an_archived_entry_can_be_removed`.)
3. **Undo of «جاهزة» while the schedule is active.** The figures drop back on the next read, with
   no schedule write. (Task 2 test `test_undoing_ready_lowers_the_figures`.)
4. **An order sent back to «قيد التصميم» before a roll-over.** It is not carried, it stays
   frozen as not completed in the closed schedule, and its status is unchanged. (Task 5 test
   `test_roll_over_leaves_orders_that_left_the_press_road`.)
5. **A drag that fails to save (offline or 409).** The list snaps back to the server's order, no
   success message is shown, and on 409 the schedule reloads. (Task 12 test
   `failed reorder restores the previous sequence`.)

---

## File map

**Backend (new), `backend/app/Domain/PrintSchedule/`:** `Models/{PrintSchedule, PrintScheduleEntry}.php`,
`Enums/{PrintScheduleStatus, PrintScheduleChange}.php`, `Support/{PrintCompletion, PrintScheduleFigures}.php`,
`Actions/{LockPrintScheduleForWrite, GuardSchedulableOrders, CreatePrintSchedule, AddOrdersToPrintSchedule,
RemovePrintScheduleEntry, ReorderPrintSchedule, FreezePrintSchedule, ClosePrintSchedule,
RollOverPrintSchedule}.php`, `Events/PrintScheduleChanged.php`, `Exceptions/*.php` (Task 3–5),
`PrintScheduleService.php`.
`backend/app/Application/Api/V1/`: `Controllers/PrintScheduleController.php`,
`Requests/PrintSchedule/{StorePrintSchedule, AddPrintScheduleOrders, ReorderPrintSchedule,
VersionedPrintSchedule}Request.php`, `Resources/{PrintScheduleResource, PrintScheduleEntryResource}.php`.
`backend/app/Application/Realtime/`: `Events/PrintScheduleUpdated.php`,
`Listeners/{BroadcastPrintScheduleChange, BroadcastScheduledOrderChange}.php`.
Migrations `2026_12_17_100000_create_print_schedules_tables.php`,
`2026_12_17_100100_register_print_schedule_permissions.php`. Factories `PrintScheduleFactory`,
`PrintScheduleEntryFactory`. Tests under `backend/tests/Feature/PrintSchedule/`.
**Backend (modified):** `Domain/Identity/Enums/PermissionName.php`, `Domain/Order/Models/OrderItem.php`,
`Providers/AppServiceProvider.php`, `routes/api.php`, `routes/channels.php`,
`Controllers/OrderController.php`, `Controllers/OrderBundleController.php`,
`Resources/OrderResource.php`, `Docs/openapi.json` (regenerated).

**App (new), `frontend/lib/features/print_schedule/`:** `models/{print_schedule, print_schedule_tag}.dart`,
`repositories/print_schedule_repository.dart` (+ `_impl`), `usecases/print_schedule.dart`,
`presentation/viewmodel/{print_schedule_cubit, print_schedule_state, print_schedule_pick_cubit,
past_print_schedules_cubit}.dart`, `presentation/views/{print_schedule_page, print_schedule_pick_page,
past_print_schedules_page}.dart`, `presentation/widgets/{print_schedule_summary_card,
print_schedule_entry_tile, print_schedule_home_card, print_schedule_tag_chip, print_schedule_dialogs,
pick_bar}.dart`. Tests under `frontend/test/features/print_schedule/`.
**App (modified):** `core/permissions/app_permission.dart`, `core/network/api_endpoints.dart`,
`core/di/injector.dart`, `core/router/app_router.dart`, `features/orders/models/order.dart`,
`features/orders/presentation/widgets/order_card.dart`,
`features/orders/presentation/views/filtered_orders_page.dart`,
`features/home/presentation/views/home_page.dart`.

---

### Task 1: Backend — tables, models, permissions, print quantity

**Files:**
- Create: both migrations, both models, both factories, `Enums/PrintScheduleStatus.php`,
  `Support/PrintCompletion.php`.
- Modify: `PermissionName.php`, `OrderItem.php`.
- Test: `backend/tests/Feature/PrintSchedule/PrintScheduleSchemaTest.php`,
  `backend/tests/Feature/PrintSchedule/PrintCompletionTest.php`

**Patterns to copy:** `OrderBundle` model (`Auditable`, `HasAuditTrail`, `#[UseFactory]`,
`#[Fillable]`), `2026_12_09_100000_create_order_bundles_table.php` (partial unique index via
`DB::statement`), `2026_12_16_100100_register_preview_mockups_permission.php`.

**Interfaces:**
- Produces: table `print_schedules`: `id`, `number` (unsigned int, unique), `status` (string 10),
  `version` (unsigned int, default 1), `opened_by` (FK users, nullOnDelete), `opened_at`,
  `closed_by` (nullable FK), `closed_at` (nullable), frozen totals, all nullable:
  `orders_total`, `orders_completed`, `carried_over_count` (unsigned int), `bags_total`,
  `bags_printed`, `kilos_total`, `kilos_printed` (`decimal(14,3)`), timestamps.
  `CREATE UNIQUE INDEX print_schedules_one_active ON print_schedules ((status)) WHERE status = 'active'`.
- Table `print_schedule_entries`: `id`, `print_schedule_id` (FK cascadeOnDelete), `order_id`
  (FK orders, restrictOnDelete), `position` (unsigned int), `carried_from_entry_id` (nullable self
  FK, nullOnDelete), `added_by` (nullable FK users), frozen: `status_at_close` (nullable string 30),
  `completed_at_close` (nullable bool), `bags_at_close`, `kilos_at_close` (nullable
  `decimal(14,3)`), `carried_over` (bool, default false), timestamps. Unique
  `(print_schedule_id, order_id)`; index `order_id`. **No unique on position** (a reorder rewrites
  them in place).
- `enum PrintScheduleStatus: string { Active = 'active'; Closed = 'closed'; label(): 'نشط' / 'مغلق' }`.
- `PrintSchedule`: casts `status` → enum, dates, decimals as strings; relations `entries()`
  (HasMany, ordered by `position`), `opener()`, `closer()`; scope `active()`; `isActive(): bool`.
  Nothing mass-assignable except via actions (`#[Fillable([])]` or none).
- `PrintScheduleEntry`: relations `schedule()`, `order()` (**`withTrashed()`**), `carriedFrom()`.
- `PermissionName::ViewPrintSchedule = 'print_schedule.view'` (label `جدول الطباعة — اطلاع`),
  `ManagePrintSchedule = 'print_schedule.manage'` (label `جدول الطباعة — إدارة`), group
  `جدول الطباعة`. Migration registers both rows and grants nobody.
- Gate ability `print_schedule.read` in `AppServiceProvider`, true when the user can either
  permission. It is not a `PermissionName`, so it can't be ticked onto a role. Spatie's `before`
  returns null for an unknown name, so the defined gate answers.
- `OrderItem::printQuantity(): string`: `quantity − shortage_quantity`, 3 decimals, floored at
  `0.000`. It does **not** subtract `undelivered_quantity` (those bags were printed; §5.3).
- `final class PrintCompletion` with `static countsAsPrinted(OrderStatus $s): bool` (the nine
  completed statuses in Global Constraints) and `static isSchedulable(OrderStatus $s): bool`
  (`ReadyToPrint`, `Printing`).

- [ ] **Step 1: Write the failing tests.**
  - `PrintCompletionTest::test_completed_statuses` (data provider over **every** `OrderStatus`
    case: the nine → true, all others → false, so a new case fails the build).
  - `test_only_the_press_queue_is_schedulable`: `ready_to_print`, `printing` true, every other
    case false.
  - `PrintScheduleSchemaTest::test_a_second_active_schedule_is_refused_by_the_database`: insert two
    `active` rows → `UniqueConstraintViolationException`. Two `closed` rows are fine.
  - `test_an_order_is_in_a_schedule_once`: duplicate `(schedule, order)` → unique violation.
  - `test_print_quantity_subtracts_the_shortage_only`: quantity 500, shortage 50, undelivered 100
    → `'450.000'`; shortage 600 → `'0.000'`; both null → `'500.000'`.
  - `test_the_permissions_exist`: both rows in `permissions`. A user with `print_schedule.view`
    only, and one with `print_schedule.manage` only, both pass `Gate::allows('print_schedule.read')`;
    a user with neither fails.
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/PrintSchedule` → FAIL.
- [ ] **Step 3: Implement** the files above.
- [ ] **Step 4: Run** the folder → PASS. Then `vendor/bin/pint` on the changed files. (The app's
  permission contract test will fail until Task 8 adds the two cases; that is expected.)
- [ ] **Step 5: Suggested commit:** `feat(print-schedule): add schedule tables, permissions and print quantity`

### Task 2: Backend — live figures and the read endpoints

**Files:**
- Create: `Support/PrintScheduleFigures.php`, `PrintScheduleService.php` (read half),
  `Controllers/PrintScheduleController.php` (`active`, `show`), both resources.
- Modify: `routes/api.php`.
- Test: `backend/tests/Feature/PrintSchedule/PrintScheduleFiguresTest.php`,
  `backend/tests/Feature/PrintSchedule/PrintScheduleReadTest.php`

**Interfaces:**
- Consumes: Task 1 models, `PrintCompletion`, `OrderItem::printQuantity()`, `isPrinted()`,
  `pricing_unit` (`PricingUnit::Piece` → bags, `Kilogram` → kilos), `OrderListQuery::relations()`.
- Produces: `final readonly class PrintScheduleFigures` with `int $ordersTotal, int $ordersCompleted,
  string $bagsTotal, string $bagsPrinted, string $kilosTotal, string $kilosPrinted, int $carriedOver`;
  `ordersRemaining(): int`, `ordersPercent(): int`, `bagsRemaining(): string`, `bagsPercent(): int`,
  `toArray(): array` (keys `orders_total, orders_completed, orders_remaining, orders_percent,
  bags_total, bags_printed, bags_remaining, bags_percent, kilos_total, kilos_printed, carried_over`;
  decimals as 3-place strings, the rest ints). Factories: `static live(Collection $entries): self`
  (from current orders) and `static frozen(PrintSchedule $s): self` (from frozen columns).
- `PrintScheduleEntry::liveBags(): string`, `liveKilos(): string` (sum `printQuantity()` over the
  order's **printed** lines of that unit), `isCompleted(): bool` (live: order not trashed **and**
  `countsAsPrinted`; closed schedule: `completed_at_close`).
- `PrintScheduleService::active(): ?PrintSchedule` and `load(PrintSchedule): PrintSchedule`. Both
  eager-load `entries.order` with `OrderListQuery::relations()` prefixed by `order.`, plus
  `entries.order.items.product.productCategory.parent`,
  `entries.order.items.archivedProduct.productCategory.parent`, `opener`, `closer`.
  **One query per relation, never one per entry.**
- `figures(PrintSchedule): PrintScheduleFigures`: live when active, frozen when closed.
- Routes (auth group like the neighbours, names `print-schedules.*`), declared in this order:
  `GET print-schedules/active` (`can:print_schedule.read`) → `{data: schedule|null}`;
  `GET print-schedules/{printSchedule}` (`can:print_schedule.read`; a **closed** one also needs
  `print_schedule.manage`, else 403).
- `PrintScheduleResource` JSON: `id, number, status, version, opened_at, opened_by {id,name},
  closed_at, closed_by {id,name}|null, figures {…}, entries [...]`.
  `PrintScheduleEntryResource`: `id, position, order_id, order_code, customer_code, status`
  (live status while active, `status_at_close` when closed), `status_label, completed, bags,
  kilos, carried_in` (`carried_from_entry_id !== null`), `carried_over`, and `order` (full
  `OrderResource`) **only while the schedule is active**, and only to a reader who also has
  `orders.view` (the schedule's permission shows the run, not the customer and prices).

- [ ] **Step 1: Write the failing tests** (build orders with `Order::factory()->status(...)` and
  `OrderItem::factory()`):
  - `test_owner_example_orders_80_bags_40`: 5 entries; 4 orders `ready` with 200 bags each
    (800), one `printing` with 1,200 → orders 5/4/1/80, bags `2000.000`/`800.000`/`1200.000`/40.
  - `test_empty_schedule_is_zero_percent`: no entries → both percents 0, no exception.
  - `test_kilos_are_separate_from_bags`: a printed piece line 300 + a printed kilo line 15 →
    bags `300.000`, kilos `15.000`.
  - `test_plain_lines_are_not_counted`: a mixed order whose plain line is 1,000 pieces → excluded.
  - `test_partial_delivery_does_not_lower_printed_bags`: a `delivered` order, 500 qty,
    undelivered 100 → printed `500.000`.
  - `test_an_archived_order_still_loads_and_is_not_completed`: a `ready` order soft-deleted → GET
    active 200, entry `completed` false, orders_completed 0.
  - `test_undoing_ready_lowers_the_figures`: entry order `ready` → completed 1; set status back to
    `printing` → completed 0. Both read through the endpoint.
  - `PrintScheduleReadTest::test_active_is_null_when_none` → `{data: null}`.
  - `test_active_returns_entries_in_position_order_with_the_order_card` (positions 2,1,3 inserted
    out of order → returned 1,2,3; `entries.0.order.code` present).
  - `test_view_and_manage_can_read_and_others_cannot` (data provider: view → 200, manage → 200,
    none → 403).
  - `test_a_closed_schedule_needs_manage`: view-only → 403; manage → 200, no `order` key on its
    entries, `status` = `status_at_close`.
  - `test_reading_the_active_schedule_is_a_fixed_number_of_queries`: count queries with 2 entries
    and with 10. The two counts must be equal. Call `$this->freezeTime()` first, so time-based
    lookups don't add queries between the two runs.
- [ ] **Step 2: Run** the two files → FAIL.
- [ ] **Step 3: Implement.** Controller doc-blocks in English like `OrderBundleController`.
- [ ] **Step 4: Run** → PASS; pint.
- [ ] **Step 5: Suggested commit:** `feat(print-schedule): compute schedule figures and read the active schedule`

### Task 3: Backend — create, add orders, and the candidates list

**Files:**
- Create: `Actions/{LockPrintScheduleForWrite, GuardSchedulableOrders, CreatePrintSchedule,
  AddOrdersToPrintSchedule}.php`, `Enums/PrintScheduleChange.php`, `Events/PrintScheduleChanged.php`,
  `Exceptions/{PrintScheduleAlreadyActive, OrderNotSchedulable, OrderAlreadyScheduled,
  PrintScheduleIsClosed, PrintScheduleWasChanged}.php`,
  `Requests/PrintSchedule/{StorePrintScheduleRequest, AddPrintScheduleOrdersRequest}.php`.
- Modify: `PrintScheduleService.php`, `PrintScheduleController.php`, `routes/api.php`.
- Test: `backend/tests/Feature/PrintSchedule/PrintScheduleCreateTest.php`,
  `backend/tests/Feature/PrintSchedule/PrintScheduleCandidatesTest.php`

**Patterns to copy:** `AttachOrdersToBundle` (transaction, lock, missing ids → `ModelNotFoundException`),
`OrderAlreadyInABundle` (`DomainException::make`), `InstantPriceRevisionOutdated` (409).

**Interfaces:**
- `enum PrintScheduleChange: string`: `Created, OrdersAdded, OrderRemoved, Reordered, RolledOver,
  Closed, OrderChanged` (snake_case values).
- `final readonly class PrintScheduleChanged { int $scheduleId; PrintScheduleChange $change; }`
  (Dispatchable), dispatched **after commit** by every write action (`DB::afterCommit`).
- `LockPrintScheduleForWrite::__invoke(PrintSchedule $s, int $version): PrintSchedule`: locks the
  row `FOR UPDATE`, throws `PrintScheduleIsClosed` if closed and `PrintScheduleWasChanged` (409)
  if `version` differs. The caller increments `version` once per write.
- `GuardSchedulableOrders::__invoke(list<int> $orderIds, ?PrintSchedule $into): Collection<Order>`:
  locks the orders (`withTrashed`, ordered by id). Missing → `ModelNotFoundException`. Trashed or
  `!isSchedulable` → `OrderNotSchedulable`. Already in `$into` → `OrderAlreadyScheduled`.
  Returns them **in request order**.
- `CreatePrintSchedule::__invoke(list<int> $orderIds, User $actor): PrintSchedule`: number =
  `max(number)+1` (1 when none), status active, `opened_at` now. Entries get positions 1..n in
  request order. A `UniqueConstraintViolationException` → `PrintScheduleAlreadyActive`.
- `AddOrdersToPrintSchedule::__invoke(PrintSchedule, int $version, list<int> $orderIds, User): PrintSchedule`:
  appends after the last position.
- Service: `create(...)`, `add(...)`, and `candidates(list<OrderStatus> $statuses, ?string $search,
  int $perPage): LengthAwarePaginator<Order>`. Candidates are orders in the given statuses (default
  both eligible ones; any other value is dropped) that are not in the active schedule and not
  trashed. Oldest `updated_at` first; `search` matches `code` and the customer's name/code/phone
  (reuse the order search helper if it is reachable without importing back). Relations:
  `OrderListQuery::relations()`.
- Routes: `GET print-schedules/candidates` (manage, declared **before** `{printSchedule}`),
  `POST print-schedules` (manage, body `order_ids: array 1–100 of distinct ints`) → 201,
  `POST print-schedules/{printSchedule}/entries` (manage, body `version: int`, `order_ids`) → 200.
  Both return the loaded schedule.
- Arabic messages (exact):
  - `PrintScheduleAlreadyActive` → «يوجد جدول طباعة نشط بالفعل — أضف إليه أو أنشئ جدولاً جديداً مع ترحيل المتبقي».
  - `OrderNotSchedulable::wrongStatus($code, $label)` → «الطلبية {code} حالتها «{label}» — لا يُجدول إلا ما هو «جاهزة للطباعة» أو «قيد الطباعة»».
  - `OrderNotSchedulable::archived($code)` → «الطلبية {code} محذوفة».
  - `OrderAlreadyScheduled($code, $position)` → «الطلبية {code} في الجدول بالفعل (#{position})».
  - `PrintScheduleIsClosed` → «هذا الجدول مغلق ولا يمكن تعديله».
  - `PrintScheduleWasChanged` (409) → «تغيّر الجدول من جلسة أخرى — حدّث الجدول وأعد المحاولة».
  - Success: create «تم إنشاء جدول الطباعة», add «تمت إضافة الطلبيات إلى الجدول».

- [ ] **Step 1: Write the failing tests.**
  - `test_create_numbers_and_orders_entries_as_selected`: ids [c, a, b] → positions 1,2,3 in
    that order, number 1, `opened_by` actor, 201. A second schedule after closing the first →
    number 2.
  - `test_create_refuses_when_one_is_active` → 422 with the exact message.
  - `test_a_unique_violation_on_create_reads_as_already_active`: insert an active row directly
    *after* the action's own check (bind a decorated action, or a DB listener), so the insert
    itself collides → 422, not 500.
  - `test_ineligible_orders_are_refused_by_name` (data provider: `designing`, `ready`,
    `shortage`, archived) → 422, message names the code, **nothing** created.
  - `test_add_appends_to_the_end_and_bumps_the_version`.
  - `test_add_refuses_an_order_already_in_the_schedule` → message with `(#n)`.
  - `test_add_with_a_stale_version_is_409`.
  - `test_add_to_a_closed_schedule_is_refused`.
  - `test_an_order_in_a_closed_schedule_can_be_scheduled_again`.
  - `test_writes_need_manage` (data provider: create, add; view-only → 403).
  - `test_create_dispatches_one_change_after_commit` (`Event::fake([PrintScheduleChanged::class])`).
  - `PrintScheduleCandidatesTest::test_lists_both_statuses_unscheduled_only`: ready_to_print,
    printing, one of them scheduled, one `ready`, one archived → the 2 unscheduled eligible ones.
  - `test_status_filter_narrows_and_unknown_values_are_dropped`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS; pint.
- [ ] **Step 5: Suggested commit:** `feat(print-schedule): create a schedule and add orders to it`

### Task 4: Backend — remove and reorder

**Files:**
- Create: `Actions/{RemovePrintScheduleEntry, ReorderPrintSchedule}.php`,
  `Exceptions/{PrintScheduleEntryIsCompleted, PrintScheduleSequenceMismatch}.php`,
  `Requests/PrintSchedule/{ReorderPrintScheduleRequest, VersionedPrintScheduleRequest}.php`.
- Modify: service, controller, routes.
- Test: `backend/tests/Feature/PrintSchedule/PrintScheduleManageTest.php`

**Interfaces:**
- `RemovePrintScheduleEntry::__invoke(PrintSchedule, int $version, PrintScheduleEntry, User): PrintSchedule`:
  refuses a completed entry (live), deletes the entry row, renumbers the rest 1..n keeping their
  order. **Any not-completed entry may be removed**, including design, shortage, cancelled and
  archived (§7.4).
- `ReorderPrintSchedule::__invoke(PrintSchedule, int $version, list<int> $entryIds, User): PrintSchedule`:
  ```
  current = entries by position
  if sort(entryIds) != sort(current ids) or duplicates -> SequenceMismatch
  for each completed entry e at index i in current: entryIds[i] must be e.id -> else EntryIsCompleted
  write position = index + 1 for every entry whose position changed
  ```
- Routes: `DELETE print-schedules/{printSchedule}/entries/{entry}` (manage, `scopeBindings()`,
  query `version`), `PUT print-schedules/{printSchedule}/sequence` (manage, body `version`,
  `entry_ids`). Both return the loaded schedule.
- Messages: `PrintScheduleEntryIsCompleted($code)` → «الطلبية {code} مكتملة الطباعة — لا تُزال ولا يتغيّر ترتيبها»;
  `PrintScheduleSequenceMismatch` → «الترتيب المرسل لا يطابق طلبيات الجدول — حدّث الجدول وأعد المحاولة».
  Success: remove «تمت إزالة الطلبية من الجدول», reorder «تم حفظ الترتيب».

- [ ] **Step 1: Write the failing tests.**
  - `test_remove_closes_up_positions_and_keeps_the_order_status`: 4 entries, remove #2 → 1,2,3;
    the order's `status` and `updated_at` are unchanged.
  - `test_a_completed_entry_cannot_be_removed` → 422.
  - `test_an_archived_entry_can_be_removed`.
  - `test_removed_order_can_be_added_again`.
  - `test_reorder_moves_incomplete_entries_around_fixed_completed_ones`: [A✓, B, C, D✓, E] →
    send [A, E, C, D, B] → saved.
  - `test_reorder_refuses_moving_a_completed_entry`: send [B, A, …] → 422.
  - `test_reorder_refuses_a_missing_foreign_or_duplicate_id` (data provider) → 422 mismatch.
  - `test_status_changes_never_reorder`: move an entry's order to `ready` via the status endpoint
    → positions unchanged.
  - `test_stale_version_on_remove_and_reorder_is_409`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS; pint.
- [ ] **Step 5: Suggested commit:** `feat(print-schedule): remove and reorder scheduled orders`

### Task 5: Backend — close, roll over, past schedules, and the "touches nothing" guard

**Files:**
- Create: `Actions/{FreezePrintSchedule, ClosePrintSchedule, RollOverPrintSchedule}.php`.
- Modify: service, controller, routes.
- Test: `backend/tests/Feature/PrintSchedule/PrintScheduleCloseTest.php`,
  `backend/tests/Feature/PrintSchedule/PrintScheduleSideEffectsTest.php`

**Interfaces:**
- `FreezePrintSchedule::__invoke(PrintSchedule $locked, User $actor, list<int> $carriedEntryIds): void`:
  for every entry writes `status_at_close`, `completed_at_close`, `bags_at_close`,
  `kilos_at_close` (live values) and `carried_over` (in the list). It also writes the schedule's
  frozen totals from `PrintScheduleFigures::live`, plus `carried_over_count`, `closed_at`,
  `closed_by`, and status closed.
- `ClosePrintSchedule::__invoke(PrintSchedule, int $version, User): PrintSchedule`: freeze with no
  carried entries.
- `RollOverPrintSchedule::__invoke(PrintSchedule, int $version, list<int> $newOrderIds, User): PrintSchedule`
  (returns the **new** schedule). One transaction:
  1. Lock.
  2. Pick the carried entries: not completed, order not trashed and `isSchedulable`, in position
     order.
  3. Guard the new ids: they must not already be among the carried orders, so pass the new
     schedule as `$into` after carrying.
  4. Freeze the old schedule.
  5. Create the new schedule with the next number.
  6. Carried entries get positions 1..k with `carried_from_entry_id`, and the new orders follow.
  Any failure rolls the whole thing back.
- Service: `close`, `rollOver`, `closed(int $perPage)`: closed schedules newest first, without
  entries, with frozen figures.
- Routes: `GET print-schedules` (manage, closed list, `per_page` clamped 1–50),
  `POST print-schedules/{printSchedule}/close` (manage, `version`),
  `POST print-schedules/{printSchedule}/roll-over` (manage, `version`, optional `order_ids`) → 201
  with the new schedule. Success: close «تم إغلاق الجدول», roll-over «تم إنشاء جدول جديد وترحيل المتبقي».

- [ ] **Step 1: Write the failing tests.**
  - `test_owner_roll_over_example`: schedule 024 with 5 entries, 4 `ready`, 1 `printing`; roll
    over with 5 new orders →
    - 024 is closed with frozen orders 5/4, 80%, `carried_over_count` 1;
    - 025 is active with 6 entries, the carried one at #1, the new ones at #2–#6 in request
      order, completed 0.
  - `test_add_instead_gives_ten_and_forty_percent`: same start, add 5 → 10 entries, 4 completed,
    40%.
  - `test_closed_figures_do_not_move_when_the_carried_order_finishes_later`: after roll-over move
    the carried order to `ready` → 024 still 80% and its entry `completed` false; 025 counts it.
  - `test_roll_over_leaves_orders_that_left_the_press_road`: an entry whose order went back to
    `designing` → not carried, frozen as not completed, status still `designing`.
  - `test_roll_over_with_no_new_orders_and_with_everything_completed`: all `ready` → new schedule
    with 0 entries, old 100%.
  - `test_close_unschedules_the_rest_and_freezes`: then each of those orders is a candidate again.
  - `test_a_closed_schedule_refuses_every_write` (data provider: add, remove, reorder, close,
    roll-over) → 422.
  - `test_roll_over_failing_halfway_changes_nothing`: one new id ineligible → old schedule still
    active, same version, no new row.
  - `test_completing_everything_does_not_close`: all entries `ready` → GET active still `active`.
  - `test_past_list_needs_manage_and_is_newest_first`.
  - `PrintScheduleSideEffectsTest::test_no_schedule_action_touches_anything_else`:
    - Arrange an order in `ready_to_print` with stock drawn and a deposit payment recorded (use
      the helpers in `tests/Support/` the order tests use), then snapshot the row count of
      **every** table (`Schema::getTableListing()`) except `print_schedules`,
      `print_schedule_entries` and the audit table, plus the order and its items as arrays.
    - Run create, add, reorder, remove, add again, roll over, close.
    - Assert the snapshot is identical.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** the whole
  `tests/Feature/PrintSchedule` folder → PASS; pint.
- [ ] **Step 5: Suggested commit:** `feat(print-schedule): close a schedule and roll the rest into a new one`

### Task 6: Backend — live updates

**Files:**
- Create: `Application/Realtime/Events/PrintScheduleUpdated.php`,
  `Application/Realtime/Listeners/{BroadcastPrintScheduleChange, BroadcastScheduledOrderChange}.php`.
- Modify: `routes/channels.php`, `AppServiceProvider.php`.
- Test: `backend/tests/Feature/PrintSchedule/PrintScheduleRealtimeTest.php`

**Patterns to copy:** `StaffInternalTicketsChanged`, `BroadcastInternalTicketChange` (`defer`),
`InternalTicketRealtimeTest` (`Event::fake`, channel name assertions).

**Interfaces:**
- `PrintScheduleUpdated implements ShouldBroadcastNow, ShouldRescue`: `NAME =
  'print_schedule.changed'`, channel `new PrivateChannel('print-schedule')`, payload
  `{schedule_id, change}` only.
- Channel `print-schedule`, guard `sanctum`, authorised by `$user->can('print_schedule.read')`.
- `BroadcastPrintScheduleChange` listens to `PrintScheduleChanged` and fires the broadcast in
  `defer`.
- `BroadcastScheduledOrderChange` is registered as a **singleton**. `queue(int $orderId)` collects
  ids, and the first call registers one `defer()` that does three things:
  - finds the active schedule's entries among those ids in one query;
  - if any match, fires exactly one `PrintScheduleUpdated` with change `order_changed`;
  - clears the set.
  It is fed from `OrderStatusChanged`, `OrderStatusUndone`, `eloquent.deleted`/`eloquent.restored`
  on `Order`, and `eloquent.saved`/`eloquent.deleted` on `OrderItem`.

- [ ] **Step 1: Write the failing tests.**
  - `test_each_schedule_write_broadcasts_once` (data provider over the six writes).
  - `test_a_scheduled_order_changing_status_broadcasts`.
  - `test_an_unscheduled_order_changing_status_is_silent`.
  - `test_editing_three_lines_of_a_scheduled_order_broadcasts_once`.
  - `test_the_channel_admits_view_and_manage_only`: POST `broadcasting/auth` as each kind of user,
    following the existing channel auth tests.
  - `test_the_payload_is_only_an_id_and_a_reason`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS; pint.
- [ ] **Step 5: Suggested commit:** `feat(print-schedule): broadcast schedule changes to open screens`

### Task 7: Backend — the schedule tag on orders, and the API spec

**Files:**
- Modify: `PrintScheduleService.php`, `OrderController.php`, `OrderBundleController.php`,
  `OrderResource.php`, `PrintScheduleController.php` (candidates and entry orders),
  `Docs/openapi.json` (regenerated).
- Test: `backend/tests/Feature/PrintSchedule/PrintScheduleTagTest.php`

**Interfaces:**
- `PrintScheduleService::placementsFor(list<int> $orderIds): array<int, array{id:int, number:int, position:int}>`,
  active schedule only, one query.
- Controllers set `$order->setAttribute('print_schedule', …)` beside every `nawris_parcel`
  site: `withParcelCode`, `withParcelCodes`, and the bundle controller's loop. Do not rename
  those helpers. Add a sibling call at each site.
- The attach writes the placement for scheduled orders and **`null` for every other order it
  was given**, so the app can tell "not scheduled" (`null`) from "not loaded" (key absent).
- `OrderResource`: emit `print_schedule` only when the attribute was set, tested with
  `array_key_exists('print_schedule', $this->resource->getAttributes())`, not `isset`, which is
  false for `null`.

- [ ] **Step 1: Write the failing tests.**
  - `test_the_orders_list_tags_scheduled_orders`: `GET orders?status=ready_to_print` → scheduled
    one has `print_schedule.number` and `.position`; other has `print_schedule: null`.
  - `test_the_order_screen_tags_it_too`: `GET orders/{id}`.
  - `test_a_closed_schedule_tags_nothing`.
  - `test_the_list_gains_one_query_not_one_per_row`: query count with 2 and 10 orders differs by
    zero.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS; run
  `tests/Feature/Orders` (the order resource is shared) → PASS; pint.
- [ ] **Step 5: Run** `composer spec` in `backend/` and check `git diff --stat ../Docs/openapi.json`
  shows the new paths.
- [ ] **Step 6: Suggested commit:** `feat(print-schedule): tag scheduled orders in the orders list`

### Task 8: App — models, repository, use cases, permissions, routes

**Files:**
- Create: `models/print_schedule.dart`, `models/print_schedule_tag.dart`, the repository pair,
  `usecases/print_schedule.dart`.
- Modify: `app_permission.dart`, `api_endpoints.dart`, `injector.dart`, `app_router.dart` (route
  constants only; pages are wired in later tasks), `features/orders/models/order.dart`.
- Test: `frontend/test/features/print_schedule/print_schedule_model_test.dart`,
  `frontend/test/features/print_schedule/print_schedule_repository_test.dart`

**Patterns to copy:** `features/order_bundles/` (models, `usecases/order_bundles.dart`, repository
impl over `safe_request.dart`), `InternalTicketsRepositoryImpl.watchMine` / `liveResumed` for
realtime, `OrderBundleRef` for the tag.

**Interfaces:**
- `AppPermission.viewPrintSchedule('print_schedule.view', 'جدول الطباعة — اطلاع')`,
  `AppPermission.managePrintSchedule('print_schedule.manage', 'جدول الطباعة — إدارة')`.
  The existing `permission_contract_test.dart` must pass.
- `Session` extension or helper `bool get canReadPrintSchedule` = view || manage.
- freezed models (JSON keys exactly as Tasks 2 and 5):
  - `PrintSchedule {id, number, status (PrintScheduleStatus active|closed), version, openedAt,
    openedBy, closedAt?, closedBy?, figures, entries}`;
  - `PrintScheduleFigures {...}` (decimals parsed with `core/utils/fixed_point.dart`);
  - `PrintScheduleEntry {id, position, orderId, orderCode, customerCode, status (OrderStatus),
    completed, bags, kilos, carriedIn, carriedOver, order (Order?)}`;
  - `PrintScheduleTag {id, number, position}`.
  `String get displayNumber` → `number.toString().padLeft(3, '0')`.
- `Order` gains `@JsonKey(name: 'print_schedule') PrintScheduleTag? printSchedule`.
- `PrintScheduleEndpoints`: `active`, `schedules`, `candidates`, `schedule(id)`, `entries(id)`,
  `entry(id, entryId)`, `sequence(id)`, `rollOver(id)`, `close(id)`, `channel = 'print-schedule'`
  (format it as `InternalTicketEndpoints.channel` does), `changedEvent = 'print_schedule.changed'`.
- `PrintScheduleRepository`:
  - reads: `getActive(): Either<Failure, PrintSchedule?>`, `get(int id)`,
    `getPast({int page})` → `Paginated<PrintSchedule>`,
    `getCandidates({List<OrderStatus> statuses, String? search, int page})` → `Paginated<Order>`;
  - writes: `create(List<int> orderIds)`, `add(int id, int version, List<int> orderIds)`,
    `remove(int id, int version, int entryId)`, `reorder(int id, int version, List<int> entryIds)`,
    `rollOver(int id, int version, List<int> orderIds)`, `close(int id, int version)`. Each
    returns `Either<Failure, PrintSchedule>`;
  - live: `Stream<void> watch()`, `Stream<void> get liveResumed`.
- One use-case class per repository method, registered in a `_registerPrintSchedule()` block.
- Route constants: `printSchedule = '/print-schedule'`, `printScheduleHistory =
  '/print-schedule/history'`, `printSchedulePick = '/print-schedule/pick'`, `printScheduleDetailPath
  = '/print-schedule/:id'`, `printScheduleDetail(int id)`. The `:id` route opens for managers
  only; a viewer's link redirects to the active schedule, because the server refuses them a
  closed one.

- [ ] **Step 1: Write the failing tests:**
  - fixture JSON for an active schedule with one completed entry carrying an `order`, and a closed
    one with no `order` → `fromJson` fields and `displayNumber` `'024'`;
  - an order JSON with `print_schedule: null` and with an object;
  - the repository sends `version` and `entry_ids`, maps 409 to `ServerFailure(statusCode: 409)`,
    and maps `{data: null}` to `Right(null)` (mock Dio as the bundle repository test does).
- [ ] **Step 2: Run** `flutter.bat test test/features/print_schedule` → FAIL.
- [ ] **Step 3: Implement**, then run codegen (Global Constraints).
- [ ] **Step 4: Run** the folder plus `test/core/permissions` → PASS; analyze clean.
- [ ] **Step 5: Suggested commit:** `feat(print-schedule): add schedule models and repository to the staff app`

### Task 9: App — the schedule screen (read side, live)

**Files:**
- Create: `print_schedule_cubit.dart`, `print_schedule_state.dart`, `print_schedule_page.dart`,
  `print_schedule_summary_card.dart`, `print_schedule_entry_tile.dart`.
- Modify: `app_router.dart` (wire `printSchedule` and `printScheduleDetailPath`), `injector.dart`.
- Test: `frontend/test/features/print_schedule/print_schedule_cubit_test.dart`,
  `frontend/test/features/print_schedule/print_schedule_page_test.dart`

**Interfaces:**
- `PrintScheduleCubit(int? id)` (null means active). Methods: `load()`, `refresh()` (silent, keeps
  the current list on screen), `toggle(int entryId)` (fold or unfold, local only). It subscribes
  to `watch()` and `liveResumed` and calls `refresh()` on each, and cancels them in `close()`.
  Write methods arrive in Task 12.
- State (freezed): `loading | failure(Failure) | empty | loaded(PrintSchedule schedule,
  Set<int> unfolded, bool managing, bool saving)`.
- Screen (§9.2):
  - App bar title `جدول الطباعة #{displayNumber}`, subtitle `بدأ {date time}` plus a status chip
    (`نشط`/`مغلق`).
  - One `PrintScheduleSummaryCard`:
    - the first line reads `{n} طلبيات · {bags} كيس`;
    - two bars: `الطلبات {p}%` with `{c} مكتملة · {r} متبقية`, and `الأكياس {p}%` with
      `{printed} مطبوع · {remaining} متبقٍ`;
    - the kilo line `+ {k} كغ ({kp} كغ مطبوع)` only when `kilosTotal > 0`.
  - Entries in position order:
    - folded: `#{position}`, `orderCode`, `customerCode`, `{bags} كيس`, then `{kilos} كغ` if > 0,
      then `OrderStatusChip`;
    - unfolded (active schedule only): the existing `OrderCard(order: entry.order!)`, unchanged,
      with `onTap` opening the order detail route. Reload on return.
  - Pull to refresh.
  - With no active schedule: `لا يوجد جدول نشط`, plus `إنشاء جدول الطباعة` for managers, which
    opens the pick page (Task 11).
  - Colours come from the theme / `app_tones.dart`.

- [ ] **Step 1: Write the failing tests:**
  - `load shows entries in position order`;
  - `a realtime signal refetches without a loading flash`;
  - `resume refetches`;
  - `no active schedule shows the empty state`;
  - `kilo line hidden when zero`;
  - `unfolding shows OrderCard`;
  - `closed schedule entries do not unfold` (no `order`);
  - `0 entries shows 0% bars`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS; analyze clean.
- [ ] **Step 5: Suggested commit:** `feat(print-schedule): show the active schedule with live progress`

### Task 10: App — home card and the tag on order cards

**Files:**
- Create: `print_schedule_home_card.dart`, `print_schedule_tag_chip.dart`.
- Modify: `home_page.dart`, `order_card.dart`.
- Test: `frontend/test/features/print_schedule/print_schedule_home_card_test.dart`,
  `frontend/test/features/print_schedule/print_schedule_tag_chip_test.dart`

**Interfaces:**
- `PrintScheduleHomeCard`: loads itself through `GetActivePrintSchedule`, like `FollowupHomeBox`,
  and refreshes on `watch()`. The home page places it above the shop boards only when
  `canReadPrintSchedule`. It shows `جدول الطباعة #{n}` + `نشط` + the two mini bars, or
  `لا يوجد جدول نشط`. Tap → `Routes.printSchedule`.
- `PrintScheduleTagChip(tag)`: `جدول {displayNumber} · #{position}`. `OrderCard` draws it in the
  badge row when `order.printSchedule != null`, and takes a new `showScheduleTag` flag (default
  true). The schedule screen passes false.

- [ ] **Step 1: Tests:**
  - `hidden without either permission`;
  - `shows the number and both percents`;
  - `empty state text`;
  - `tap opens the schedule`;
  - `chip text is جدول 024 · #2`;
  - `OrderCard draws the chip only when tagged and allowed`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS, plus
  `test/features/home` and `test/features/orders` (shared widgets); analyze clean.
- [ ] **Step 5: Suggested commit:** `feat(print-schedule): add the home card and the schedule tag on orders`

### Task 11: App — select mode (create, add, add-or-roll-over)

**My call:** select mode is a **separate pick page** over the candidates endpoint, not a mode
inside `FilteredOrdersPage`. That page is shared by every home card and has no selection
concept, and the candidates endpoint already excludes scheduled orders (§9.3: "cannot be
selected").

**Files:**
- Create: `print_schedule_pick_cubit.dart`, `print_schedule_pick_page.dart`, `pick_bar.dart`.
- Modify: `filtered_orders_page.dart`, `app_router.dart`, `injector.dart`.
- Test: `frontend/test/features/print_schedule/print_schedule_pick_cubit_test.dart`,
  `frontend/test/features/print_schedule/print_schedule_pick_page_test.dart`

**Interfaces:**
- `enum PickSource { readyToPrint, schedule }`, passed as route `extra`:
  - `readyToPrint` lists statuses `[ready_to_print]`;
  - `schedule` lists `[ready_to_print, printing]`.
- `PrintSchedulePickCubit`: a paged list (reuse `PagedCubit`) plus `Set<int> selected`.
  - `toggle(Order)`.
  - `selectedBags` / `selectedKilos` are summed client-side from the selected orders' printed
    lines, the same rule as §5.3. If the line model lacks the printed flag, show only the count.
    **Builder: check `OrderItem` in the app; do not invent a flag.**
  - `submit(PickAction)` → `create | add | rollOver`. It returns the resulting schedule and only
    pops on `Right`.
- The page shows `OrderCard`s with a check overlay; tap toggles. The bottom `PickBar` reads
  `{n} محددة · {bags} كيس` and offers:
  - no active schedule: `إنشاء جدول الطباعة`;
  - active schedule, from the ready-to-print list: `إضافة إلى الجدول الحالي` and
    `جدول جديد وترحيل المتبقي` (the latter confirms with the roll-over dialog from Task 12);
  - from the schedule: `إضافة إلى الجدول`.
  On success it replaces the route with the schedule screen and shows the server's message. On
  failure it shows the server's message and keeps the selection.
- `FilteredOrdersPage`: when `filter` is exactly `[ready_to_print]` **and** the user has manage,
  the app bar gains `تحديد` (opens the pick page) and a schedule icon (opens
  `Routes.printSchedule`). The schedule icon also shows for view-only users.

- [ ] **Step 1: Tests:**
  - `toggle updates count`;
  - `create pops to the schedule only after the server answers`;
  - `failure keeps the selection and shows the message`;
  - `bar offers create when none active and add-or-roll-over when one is`;
  - `the select action appears only on the ready-to-print list and only for managers`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS; analyze clean.
- [ ] **Step 5: Suggested commit:** `feat(print-schedule): select orders to create or extend a schedule`

### Task 12: App — manage mode, roll over and close

**Files:**
- Create: `print_schedule_dialogs.dart`.
- Modify: `print_schedule_cubit.dart`, `print_schedule_state.dart`, `print_schedule_page.dart`,
  `print_schedule_entry_tile.dart`.
- Test: extend `print_schedule_cubit_test.dart` and `print_schedule_page_test.dart`.

**Interfaces:**
- Cubit methods:
  - `toggleManaging()`;
  - `move(int fromIndex, int toIndex)`: works **only over the incomplete slots**. Completed entries
    keep their indices. The cubit applies the move optimistically, sends the full `entryIds`, and
    restores the previous list on `Left`;
  - `remove(int entryId)`;
  - `rollOver()`, `close()`.
  - **On 409** from any of these: show the server's message and `refresh()`.
  - Success messages come from the server.
- Admin bar under the summary card, managers only: `إضافة طلبات` (pick page, `PickSource.schedule`)
  and `إدارة الجدول` / `تم` (toggle).
- ⋮ menu: `جدول جديد وترحيل المتبقي`, `إغلاق الجدول`, `الجداول السابقة`.
- Manage mode uses `ReorderableListView.builder` with `buildDefaultDragHandles: false`, a
  `ReorderableDragStartListener` and a remove icon only on incomplete entries.
- Dialogs (exact text):
  - remove: title `إزالة الطلبية {code} من الجدول؟`, body `تبقى على حالتها ويمكن إضافتها مجدداً.`;
  - close: title `إغلاق الجدول #{n}؟`. Body: if incomplete > 0,
    `{k} طلبية غير مكتملة ستخرج من الجدول وتبقى على حالتها.`; otherwise `كل الطلبيات مكتملة.`;
  - roll-over: title `جدول جديد وترحيل المتبقي؟`, body
    `ستُرحّل {c} طلبية غير مكتملة إلى الجدول الجديد بنفس ترتيبها.`. Add the line
    `{o} طلبية خرجت من مسار الطباعة لن تُرحّل.` when o > 0. `c` counts incomplete entries whose
    status is ready_to_print or printing, and `o` counts the other incomplete ones;
  - buttons: `تأكيد` / `إلغاء`.

- [ ] **Step 1: Tests:**
  - `move among incomplete keeps completed indices`: [A✓,B,C,D✓,E], drag E onto index 1. The
    incomplete subsequence [B,C,E] becomes [E,B,C], and the sent `entryIds` are [A,E,B,D,C];
  - `failed reorder restores the previous sequence`;
  - `409 refreshes`;
  - `remove confirms then calls the server`;
  - `close dialog shows the incomplete count`;
  - `roll-over replaces the screen with the new schedule`;
  - `engineer sees no admin bar, no menu, no handles`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS; analyze clean.
- [ ] **Step 5: Suggested commit:** `feat(print-schedule): manage, roll over and close a schedule in the app`

### Task 13: App — past schedules

**Files:**
- Create: `past_print_schedules_cubit.dart`, `past_print_schedules_page.dart`.
- Modify: `app_router.dart`, `injector.dart`.
- Test: `frontend/test/features/print_schedule/past_print_schedules_page_test.dart`

**Interfaces:**
- A paged list (reuse `PagedCubit` / `PagedListView`) of closed schedules, newest first. Each row
  shows:
  - `#{n}`;
  - `{opened} ← {closed}`;
  - `{orders} طلبيات · {bags} كيس`;
  - `الطلبات {p}% · الأكياس {q}%`;
  - `رُحّل {c}` when c > 0.
  Tap → `Routes.printScheduleDetail(id)`, which reuses the Task 9 screen read-only (no admin bar,
  no menu, entries folded only, each showing its frozen status and `رُحّلت` when `carriedOver`).
- Route and menu entry for managers only. View-only users never see it, and the server returns 403
  anyway.

- [ ] **Step 1: Tests:** `lists newest first with both percents`, `carried count hidden when 0`,
  `opening one shows frozen statuses and no admin tools`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** the whole
  `test/features/print_schedule` folder → PASS; analyze clean.
- [ ] **Step 5: Suggested commit:** `feat(print-schedule): list past schedules with their final figures`

---

## Calls made in this plan (check these while reviewing)

- **Percentages:** floored integers, so 99.6% shows as 99% and 100% appears only when everything
  is done.
- **Select mode:** a separate pick page over a candidates endpoint (Task 11), not a mode inside the
  shared filtered-orders screen.
- **Schedule numbers:** `max+1` under the one-active index, shown as 3 digits.
- **Live updates:** one broadcast channel `print-schedule`. Line edits and archive/restore are
  caught with Eloquent events, deduplicated to one signal per request.
- **The order tag** is joined in the controllers, like `nawris_parcel`, because `Order` may not
  import `PrintSchedule`.
- **A stale `version` is 409; other refusals are 422.** Order status changes do not bump
  `version`: they don't change the sequence.
- **Removing** is allowed for any incomplete entry (design §7.4).
