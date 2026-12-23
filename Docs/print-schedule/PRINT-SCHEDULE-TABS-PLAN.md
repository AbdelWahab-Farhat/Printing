# Print Schedule Tabs and Status Colours Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Split the print schedule into "In progress" and "Done" tabs, give its statuses clear colours and icons, and close two small gaps in how the server counts printed work.

**Architecture:** The server already marks each entry `completed`, and the app splits the list on that flag alone. The new look is passed into the shared order chip and card as an optional value, so every other screen stays as it is. The server changes are the completion rule, the percentages and one new field.

**Tech Stack:** Laravel / PHPUnit (`backend/`), Flutter / Cubit / Freezed (`frontend/`).

**Spec:** The Design section below, which adds to [PRINT-SCHEDULE-DESIGN.md](PRINT-SCHEDULE-DESIGN.md).

---

## Design

### Why

Printed orders crowd the list, delivery statuses sit among press statuses, and several statuses share one teal. The press engineer should open the schedule and see only what is left to print.

### Approaches

| Question | Considered | Picked |
|---|---|---|
| Where do the new colours apply? | A: the whole app. B: the print schedule only | **B, by the owner on 2026-12-23** |
| How do they reach the opened card, which other screens share? | Copy the card, or pass an optional look into it | Optional look: one card to maintain, and no change where it is not passed |
| Who splits the tabs? | The server sends two lists, or the app splits on `completed` | The app: the data is already there, and one response cannot show an order twice |

### What people see

```
[ summary card: whole schedule, same in both tabs ]
[ Add orders ]  [ Manage schedule ]
  In progress (10)   |   Done (4)
  1,450 bags left
  #2  INV-1820 · C-118 · 500 bags   [printer Printing]      v
  #3  INV-1824 · C-090 · 300 bags   [box Ready to print]    v
```

### Rules

1. An order is in **Done** when the server says `completed`, otherwise in **In progress**. In progress opens first.
2. An order cancelled **after** it was printed stays completed. One cancelled before printing does not count, and stays in In progress until a manager removes it.
3. An archived (deleted) order is not completed, as today. It is never carried over, and the roll-over warning says so.
4. Position numbers do not change when an order is completed. Removing an order still closes the gap, as today.
5. Manage tools work on In progress only.
6. Totals and percentages always cover the whole schedule.
7. Closed schedules get the same tabs from their frozen values. Their first tab reads «غير منفذة», because nothing is in progress in a closed schedule.

### Not included

- No new order status, permission, table or migration. No change to stock, accounts or settlements.
- «بانتظار الاستكمال» is dropped (owner, 2026-12-23). «استلام جزئي» stays the badge it is today.
- Order lists, the order page, filters, the home board, the "add orders" page and the customer app keep their current colours.

### Calls made here, open to correction

- Rule 2, and the closed-schedule tab name in rule 7.
- Whole percentages show without a decimal: `67%`, not `67.0%`. Others show one: `28.6%`.
- Light mode uses an almost white fill with a coloured border. With a stronger tint, the requested cyan, red and yellow fall below the 4.5:1 contrast needed for small text.
- Statuses missing from the owner's table (design, shortage and so on) use the home board's colour and icon.

---

## Global Constraints

- **Never commit, branch or stage.** The owner commits. Finish by listing changed files and suggested messages.
- **Never run the app or touch a device, simulator or emulator** (`frontend/RULES.md`). Tests and `flutter analyze` only.
- Code comments are in English. User-facing text is in Arabic, exactly as written in this plan.
- PHPUnit, from `backend/`, in the foreground, one run at a time: `php -d memory_limit=1G vendor/bin/phpunit <path>`. Never run `php artisan migrate`.
- Flutter is at `C:\Users\ONYX\dev\flutter\bin` (`flutter.bat`, `dart.bat`), run from `frontend/`.
- After a Freezed change, run the full `dart.bat run build_runner build`. **Never use `--build-filter`**: it deletes other generated files. Then check `git status --short` for unexpected ` D` lines.
- Format only the files you touched: `dart.bat format -l 100 <files>`, and `vendor/bin/pint <files>`.
- Colours are used exactly as given. A status is never shown by colour alone.

## Review Focus

1. **An archived order that was "Ready to print":** today the app counts it as carried while the server leaves it behind. The warning must name it (Tasks 1, 3, 7).
2. **An order finishing while the list is open:** it moves to Done on the live signal, and the reader stays on their tab (Task 5).
3. **Dragging with gaps (2, 3, 5):** the right order moves and printed ones keep their places (Task 6).
4. **A long status name on a narrow phone:** «راجع لدى شركة التوصيل» with an icon must not overflow (Task 4).
5. **New app with the old server, or the old app with the new server:** neither may fail to read the schedule (Tasks 2, 3).

---

### Task 1: Server — printed stays printed, and archived is reported

**Files:**
- Modify: `backend/app/Domain/PrintSchedule/Support/PrintCompletion.php`
- Modify: `backend/app/Domain/PrintSchedule/Models/PrintScheduleEntry.php` (`isCompleted()`)
- Modify: `backend/app/Application/Api/V1/Resources/PrintScheduleEntryResource.php`
- Test: `backend/tests/Feature/PrintSchedule/PrintScheduleFiguresTest.php`, `PrintScheduleManageTest.php`, `PrintScheduleCloseTest.php`

**Interfaces:**
- Produces: `PrintCompletion::isPrinted(Order $order): bool`, and the entry JSON key `archived` (bool).

- [ ] **Step 1: Write the failing tests in `PrintScheduleFiguresTest`**

```php
public function test_an_order_cancelled_after_printing_stays_completed(): void
{
    $schedule = PrintSchedule::factory()->create();
    $order = $this->orderWith(OrderStatus::Cancelled, [['200']]);
    $order->forceFill(['ready_at' => now()])->save();
    $this->entryFor($schedule, $order, 1);

    $figures = $this->figures();

    $this->assertSame(1, $figures['orders_completed']);
    $this->assertSame('200.000', $figures['bags_printed']);
}

public function test_an_order_cancelled_before_printing_is_not_completed(): void
{
    $schedule = PrintSchedule::factory()->create();
    $order = $this->orderWith(OrderStatus::Cancelled, [['200']]);
    $order->forceFill(['ready_at' => null])->save();
    $this->entryFor($schedule, $order, 1);

    $this->assertSame(0, $this->figures()['orders_completed']);
}
```

In `test_an_archived_order_still_loads_and_is_not_completed`, also assert that `data.entries.0.archived` is `true`.

- [ ] **Step 2: Add two more failing tests**
  - `PrintScheduleManageTest::test_an_order_cancelled_after_printing_cannot_be_removed`: copy `test_a_completed_entry_cannot_be_removed`, with entry 0 `Cancelled` and its `ready_at` set. Same 422 and message.
  - `PrintScheduleCloseTest::test_an_order_cancelled_after_printing_is_frozen_as_completed`: close a schedule holding one such order. Assert `data.figures.orders_completed` is 1 and `data.entries.0.completed` is `true`.

- [ ] **Step 3: Run them**

Run: `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/PrintSchedule`
Expected: the cancelled-after-printing tests and the `archived` assertion FAIL. The cancelled-before-printing test already passes, as a guard.

- [ ] **Step 4: Implement**
  - `PrintCompletion::isPrinted(Order $order): bool` is true when the order is not trashed and either `countsAsPrinted($order->status)`, or the status is `Cancelled` and `ready_at` is not null. The comment says why `ready_at` is safe to read: undoing "Ready" restores its earlier value.
  - `countsAsPrinted()` does not change. `PrintScheduleEntry::isCompleted()` calls `isPrinted()` for its live answer.
  - The resource adds `'archived' => $order?->trashed() ?? false` after `completed`.

- [ ] **Step 5: Run the folder again.** Expected: PASS.

### Task 2: Server — percentages with one decimal

**Files:**
- Modify: `backend/app/Domain/PrintSchedule/Support/PrintScheduleFigures.php`
- Test: `backend/tests/Feature/PrintSchedule/PrintScheduleFiguresTest.php`

**Interfaces:**
- Produces: `ordersPercent(): float` and `bagsPercent(): float`. The JSON keys `orders_percent` and `bags_percent` stay **numbers**, never strings: installed apps read a number and drop the decimal safely.

- [ ] **Step 1: Write the failing tests**

```php
public function test_percentages_carry_one_decimal(): void
{
    $schedule = PrintSchedule::factory()->create();
    foreach (['1000', '1000', '500', '450'] as $i => $bags) {
        $this->entryFor($schedule, $this->orderWith(OrderStatus::Ready, [[$bags]]), $i + 1);
    }
    foreach (range(5, 14) as $position) {
        $this->entryFor($schedule, $this->orderWith(OrderStatus::Printing, [['145']]), $position);
    }

    $figures = $this->figures();

    $this->assertSame('4400.000', $figures['bags_total']);
    $this->assertSame('1450.000', $figures['bags_remaining']);
    $this->assertSame(28.6, $figures['orders_percent']);
    $this->assertEquals(67, $figures['bags_percent']);
}

public function test_unfinished_work_never_reads_as_100_percent(): void
{
    $schedule = PrintSchedule::factory()->create();
    $this->entryFor($schedule, $this->orderWith(OrderStatus::Ready, [['99999']]), 1);
    $this->entryFor($schedule, $this->orderWith(OrderStatus::Printing, [['1']]), 2);

    $this->assertSame(99.9, $this->figures()['bags_percent']);
}
```

- [ ] **Step 2: Run the file.** Expected: both FAIL (28 and 99).

- [ ] **Step 3: Implement** one private helper used by both methods: `percent(string $done, string $total): float`. It uses bcmath and rounds half up to a tenth. It returns `0.0` when the total is 0 or less, and is capped at `99.9` while `$done` is less than `$total`. Update the class comment, which says "floored integers".

- [ ] **Step 4: Run `tests/Feature/PrintSchedule`.** Expected: PASS, including the existing `80`, `40` and `100` assertions, because PHP sends `80.0` as `80`.

### Task 3: App — read the new values and split the entries

**Files:**
- Modify: `frontend/lib/features/print_schedule/models/print_schedule.dart` (and its generated files)
- Modify: `print_schedule_summary_card.dart`, `print_schedule_home_card.dart`, `past_print_schedules_page.dart` in the same feature
- Test: `print_schedule_model_test.dart`, `print_schedule_page_test.dart`, `past_print_schedules_page_test.dart` in `frontend/test/features/print_schedule/`

**Interfaces:**
- Produces:

```dart
enum PrintScheduleTab { inProgress, done }

// PrintScheduleEntry
@Default(false) bool archived

// PrintScheduleFigures: ordersPercent and bagsPercent become double
String get kilosRemaining // subtractDecimals(kilosTotal, kilosPrinted)

// PrintSchedule
List<PrintScheduleEntry> entriesOf(PrintScheduleTab tab) // keeps the saved order
List<PrintScheduleEntry> get leftBehindEntries           // replaces leftBehindCount

// top level in the same file
String percentLabel(double value) // 28.6 -> '28.6%', 67.0 -> '67%'
```

- [ ] **Step 1: Write the failing model tests**
  - `entriesOf` with completed positions 1 and 4 out of 5: In progress gives positions `[2, 3, 5]` and Done gives `[1, 4]`. No id is in both.
  - An archived `readyToPrint` entry is in `leftBehindEntries` and not in `carriedCount`.
  - JSON with `orders_percent: 28.6` reads as `28.6`. JSON with `orders_percent: 28` and no `archived` key reads as `28.0` and `false` (the old server).
  - `percentLabel(28.6)` is `'28.6%'`, `percentLabel(67)` is `'67%'`, `percentLabel(0)` is `'0%'`.

- [ ] **Step 2: Run** `flutter.bat test test/features/print_schedule/print_schedule_model_test.dart`. Expected: FAIL to compile.

- [ ] **Step 3: Implement**, then run the full `build_runner build`. `_onPressRoad` also requires `!archived`. `PrintScheduleFigureBar.percent` becomes `double`, and the three widgets print through `percentLabel`. Callers of `leftBehindCount` use `leftBehindEntries.length` until Task 7.

- [ ] **Step 4: Add widget assertions:** `28.6` shows as `الطلبات 28.6%` on the schedule page and in the past schedules row. Test helpers that take an `int` percentage now take a `double`.

- [ ] **Step 5: Run** `flutter.bat test test/features/print_schedule`. Expected: PASS.

### Task 4: App — status colours inside the schedule only

**Files:**
- Create: `frontend/lib/features/print_schedule/presentation/widgets/print_schedule_status_palette.dart`
- Modify: `frontend/lib/features/orders/presentation/widgets/order_status_chip.dart`, `order_card.dart`
- Modify: `frontend/lib/features/print_schedule/presentation/widgets/print_schedule_entry_tile.dart`
- Test: create `frontend/test/features/print_schedule/print_schedule_status_palette_test.dart`; modify `print_schedule_page_test.dart`

**Interfaces:**
- Consumes: `BoardPalette.status(String wire, Brightness brightness)` from the home feature.
- Produces:

```dart
// order_status_chip.dart
@immutable
class OrderStatusLook {
  const OrderStatusLook({
    required this.background,
    required this.foreground,
    required this.border,
    required this.icon,
  });
  final Color background, foreground, border;
  final IconData icon;
}
// OrderStatusChip gains: final OrderStatusLook? look;
// OrderCard gains:       final OrderStatusLook? statusLook;

// print_schedule_status_palette.dart
abstract final class PrintScheduleStatusPalette {
  static OrderStatusLook of(OrderStatus status, ColorScheme scheme);
}
```

- [ ] **Step 1: Write the failing palette tests.** For each row, check the foreground in both brightnesses, and the icon:

| Status | Dark | Light | Lucide icon |
|---|---|---|---|
| `readyToPrint` | `22D3EE` | `087E96` | `packageCheck` |
| `printing` | `548BFA` | `1D4ED8` | `printer` |
| `ready` | `4ADE80` | `15803D` | `circleCheck` |
| `officePickup` | `C084FC` | `9333EA` | `store` |
| `outForDelivery` | `FB923C` | `C2410C` | `truck` |
| `returnedCourier` | `F97316` | `C2410C` | `undo2` |
| `returnedCarrier` | `FDA4AF` | `BE4055` | `truck` |
| `returnedOffice` | `A78BFA` | `6D28D9` | `warehouse` |
| `resend` | `D9E86B` | `657900` | `send` |
| `delivered` | `4ADE80` | `15803D` | `packageCheck` |
| `settled` | `93C5FD` | `1D4ED8` | `badgeCheck` |
| `cancelled` | `F87171` | `DC2626` | `circleX` |

Also test, over every `OrderStatus` value in both brightnesses, that the contrast of foreground on background is at least 4.5 (use `Color.computeLuminance()`), and that `designing` equals the home board's colour and icon.

- [ ] **Step 2: Run the new test.** Expected: FAIL to compile.

- [ ] **Step 3: Implement the palette.** It holds only the four statuses that differ from the home board (`officePickup`, `outForDelivery`, `returnedCourier`, `returnedOffice`) and takes the rest from `BoardPalette`. The background is the colour over `scheme.surfaceContainerLowest`, at alpha `0.02` in light and `0.16` in dark. The border is the colour at alpha `0.45`. The comment says this look is for the print schedule only, by the owner's decision.

- [ ] **Step 4: Write the failing widget tests in `print_schedule_page_test.dart`**
  - A folded `printing` row shows `LucideIcons.printer` in the palette's colour.
  - After unfolding it, the `OrderCard` status band has the same colour and icon.
  - An `OrderCard` built without `statusLook` has a chip whose `look` is null.
  - On a 320×700 screen, a Done row with `returnedCarrier` gives `tester.takeException()` equal to null.

- [ ] **Step 5: Implement the widgets.** With a `look`, the chip uses its colours, border and icon in every shape. Without one, it paints as today. `OrderCard` passes `statusLook` to its band. The tile passes the look to both, sets `showIcon: true`, and limits the chip to `150.w`. The chip's icon row wraps its label in a `Flexible` with `maxLines: 2`.

- [ ] **Step 6: Run** `flutter.bat test test/features/print_schedule test/features/orders test/features/home`. Expected: PASS, with **no existing order or home test edited**. That is the proof that other screens did not change.

### Task 5: App — the two tabs

**Files:**
- Create: `frontend/lib/features/print_schedule/presentation/widgets/print_schedule_tabs.dart`
- Modify: `print_schedule_state.dart`, `print_schedule_cubit.dart`, `print_schedule_page.dart`
- Test: `print_schedule_cubit_test.dart`, `print_schedule_page_test.dart`

**Interfaces:**
- Consumes: `PrintScheduleTab`, `entriesOf`, `kilosRemaining` (Task 3).
- Produces: `PrintScheduleLoaded.tab` (default `inProgress`), `void PrintScheduleCubit.selectTab(PrintScheduleTab tab)`, and `PrintScheduleTabs({required PrintSchedule schedule, required PrintScheduleTab selected, required ValueChanged<PrintScheduleTab> onSelected})`.

- [ ] **Step 1: Write the failing cubit tests**
  - `load` opens on `inProgress`.
  - `selectTab(done)` changes the tab and sends nothing.
  - With `done` selected, a live signal brings a schedule in which entry 2 is now completed: the tab is still `done` and `entriesOf(done)` contains entry 2.
  - After `rollOver()`, the tab is `inProgress`.

- [ ] **Step 2: Write the failing page tests**

| Case | Expected |
|---|---|
| Active, entries 1 and 4 of 5 completed | `جاري التنفيذ (3)` and `تم التنفيذ (2)`; rows `#2`, `#3`, `#5` only |
| Tap Done | rows `#1` and `#4` only; the summary card text is unchanged |
| Live signal completes entry 2 | the counts become `(2)` and `(3)`, and `#2` leaves the list |
| Undo: the next read has entry 1 not completed | `#1` is back, first, in In progress |
| Bags line | In progress `1,200 كيس متبقٍ`; Done `800 كيس مطبوع` |
| Kilos, 15 total and 5 printed | In progress adds ` · 10 كغ`; Done adds ` · 5 كغ`; nothing is added at zero |
| In progress empty, Done not empty | `تم تنفيذ جميع طلبات الجدول.` |
| Done empty | `لا توجد طلبات منفذة حتى الآن.` |
| No entries at all | `لا توجد طلبات في الجدول.` in In progress |
| Closed schedule | the first tab reads `غير منفذة (n)`, and the rows follow the frozen `completed` |

- [ ] **Step 3: Run both files.** Expected: FAIL.

- [ ] **Step 4: Implement.** `PrintScheduleTabs` draws `AppTabBar` with its own `TabController`, following `_BoardTabs` in `status_board.dart`, and the bags line under it. The counts are the lengths of `entriesOf`, so they always match the list. The page places it after the admin bar and lists `entriesOf(state.tab)`. Run the full `build_runner build` for the state.

- [ ] **Step 5: Update older page tests** that expected completed and unfinished rows together: they select Done first. Run `flutter.bat test test/features/print_schedule`. Expected: PASS.

### Task 6: App — manage mode on unfinished orders only

**Files:**
- Modify: `print_schedule_cubit.dart`, `print_schedule_page.dart`
- Test: `print_schedule_cubit_test.dart`, `print_schedule_page_test.dart`

**Interfaces:**
- Changes: in `move(int fromIndex, int toIndex)`, both indices now count **within the In progress list**. The request still sends every entry id.

- [ ] **Step 1: Change the cubit tests**
  - In `move among incomplete keeps completed indices` (`[A✓, B, C, D✓, E]`), the call becomes `cubit.move(2, 0)`. The ids sent stay `[1, 5, 2, 4, 3]`. Add: In progress now reads ids `[5, 2, 3]` at positions `[2, 3, 5]`.
  - Replace `moving a completed entry does nothing` with `an index outside the in-progress list does nothing`: 3 entries, 1 completed, `move(0, 2)` returns null and sends nothing.
  - Add: `toggleManaging()` from Done selects In progress and turns manage mode on. `selectTab(done)` turns it off.

- [ ] **Step 2: Change the page tests.** In manage mode the list has only unfinished rows, each with a handle and a remove button. Tapping Done shows no `ReorderableListView`, `drag-handle-*` or `remove-entry-*`.

- [ ] **Step 3: Run both files.** Expected: FAIL.

- [ ] **Step 4: Implement.** `move` reorders the unfinished list and pours it back into the unfinished places, as its current code does. The reorderable list is built from `entriesOf(inProgress)`. "Add orders" stays visible in both tabs.

- [ ] **Step 5: Run** `flutter.bat test test/features/print_schedule`. Expected: PASS.

### Task 7: App — the roll-over warning names what stays behind

**Files:**
- Modify: `print_schedule_dialogs.dart`, `print_schedule_page.dart`, `print_schedule_pick_page.dart`, `print_schedule_pick_cubit.dart`
- Test: `print_schedule_page_test.dart`, `print_schedule_pick_page_test.dart`, `print_schedule_pick_cubit_test.dart`

**Interfaces:**
- Consumes: `PrintSchedule.carriedCount`, `leftBehindEntries`, `PrintScheduleEntry.archived` (Task 3).
- Produces: `confirmRollOver(BuildContext context, {required int carried, required List<PrintScheduleEntry> leftBehind})`. `PickSelection.leftBehindCount` becomes `leftBehind`, and both of its values are read from `active`, removing the second copy of the rule.

- [ ] **Step 1: Write the failing tests.** On both pages, with one `designing` order and one archived `readyToPrint` order left behind, the dialog contains these lines. The first line is the existing sentence with a colon in place of its full stop:

```
2 طلبية خرجت من مسار الطباعة لن تُرحّل:
INV-2 — قيد التصميم
INV-3 — محذوفة
```

With nothing left behind, neither the sentence nor any order code appears. Seven left behind lists all seven, because the dialog body already scrolls.

- [ ] **Step 2: Run both page tests.** Expected: FAIL.

- [ ] **Step 3: Implement.** A line is `orderCode` (or `#orderId` when it is null), then ` — `, then `محذوفة` when archived, otherwise `status.label`. A null status reads `غير معروفة`.

- [ ] **Step 4: Run** `flutter.bat test test/features/print_schedule`. Expected: PASS.

### Task 8: Documents and final checks

**Files:**
- Modify: `Docs/print-schedule/PRINT-SCHEDULE-DESIGN.md`, `Docs/openapi.json`

- [ ] **Step 1: Update the design document.** Its status line says "not built", but it is built. Section 5.2 gains the cancelled-after-printing rule, 5.4 the one-decimal rule, and 7.4 and 9.2 the tabs. Link this file.

- [ ] **Step 2: Refresh the API file.** Run `php artisan scramble:analyze`, then `composer spec`. In `git diff Docs/openapi.json`, keep only the print-schedule changes.

- [ ] **Step 3: Run the server checks.** `phpunit tests/Feature/PrintSchedule`, then `vendor/bin/pint --test` on the touched files. Expected: all pass.

- [ ] **Step 4: Run the app checks.** `flutter.bat analyze` (expected "No issues found!"), then `flutter.bat test`. Report any failure that already existed separately, with its output.

- [ ] **Step 5: Hand over.** List the changed files and suggest these messages:

```
feat(print-schedule): keep cancelled printed orders in the progress
feat(print-schedule): split the schedule into in-progress and done tabs
```

- [ ] **Step 6: Give the owner this phone checklist** (light and dark):
  1. The schedule opens on In progress, and the counts match the lists.
  2. Move an order to "Ready": it goes to Done by itself. Undo it: it returns to its place.
  3. "Ready to print" and "Printing" are easy to tell apart, folded and open.
  4. Drag and remove work in In progress and do not appear in Done.
  5. Roll over with one order sent back to design: the warning names it.
  6. The normal order list and home board look the same as before.

**Release order:** server first, then the app. Each also works with the older version of the other.
