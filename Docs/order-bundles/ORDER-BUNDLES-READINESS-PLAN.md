# Order Bundles Readiness Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Show how ready a bundle is on every order card, make the bundles list searchable and filterable by it, and shorten the bundle page.

**Architecture:** The server derives one readiness answer per bundle from its orders' statuses at each read and sends it with every bundle and with every order's `bundle`. The staff app maps that answer to a label and a colour in one place. Nothing is stored and there is no migration.

**Tech Stack:** Laravel 13 / PHP 8.3 / PostgreSQL / PHPUnit (`backend/`); Flutter, Cubit, Freezed, Dio, GoRouter, bloc_test + mocktail (`frontend/`).

**Spec:** [ORDER-BUNDLES-READINESS-DESIGN.md](ORDER-BUNDLES-READINESS-DESIGN.md). Read it first.

## Global Constraints

- **No commits, no branches, no `git add`.** The owner commits. Every task ends with its changes left in the working tree.
- Code comments in **English only**. User-facing strings in **Arabic**, exactly as written here.
- Nothing may change order statuses, money, stock, shipments, the Nawris integration or permissions. API changes only add: `orders_count`, `status_counts` and `has_open_orders` keep their meaning.
- Backend: follow `backend/RULES.md`. No `try`/`catch` in `app/`. The `Order` context may not import `Carrier` in new code.
- Backend tests: from `backend/`, `php -d memory_limit=1G vendor/bin/phpunit <path>`, foreground, one run at a time. **Never run `php artisan migrate`.** Then `./vendor/bin/pint <changed files>`.
- Frontend: follow `frontend/RULES.md`. **Never run the app or touch a device or emulator.** Money stays a `String`.
- Frontend tools are not on PATH: `C:/Users/ONYX/dev/flutter/bin/flutter.bat` and `dart.bat`, run from `frontend/`. Format changed files only: `dart.bat format -l 100 <files>`.
- After a Freezed or JSON change: `dart.bat run build_runner build` with **no** `--build-filter`, then `git status --short frontend | grep "^ D"` must print nothing. Restore any deleted generated file with `git checkout -- <path>`.
- Colours, dark text/fill then light text/fill: grey `#94A3B8`/`#293337`, `#475569`/`#E2E8F0`; yellow `#FACC15`/`#39351C`, `#856600`/`#FEF3C7`; green `#4ADE80`/`#18392A`, `#15803D`/`#DCFCE7`; blue `#93C5FD`/`#25364B`, `#1D4ED8`/`#DBEAFE`.

## Review Focus

1. **A cancelled order beside delivered ones.** The bundle is complete and leaves «المفتوحة», rather than waiting forever for the cancelled order. Task 2 and Task 3.
2. **One number, two bundles.** Typing `7` when bundle G7 exists and order 7 sits in another bundle shows both, each once. Task 3.
3. **A moved order that leaves the filtered list.** On «جاهزة», marking an order delivered drops its row and still updates the tags of the rest of its bundle. Task 5.
4. **Folding an order while another action is running.** The fold survives when the server's answer arrives. Task 8.
5. **App and server versions apart.** No `readiness`, or a state this app does not know, gives a grey tag and no crash. Task 4.

## File Structure

| File | Responsibility |
|---|---|
| **Backend, `app/Domain/Order/`** | |
| `Enums/OrderStatus.php` (modify) | the three questions asked of a status |
| `Enums/OrderBundleState.php` (create) | the six states |
| `Support/OrderBundleReadiness.php` (create) | counts to state, and the JSON shape |
| `Support/OrderBundleTotals.php` (modify) | uses `countsInBundle()` |
| `Models/OrderBundle.php` (modify) | the shared conditional counts |
| `Enums/OrderBundleListState.php` (create), `Queries/OrderBundleFilters.php`, `Queries/OrderBundleListQuery.php` (modify) | list filter and search |
| **Staff app, `lib/`** | |
| `core/theme/app_tones.dart` (modify) | the four tones |
| `features/order_bundles/models/bundle_readiness.dart` (create) | readiness model and label |
| `features/order_bundles/presentation/widgets/bundle_readiness_pill.dart` (create) | state to tone, and the pill |
| `features/order_bundles/presentation/widgets/bundle_chip.dart` (modify) | the tag |
| `core/pagination/paged_cubit.dart` (modify), `features/orders/presentation/viewmodel/bundle_tag_sync.dart` (create) | tags kept in step |
| `features/order_bundles/models/bundle_hand_back.dart` (create) | what the bundle page leaves behind |
| `features/order_bundles/models/bundle_filter.dart`, `presentation/widgets/bundle_row.dart` (create) | list page parts |
| `features/order_bundles/models/ship_together.dart` (modify), `presentation/widgets/ship_blocks_view.dart` (create) | why it cannot ship |
| `features/order_bundles/presentation/widgets/bundle_header.dart`, `bundle_order_tile.dart` (create) | bundle page parts |

---

## Backend

### Task 1: The readiness rule

**Files:**
- Create: `backend/app/Domain/Order/Enums/OrderBundleState.php`, `backend/app/Domain/Order/Support/OrderBundleReadiness.php`
- Modify: `backend/app/Domain/Order/Enums/OrderStatus.php`, `backend/app/Domain/Order/Support/OrderBundleTotals.php`
- Test: `backend/tests/Feature/Orders/OrderBundleReadinessTest.php`

**Interfaces — Produces:**
- `OrderStatus::countsInBundle(): bool`, `hasFinishedProduction(): bool`, `isHandedOver(): bool`. Each is a `match` naming every case, **with no `default`**.
- `OrderStatus::valuesWhere(callable $test): array` (static, `list<string>`): the values of the cases for which `$test(OrderStatus)` is true.
- `enum OrderBundleState: string`: `Empty='empty'`, `AllCancelled='all_cancelled'`, `NotReady='not_ready'`, `PartiallyReady='partially_ready'`, `Ready='ready'`, `Delivered='delivered'`.
- `final readonly class OrderBundleReadiness` with `static fromCounts(int $orders, int $active, int $ready, int $delivered): self`, `static of(iterable $orders): self`, public `OrderBundleState $state`, and `toArray(): array{state: string, ready_count: int, active_count: int, delivered_count: int}`.

- [ ] **Step 1: Write the failing tests**

```php
#[DataProvider('states')]
public function test_the_counts_give_the_state(int $orders, int $active, int $ready, int $delivered, OrderBundleState $expected): void
{
    $this->assertSame($expected, OrderBundleReadiness::fromCounts($orders, $active, $ready, $delivered)->state);
}

public static function states(): array
{
    return [
        'no orders' => [0, 0, 0, 0, OrderBundleState::Empty],
        'all cancelled' => [2, 0, 0, 0, OrderBundleState::AllCancelled],
        'none ready' => [3, 3, 0, 0, OrderBundleState::NotReady],
        'some ready' => [3, 3, 2, 0, OrderBundleState::PartiallyReady],
        'some delivered, one still in production' => [3, 3, 2, 2, OrderBundleState::PartiallyReady],
        'all ready' => [3, 3, 3, 0, OrderBundleState::Ready],
        'all ready, some delivered' => [3, 3, 3, 2, OrderBundleState::Ready],
        'all delivered' => [3, 3, 3, 3, OrderBundleState::Delivered],
        'delivered beside a cancelled one' => [3, 2, 2, 2, OrderBundleState::Delivered],
    ];
}

public function test_every_status_answers_the_three_questions(): void
{
    $this->assertEqualsCanonicalizing(
        ['cancelled', 'request_rejected'],
        OrderStatus::valuesWhere(fn (OrderStatus $s) => ! $s->countsInBundle()),
    );
    $this->assertEqualsCanonicalizing(
        ['ready', 'office_pickup', 'out_for_delivery', 'returned_courier', 'returned_carrier',
            'returned_office', 'resend', 'delivered', 'settled'],
        OrderStatus::valuesWhere(fn (OrderStatus $s) => $s->hasFinishedProduction()),
    );
    $this->assertEqualsCanonicalizing(
        ['delivered', 'settled'],
        OrderStatus::valuesWhere(fn (OrderStatus $s) => $s->isHandedOver()),
    );
}

public function test_it_is_read_from_orders(): void
{
    $orders = array_map(
        fn (OrderStatus $status) => (new Order)->forceFill(['status' => $status]),
        [OrderStatus::Ready, OrderStatus::ReturnedCarrier, OrderStatus::Manufacturing, OrderStatus::Cancelled],
    );

    $this->assertSame(
        ['state' => 'partially_ready', 'ready_count' => 2, 'active_count' => 3, 'delivered_count' => 0],
        OrderBundleReadiness::of($orders)->toArray(),
    );
}
```

- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Orders/OrderBundleReadinessTest.php`. Expected: FAIL, `OrderBundleReadiness` not found.
- [ ] **Step 3: Implement** the interfaces above. In `OrderBundleTotals::of()`, replace the two-status comparison with `! $order->status->countsInBundle()`.
- [ ] **Step 4: Run** the new test, `OrderStatusTest.php` and `OrderBundleReadTest.php` (all in `tests/Feature/Orders/`). Expected: PASS.

### Task 2: Readiness in the API

**Files:**
- Modify: `backend/app/Domain/Order/Models/OrderBundle.php`, `backend/app/Domain/Order/Queries/OrderListQuery.php` (`relations()`), `backend/app/Domain/Order/OrderService.php` (`loadForDisplay()`), `backend/app/Application/Api/V1/Resources/OrderResource.php`, `backend/app/Application/Api/V1/Resources/OrderBundleResource.php`
- Test: `backend/tests/Feature/Orders/OrderBundleReadinessTest.php`

**Interfaces:**
- Consumes: Task 1.
- Produces: `OrderBundle::figureCounts(): array` (static), the argument for `withCount()`: `orders`, `orders as active_orders_count`, `orders as ready_orders_count`, `orders as delivered_orders_count`, each filtered with `whereIn('status', OrderStatus::valuesWhere(…))`. JSON key `readiness` on `OrderBundleResource` (present whenever `totals` is) and inside `OrderResource`'s `bundle`.

- [ ] **Step 1: Write the failing tests.** Reuse `as()`, `reader()` and `orderIn()` as written in `OrderBundleReadTest`.

```php
public function test_a_bundle_and_its_orders_say_the_same_readiness(): void
{
    $bundle = OrderBundle::factory()->create();
    $order = $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Ready);
    $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Printing);
    $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Cancelled);
    $expected = ['state' => 'partially_ready', 'ready_count' => 1, 'active_count' => 2, 'delivered_count' => 0];
    $reader = $this->reader();

    $this->getJson('/api/v1/order-bundles', $reader)->assertJsonPath('data.0.readiness', $expected);
    $this->getJson('/api/v1/order-bundles/'.$bundle->id, $reader)
        ->assertJsonPath('data.readiness', $expected)
        ->assertJsonPath('data.orders.0.bundle.readiness', $expected)
        ->assertJsonPath('data.orders_count', 3);
    $this->getJson('/api/v1/orders/'.$order->id, $reader)->assertJsonPath('data.bundle.readiness', $expected);
    $this->getJson('/api/v1/orders?bundle_id='.$bundle->id, $reader)->assertJsonPath('data.0.bundle.readiness', $expected);
}

public function test_it_follows_an_order_out_of_the_bundle(): void
{
    $bundle = OrderBundle::factory()->create();
    $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Ready);
    $printing = $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Printing);

    $this->deleteJson('/api/v1/order-bundles/'.$bundle->id.'/orders/'.$printing->id, [], $this->as([PermissionName::ViewOrders, PermissionName::ManageOrders]))
        ->assertOk()->assertJsonPath('data.readiness.state', 'ready');
}
```

  Also add, each asserting `data.readiness.state` from `GET /order-bundles/{id}`:
  - `test_attaching_an_unready_order_makes_a_ready_bundle_partial`: two `Ready` orders, attach a `Printing` one through `POST …/attach`; `partially_ready`, `active_count` 3.
  - `test_a_deleted_order_is_not_counted`: one `Ready`, one soft-deleted `Printing`; `ready`, `active_count` 1.
  - `test_undoing_an_order_takes_readiness_back`: arrange an order at `Ready` and undo it through `POST /orders/{order}/undo-status`, the way `OrderStatusUndoTest` does for that move; `ready` before, `not_ready` after.
  - `test_an_empty_bundle_is_neither_ready_nor_delivered`: `empty`.
  - `test_the_orders_list_does_not_grow_queries_with_bundles`: copy the shape of `test_the_list_does_not_grow_queries_with_rows`, on `/api/v1/orders`.

- [ ] **Step 2: Run** the file. Expected: FAIL, `readiness` missing.
- [ ] **Step 3: Implement.** Both places that eager-load `bundle` call `->withCount(OrderBundle::figureCounts())`. `OrderResource` builds the object with `fromCounts()`, `OrderBundleResource` with `of($orders)`. Extend the docblocks of `OrderBundleController::index` and `show` with `readiness`.
- [ ] **Step 4: Run** `tests/Feature/Orders/OrderBundleReadinessTest.php`, `OrderBundleReadTest.php`, `OrderBundleMembershipChangeTest.php`, then `tests/Feature/PrintSchedule`. Expected: PASS.

### Task 3: Filters and search

**Files:**
- Create: `backend/app/Domain/Order/Enums/OrderBundleListState.php`
- Modify: `backend/app/Domain/Order/Queries/OrderBundleFilters.php`, `backend/app/Domain/Order/Queries/OrderBundleListQuery.php`, `backend/app/Application/Api/V1/Controllers/OrderBundleController.php` (`index()`), `Docs/openapi.json` (generated)
- Test: `backend/tests/Feature/Orders/OrderBundleListStateTest.php`, `backend/tests/Feature/Orders/OrderBundleSearchTest.php`

**Interfaces:**
- Consumes: `OrderStatus::valuesWhere()`, `OrderSearchTerm::from()` (unchanged), `AllocateOrderBundleIdentifier::PREFIX`.
- Produces: `GET /order-bundles?state=open|not_ready|ready`. `enum OrderBundleListState: string { Open='open'; NotReady='not_ready'; Ready='ready'; }`. `OrderBundleFilters::$state: ?OrderBundleListState`, read with `tryFrom`, so an unknown value is null.

- [ ] **Step 1: Write the failing filter tests.** One `setUp` fixture, a bundle per row, and a helper `codes(string $query): array` returning `data.*.code`:

| Bundle | Orders |
|---|---|
| `$notReady` | Printing |
| `$partial` | Delivered, Manufacturing |
| `$ready` | Ready, Delivered |
| `$done` | Settled, Cancelled |
| `$cancelled` | Cancelled, RequestRejected |
| `$empty` | none |

```php
$this->assertEqualsCanonicalizing([$notReady, $partial, $ready], $this->codes('?state=open'));
$this->assertEqualsCanonicalizing([$notReady, $partial], $this->codes('?state=not_ready'));
$this->assertEqualsCanonicalizing([$ready], $this->codes('?state=ready'));
$this->assertCount(6, $this->codes(''));
$this->assertCount(6, $this->codes('?state=nonsense'));
$this->assertEqualsCanonicalizing($this->codes('?state=open'), $this->codes('?has_open_orders=1'));
```

- [ ] **Step 2: Write the failing search tests**, one per line:
  - `test_a_number_finds_the_bundle_and_the_bundle_holding_that_order`: order code `= substr($bundleA->code, 1)` placed in bundle B; searching that number returns A and B, two rows.
  - `test_a_number_is_exact`: an order coded `1879`; `187` returns nothing.
  - `test_the_code_ignores_case_and_spaces`: `strtolower($code)`, `'g '.$id` and `' '.$code.' '` each return the one bundle.
  - `test_a_customer_code_finds_all_their_bundles`: customer coded `A991` with two bundles returns both.
  - `test_a_phone_prefix_and_part_of_a_name_find_their_bundles`: phone `0911111111` by `0911`; name `Eyad Fhima` by `fhi` and by `'eyad   fhima'`.
  - `test_a_name_with_a_wildcard_is_taken_literally`: `%` returns nothing.
  - `test_two_matching_orders_do_not_repeat_the_bundle`: customer name matched, three orders in the bundle; one row.
  - `test_a_deleted_order_does_not_find_its_bundle`.
  - `test_search_and_state_combine`: an order code inside a completed bundle; nothing with `state=open`, one row without it.

- [ ] **Step 3: Run** both files. Expected: FAIL.
- [ ] **Step 4: Implement.** `state` becomes `whereHas` / `whereDoesntHave('orders', …)`:
  - Open: has a counted order not handed over.
  - NotReady: has a counted order whose production is not finished.
  - Ready: Open, and has no counted order whose production is not finished.

  Search: collapse whitespace runs to one space **here**, call `OrderSearchTerm::from()`, then `match` on its kind:
  - `OrderCode`: `code = PREFIX.value` or an order with `code = value`.
  - `CustomerCode`: `code = value` or `customer.code = value`.
  - `Phone`: `customer.phone like value%`.
  - `Name`: `customer.name ilike %value%`, keeping today's `addcslashes`.

  Keep every `or` inside one grouped `where`. Add `state` to the controller's `only([...])` and to its docblock.
- [ ] **Step 5: Run** both files, `OrderBundleReadTest.php` and `OrderSearchTest.php`. Expected: PASS.
- [ ] **Step 6: Run** `php artisan scramble:analyze`, then `composer spec`. Expected: no errors, and `git diff --stat Docs/openapi.json` shows only `readiness` and `state` additions.

---

## Staff app

### Task 4: Colours, model and tag

**Files:**
- Create: `frontend/lib/features/order_bundles/models/bundle_readiness.dart`, `frontend/lib/features/order_bundles/presentation/widgets/bundle_readiness_pill.dart`
- Modify: `frontend/lib/core/theme/app_tones.dart`, `frontend/lib/features/order_bundles/models/order_bundle.dart`, `frontend/lib/features/order_bundles/presentation/widgets/bundle_chip.dart`
- Test: `frontend/test/features/order_bundles/bundle_readiness_test.dart` (create), `bundle_chip_test.dart` (modify), `frontend/test/core/theme/app_tones_test.dart` (modify)

**Interfaces — Produces:**
- `typedef TonePair = ({Color text, Color fill});` and `extension BundleTone on ColorScheme` with `bundleGrey`, `bundleYellow`, `bundleGreen`, `bundleBlue`.
- `enum BundleState { empty, allCancelled, notReady, partiallyReady, ready, delivered, unknown }` with `@JsonValue`s matching the server.
- Freezed `BundleReadiness({required BundleState state, required int readyCount, required int activeCount, required int deliveredCount})`; `state` uses `unknownEnumValue: BundleState.unknown`. Getter `String get label`.
- `BundleReadiness? readiness` on both `OrderBundle` and `OrderBundleRef`.
- `TonePair bundleTone(BundleState? state, ColorScheme scheme)`, the only place a state becomes a colour, and `BundleReadinessPill({required BundleReadiness readiness})`.

- [ ] **Step 1: Write the failing model tests**

```dart
BundleReadiness of(BundleState state, {int ready = 0, int active = 3}) =>
    BundleReadiness(state: state, readyCount: ready, activeCount: active, deliveredCount: 0);

test('each state has its words', () {
  expect(of(BundleState.notReady).label, '0/3 جاهزة');
  expect(of(BundleState.partiallyReady, ready: 2).label, '2/3 جاهزة');
  expect(of(BundleState.ready, ready: 3).label, '3/3 جاهزة');
  expect(of(BundleState.delivered, ready: 3).label, 'مكتملة التسليم');
  expect(of(BundleState.allCancelled, active: 0).label, 'كل الطلبيات ملغاة');
  expect(of(BundleState.empty, active: 0).label, 'لا توجد طلبيات');
  expect(of(BundleState.unknown, ready: 1).label, '1/3 جاهزة');
});

test('a state this app does not know, and an answer without readiness, are both read', () {
  final json = {'id': 7, 'code': 'G7', 'orders_count': 3};
  expect(OrderBundleRef.fromJson(json).readiness, isNull);
  final ref = OrderBundleRef.fromJson({
    ...json,
    'readiness': {'state': 'later', 'ready_count': 1, 'active_count': 3, 'delivered_count': 0},
  });
  expect(ref.readiness!.state, BundleState.unknown);
});
```

  In `app_tones_test.dart`, for both schemes: each of the four pairs has a contrast of at least 4.5 (`computeLuminance`), and `bundleYellow.text` in light is `Color(0xff856600)`.
- [ ] **Step 2: Write the failing tag tests** in `bundle_chip_test.dart`. The code and the label are now separate texts:
  - With `readiness` 2/3: `find.text('مجموعة G12')` and `find.text('2/3 جاهزة')` find one each, and the tag's `Material.color` is `scheme.bundleYellow.fill`. Repeat for `ready` (green), `delivered` (blue), and `notReady` and `unknown` (grey), in light and in dark.
  - Without `readiness`: `find.text('3 طلبيات')`, grey.
  - Inside `Directionality(textDirection: TextDirection.rtl)`: `tester.getCenter(find.text('مجموعة G12')).dx` is greater than the label's `dx`.
  - On a 320-wide surface with `كل الطلبيات ملغاة`: `tester.takeException()` is null.
- [ ] **Step 3: Run** `flutter.bat test test/features/order_bundles/bundle_readiness_test.dart test/features/order_bundles/bundle_chip_test.dart test/core/theme/app_tones_test.dart`. Expected: FAIL to compile.
- [ ] **Step 4: Implement**, then run build_runner. The tag is a `Row` of icon, `Text('مجموعة ${ref.code}')`, `Text('·')` and a `Flexible` label. Comment on why they are separate: in one string `G12 · 2/3` becomes a single left-to-right run.
- [ ] **Step 5: Run** the same three files, then `flutter.bat test test/features/order_bundles test/features/orders`. Expected: PASS.

### Task 5: Tags kept in step

**Files:**
- Create: `frontend/lib/features/orders/presentation/viewmodel/bundle_tag_sync.dart`, `frontend/lib/features/order_bundles/models/bundle_hand_back.dart`
- Modify: `frontend/lib/core/pagination/paged_cubit.dart`, `orders_cubit.dart` and `filtered_orders_cubit.dart` (in `frontend/lib/features/orders/presentation/viewmodel/`), `orders_page.dart`, `filtered_orders_page.dart` and `order_detail_page.dart` (in `…/presentation/views/`), `frontend/lib/features/orders/presentation/widgets/order_card.dart`, `frontend/lib/features/order_bundles/presentation/views/order_bundle_page.dart`
- Test: `frontend/test/core/pagination/paged_cubit_test.dart` (modify), `frontend/test/features/orders/bundle_tag_sync_test.dart` (create), `frontend/test/features/order_bundles/order_bundle_page_test.dart` (modify)

**Interfaces:**
- Consumes: `OrderBundleRef.readiness`.
- Produces:
  - `bool PagedCubit.patchAll(T Function(T item) change)`: maps every loaded row; a **changed** row that no longer `belongs` leaves; `total` follows; false, with nothing emitted, when no row differs.
  - `mixin BundleTagSync on PagedCubit<Order>` with `Future<void> takeBack(Order updated)` and `void takeBackBundle(int bundleId, OrderBundle? bundle)`, mixed into `OrdersCubit` and `FilteredOrdersCubit`. `OrdersCubit` overrides `patchAll` to re-read its counts when it returns true, as its `replace` does.
  - `class BundleHandBack { const BundleHandBack(this.bundle); final OrderBundle? bundle; }`, null meaning deleted.
  - `OrderCard({VoidCallback? onBundleTap})`, passed to `BundleChip.onTap`.

- [ ] **Step 1: Write the failing tests**
  - `paged_cubit_test.dart`: `patchAll` changes two of three rows in one emission; returns false and emits nothing for an identity change; drops a changed row that no longer belongs and lowers `total` by one.
  - `bundle_tag_sync_test.dart`, on a `FilteredOrdersCubit` over a mocked `OrderRepository`, with rows 1 and 2 in G7 (`1/2`) and row 3 in none:

```dart
test('a moved order brings the fresh figures to the rest of its bundle, with no request', …);
  // takeBack(order 2 with ref 2/2): rows 1 and 2 both carry 2/2, row 3 unchanged, getOrders called once in all.
test('a moved order that leaves the filter still updates the others', …);
  // filter statuses ['ready'], takeBack(order 2 delivered, ref 2/2): row 2 gone, row 1 carries the new ref.
test('an order that left its bundle makes the list read again', …);
  // takeBack(order 2 with bundle null): getOrders called twice.
test('a bundle whose order count changed makes the list read again', …);
  // same id, ordersCount 3 where the row said 2: getOrders called twice.
test('an order that joined a bundle from none is patched in place', …);
  // takeBack(order 3 with G7 ref): no second request.
test('back from the bundle page the rows follow it', …);
  // takeBackBundle(7, bundle holding only order 1, ref 1/1): row 1 is that order, row 2 has bundle null.
test('a deleted bundle takes its tags with it', …);
  // takeBackBundle(7, null): rows 1 and 2 have bundle null.
```

  - `order_bundle_page_test.dart`: opened with `pushForResult<BundleHandBack>`, leaving after a load answers the loaded bundle; after a confirmed delete it answers `BundleHandBack(null)`; leaving before anything loaded answers null.
- [ ] **Step 2: Run** the three files. Expected: FAIL to compile.
- [ ] **Step 3: Implement.** `takeBack` reads the row's old `bundle` first, then does one `patchAll`: the row itself becomes `updated`, and every row with the same non-null bundle id takes `updated.bundle`. It then calls `refresh()` only if the old bundle was non-null and its id or `ordersCount` differs from the new one. `takeBackBundle` does one `patchAll`: a row found in `bundle.orders` becomes that order, and any other row tagged `bundleId` loses its tag.
- [ ] **Step 4: Wire it.** Both order pages call `takeBack` where they called `replace`, and pass `onBundleTap`, which opens the bundle with `pushForResult<BundleHandBack>` and then calls `takeBackBundle`. The archive page keeps `replace`. The bundle page hands back through its own `BlocListener`, on every loaded bundle and on `OrderBundleDeleted`. `OrderDetailPage._openBundle` calls `context.handBack(order)` after its re-read.
- [ ] **Step 5: Run** `flutter.bat test test/core/pagination test/features/orders test/features/order_bundles`. Expected: PASS.

### Task 6: The bundles list

**Files:**
- Create: `frontend/lib/features/order_bundles/models/bundle_filter.dart`, `frontend/lib/features/order_bundles/presentation/widgets/bundle_row.dart`
- Modify: `frontend/lib/core/widgets/paged_list_view.dart`, `frontend/lib/features/order_bundles/repositories/order_bundle_repository.dart` and `order_bundle_repository_impl.dart`, `frontend/lib/features/order_bundles/usecases/order_bundles.dart`, `frontend/lib/features/order_bundles/presentation/viewmodel/order_bundles_cubit.dart`, `frontend/lib/features/order_bundles/presentation/views/order_bundles_page.dart`
- Test: `order_bundles_cubit_test.dart`, `order_bundles_page_test.dart`, `order_bundle_wire_test.dart` (modify, in `frontend/test/features/order_bundles/`)

**Interfaces:**
- Consumes: `BundleReadiness.label`, `bundleTone()`.
- Produces:
  - `enum BundleFilter { open('open', 'المفتوحة'), notReady('not_ready', 'غير جاهزة'), ready('ready', 'جاهزة'), all(null, 'الكل') }` with `String? wire` and `String label`.
  - `getBundles(…, String? state)` on the repository and use case, sent as `state` only when non-null. `hasOpenOrders` stays for the pickers.
  - `OrderBundlesCubit.filter` (starts at `open`) and `Future<void> showFilter(BundleFilter filter)`, which does nothing for the filter already on. `openOnly` and `toggleOpenOnly` are removed.
  - `PagedListView({Widget? emptyAction})`, drawn under the empty message in both layouts.
  - `BundleRow({required OrderBundle bundle, required VoidCallback onTap})`.

- [ ] **Step 1: Write the failing tests**
  - Cubit: the first load asks for `state: 'open'`; `showFilter(all)` asks for `state: null`, page 1, keeping the search term; `showFilter` with the current filter sends nothing. Replace the `toggleOpenOnly` group.
  - Wire: `state` is in the query for `ready` and absent for null.
  - Page: four chips in order with «المفتوحة» selected; a row shows `G2`, `2/3 جاهزة` and `المتبقي 60.00`, with the icon in `bundleYellow.text`; the remaining badge keeps the same colours for a green and a grey bundle; a row without `readiness` still draws.
  - Page: an empty answer to a search under «المفتوحة» shows «قد تكون المجموعة ضمن المكتملة» and a button «ابحث في الكل»; tapping it asks again with the same term and `state: null`, and selects «الكل». Neither shows under «الكل», nor when nothing was searched.
  - Page: with «جاهزة» chosen, opening a bundle and coming back leaves «جاهزة» chosen and asks for `state: 'ready'`.
- [ ] **Step 2: Run** the three files. Expected: FAIL.
- [ ] **Step 3: Implement.** The chips are `FilterOptionChip`s in a horizontally scrolling row. The search hint is `رقم المجموعة · العميل · الهاتف · رقم طلبية`. `BundleRow` copies `PlaceCard`'s measurements and adds a third line for the readiness label; `PlaceCard` itself is not changed. The order count uses `ordersCount()`.
- [ ] **Step 4: Run** `flutter.bat test test/features/order_bundles test/core`. Expected: PASS.

### Task 7: Why it cannot ship

**Files:**
- Modify: `frontend/lib/features/order_bundles/models/ship_together.dart`
- Create: `frontend/lib/features/order_bundles/presentation/widgets/ship_blocks_view.dart`
- Test: `frontend/test/features/order_bundles/ship_together_test.dart` (modify), `ship_blocks_view_test.dart` (create)

**Interfaces — Produces:** `class ShipBlock { const ShipBlock(this.message, [this.codes = const []]); final String message; final List<String> codes; }`, `List<ShipBlock> shipBlocks(ShipTogetherPlan plan, List<Order> orders)`, `ShipBlocksView({required List<ShipBlock> blocks})`. `shipTogetherPlan` does not change.

- [ ] **Step 1: Write the failing tests.** `messages` maps each block to its `message`:

| Orders | Expected |
|---|---|
| 3 printing | `['بانتظار جاهزية 3 طلبيات']`, codes `['1','2','3']` |
| 2 printing | `['بانتظار جاهزية طلبيتين']` |
| 2 ready, #3 printing | `['طلبية #3: لم تجهز بعد']`, no codes |
| 2 ready here, 2 ready in another city | `['الطرد المشترك يذهب إلى عنوان واحد · طلبيتين']` |
| 2 printing, #3 out for delivery | not-ready line first, then `'طلبية #3: ${OrderStatus.outForDelivery.label}'` |
| 1 ready only | `['الإرسال معاً يحتاج طلبيتين على الأقل']` |
| none, or all delivered or cancelled | `['لا توجد طلبيات قابلة للإرسال']` |
| 2 ready | `[]` |

  Widget: a line with codes shows no `#1` until tapped, then `#1`, `#2` and `#3`, and hides them on a second tap; a line without codes has no arrow.
- [ ] **Step 2: Run** both files. Expected: FAIL.
- [ ] **Step 3: Implement.** Group by reason in the order the bundle lists its orders. The last two table messages apply only when `!plan.canShip` and `plan.leftOut` is empty. Each code is its own `Text` in a `Wrap`.
- [ ] **Step 4: Run** both files. Expected: PASS.

### Task 8: The bundle page

**Files:**
- Create: `frontend/lib/features/order_bundles/presentation/widgets/bundle_header.dart`, `bundle_order_tile.dart`
- Modify: `frontend/lib/features/order_bundles/presentation/views/order_bundle_page.dart`, `…/widgets/bundle_totals_card.dart`, `…/viewmodel/order_bundle_state.dart`, `…/viewmodel/order_bundle_cubit.dart`
- Test: `order_bundle_page_test.dart`, `order_bundle_cubit_test.dart` (modify, in `frontend/test/features/order_bundles/`)

**Interfaces:**
- Consumes: `BundleReadinessPill`, `shipBlocks()`, `ShipBlocksView`.
- Produces: `@Default(<int>{}) Set<int> unfolded` on `OrderBundleLoaded`; `void OrderBundleCubit.toggleOrder(int orderId)`; `BundleHeader({required OrderBundle bundle, required VoidCallback? onEditNotes})`; `BundleOrderTile({required Order order, required bool unfolded, required VoidCallback onToggle, required VoidCallback onOpenOrder, VoidCallback? onRemove})`.

- [ ] **Step 1: Write the failing cubit tests**
  - `toggleOrder(1)` twice adds and then removes 1.
  - Unfolded `{1, 2}`, then a `load()` answering only order 1: `unfolded` is `{1}`.
  - A `detach` left hanging on a `Completer`, `toggleOrder(1)` meanwhile, then completed: `unfolded` still holds 1. The same when it is refused.
- [ ] **Step 2: Write the failing page tests**
  - Orders start folded: `find.byType(OrderCard)` finds nothing; `#1`, the status label and `125.00` are shown. Tapping two tiles shows two `OrderCard`s. Tapping an open card pushes `Routes.order(1)`.
  - «إزالة من المجموعة» is absent while folded and present once open. Existing tests for it open the tile first.
  - `G4` is written only in the title: `find.text('G4')` finds nothing and `find.text('مجموعة G4')` finds one. The pill and the customer's name and code are shown.
  - The buttons read «طلب جديد» and «ربط طلبات». On a 360-wide surface, with `assets/fonts/Almarai-Bold.ttf` loaded through `FontLoader` and set as the theme's font, each label's `getMaxIntrinsicWidth(double.infinity)` is at most its `size.width`.
  - Delete: the tooltip «خيارات المجموعة» opens a menu with «حذف المجموعة», which opens today's confirmation. Neither shows without `orders.manage`.
  - Three printing orders show `بانتظار جاهزية 3 طلبيات` once, and no `طلبية #1: لم تجهز بعد`.
  - An empty bundle shows «لا توجد طلبيات في هذه المجموعة» with both add buttons, and the ship button is disabled.
- [ ] **Step 3: Run** both files. Expected: FAIL.
- [ ] **Step 4: Implement.**
  - Cubit: when `load()` and `_act()` finish, take `unfolded` from the **latest** state, not the one captured before the request, and keep only ids still in the bundle.
  - `BundleTotalsCard` drops its own frame and sits under a divider inside `BundleHeader`.
  - `BundleOrderTile` follows `PrintScheduleEntryTile`: a row of `#code`, `OrderProductKindBadge`, compact `OrderStatusChip`, `grandTotal.grouped` and the arrow, then the unchanged `OrderCard(showBundle: false)`.
  - The conditions for removing an order, adding, attaching and shipping stay exactly as they are.
- [ ] **Step 5: Run** `flutter.bat test test/features/order_bundles`. Expected: PASS.

### Task 9: Whole check and docs

**Files:** Modify `Docs/README.md` and the status line of `ORDER-BUNDLES-READINESS-DESIGN.md`.

- [ ] **Step 1:** From `backend/`, one after another: `vendor/bin/phpunit` (with the memory flag) on `tests/Feature/Orders`, `tests/Feature/Carrier`, `tests/Feature/PrintSchedule`; then `./vendor/bin/pint --test`. Expected: PASS. Compare any failure with a run of the same test on the untouched code before calling it old.
- [ ] **Step 2:** From `frontend/`: `flutter.bat analyze`, then `flutter.bat test`. Expected: "No issues found!" and all PASS.
- [ ] **Step 3:** `git status --short`: only files named in this plan and their generated `.freezed.dart` / `.g.dart` files, none deleted, no new migration.
- [ ] **Step 4:** Mark the design as built in both docs. Report results and anything skipped. **Do not commit.** Remind the owner to deploy the server before releasing the app.
