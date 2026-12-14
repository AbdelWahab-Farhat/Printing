# Nawris Geography Sync Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Keep our cities and regions linked to Nawris's governments and areas without anyone running a
command. A nightly check applies the safe changes and puts the risky ones in a review list. An admin
screen has a "Sync now" button with a preview. **Prices are out of scope**, because Nawris's API does not
send them.

**Architecture:** One domain action, `SyncNawrisGeography`, reads both of their lists, compares them with
our rows and returns a list of changes. Safe changes are written straight away. Risky ones become
`pending` rows in `nawris_geography_changes` that a human approves or rejects. The action runs from a
queued job: nightly from the scheduler (option A), or from an API call made by the Flutter screen (option C).
The old one-shot matcher (`MatchNawrisGeography`) is folded into this action and removed.

**Tech Stack:** Laravel (PHP 8.3, PostgreSQL, database queue, scheduler) · Flutter (cubit + freezed + dartz, get_it, go_router).

**Spec:** this conversation's decisions, recorded below, plus [NAWRIS-INTEGRATION.md §4](NAWRIS-INTEGRATION.md#4-geography).

### Decisions this plan carries out

| Nawris does this | We do this | Kind |
|---|---|---|
| Renames a government/area we have linked (same number) | Update the stored Nawris name automatically | `CityRenamed` / `RegionRenamed`, `applied` |
| Renumbers it, same exact name | Update the stored number automatically | `CityRenumbered` / `RegionRenumbered`, `applied` |
| Our unlinked city/region matches one of theirs exactly (after `ArabicName` normalisation) | Link it automatically, as `nawris:map-geography` does today | `CityLinked` / `RegionLinked`, `applied` |
| Name **and** number both changed, or only an approximate match exists | Propose it for review | `CityProposed` / `RegionProposed`, `pending` |
| Something we linked has gone from their list | Flag it for review. Approving removes the link | `CityMissing` / `RegionMissing`, `pending` |
| A new area appears in a city we have linked | Suggest it. Approving creates the region | `AreaNew`, `pending` |

- **Affected orders are counted (owner's decision, 2026-12-02).** A `CityMissing` / `RegionMissing` change records how many orders use that city/region and have not been sent yet. "Not sent yet" means: the destination is still editable (not `OutForDelivery`, not `isClosed()`), and there is no open Nawris parcel. The number goes into the notification («منطقة السبعة (طرابلس) اختفت من نورس — 4 طلبيات لم تُرسل بعد تستخدمها»), and the review screen lists those orders so the admin can change each one's region. **Dispatch is not changed**: an unlinked region still sends with the city only, as it does today.
- **Our own names never change.** Only the Nawris columns (`nawris_government_id` / `nawris_area_id`, which hold their *name*, and the new `*_remote_id` columns) are written.
- **Parcels already sent are never touched.** `nawris_parcels.government` / `area` are frozen at dispatch (§4).
- The first time a linked row gets its number filled in (old number null), it is written **silently**, with no change row. Otherwise the first night would list every city as "renumbered".

## Global Constraints

- **No `try {` / `catch (` anywhere in `backend/app/`.** `ErrorHandlingTest` fails the build. Use `Http::throw()` callbacks, `rescue()`, or `Cache::lock()->get(callback)`.
- **Code comments in English only. User-facing strings in Arabic.** (root `CLAUDE.md`)
- Commit messages in English, in Conventional Commits form, with a `scope`, and with no Arabic. Stage files by name; never `git add -A`. Keep the server and the app in separate commits.
- **No test may reach Nawris.** Use `Http::fake()` throughout, with the `setUp()` config block from `tests/Feature/Carrier/NawrisGeographyMatchingTest.php`.
- Every new domain model either has `Auditable` + `SoftDeletes` + an `AuditSubject` case and a partial unique index (`WHERE deleted_at IS NULL`), or is listed in `ModelConventionsTest::NOT_A_BUSINESS_RECORD` with a reason.
- Domain exceptions extend the project's `DomainException` and carry an Arabic message (see `app/Domain/Carrier/Exceptions/CityHasNoNawrisMapping.php`).
- Flutter: run `build_runner` **unfiltered**. A `--build-filter` run deletes every other generated file. If one ever runs, restore with `git checkout -- <paths>`. The SDK is at `C:\Users\ONYX\dev\flutter\bin` and is not on PATH.
- **No new permissions.** Viewing needs `carrier.view` (`PermissionName::ViewCarrierParcels`). Syncing, approving and rejecting need `cities.manage` (`PermissionName::ManageDeliveryLocations`).

## Review Focus

1. **Nawris answers with an empty or cut-short government list during an outage.** Expected: the run fails, and nothing is marked missing or written. → Task 3, `test_an_empty_government_list_fails_the_run_and_writes_nothing` and `test_a_run_that_would_lose_over_a_third_of_linked_cities_is_refused`.
2. **One city's area list comes back empty while we have linked regions in it.** Expected: that city's regions are skipped and noted in the report, with no `RegionMissing`. → Task 3, `test_an_empty_area_list_skips_the_city_instead_of_flagging_its_regions`.
3. **An admin rejects a suggestion and it comes back the next night.** Expected: a rejected fingerprint is never proposed again. → Task 3, `test_a_rejected_change_is_not_proposed_again`.
4. **"Sync now" is pressed while the nightly run is going (or twice).** Expected: the second one is refused with a clear Arabic message and no duplicate rows. → Task 4, `test_a_second_sync_while_one_runs_is_refused`.
5. **A renamed government while a parcel to it is out.** Expected: the parcel keeps the destination it was sent with. → Task 3, `test_a_rename_leaves_open_parcels_destination_alone`.
6. **A missing area used by orders that are already out, closed, or have a parcel.** Expected: they are not counted, because only orders that can still be changed matter. → Task 3, `test_missing_area_counts_only_orders_not_sent_yet`.

---

## File Structure

**Backend: create**
- `database/migrations/2026_12_03_100000_add_nawris_geography_sync.php`: two columns and two tables.
- `app/Domain/Carrier/Support/NawrisNameIndex.php`: the name matching moved out of `MatchNawrisGeography` (strict pass, article-free pass, nearest-with-tie-refusal).
- `app/Domain/Carrier/Enums/NawrisGeographyChangeKind.php`, `NawrisGeographyChangeStatus.php`, `NawrisGeographyTrigger.php`.
- `app/Domain/Carrier/Models/NawrisGeographyRun.php`, `NawrisGeographyChange.php`.
- `app/Domain/Carrier/DTOs/NawrisGeographyFinding.php`: one detected change, before it is written.
- `app/Domain/Carrier/Actions/SyncNawrisGeography.php`: fetch, compare, write.
- `app/Domain/Carrier/Queries/OrdersAwaitingNawrisDestination.php`: the orders not sent yet that use a city or region.
- `app/Domain/Carrier/Actions/DecideNawrisGeographyChange.php`: approve and reject.
- `app/Domain/Carrier/Jobs/SyncNawrisGeographyJob.php`.
- `app/Domain/Carrier/Events/NawrisGeographyChanged.php`.
- `app/Domain/Carrier/Exceptions/NawrisGeographyLooksIncomplete.php`, `NawrisGeographySyncAlreadyRunning.php`, `NawrisGeographyChangeAlreadyDecided.php`.
- `app/Console/Commands/SyncNawrisGeographyCommand.php`.
- `app/Domain/Notification/Definitions/NawrisGeographyNeedsReview.php`, `app/Domain/Notification/Listeners/NotifyWhenNawrisGeographyChanges.php`.
- `app/Application/Api/V1/Controllers/NawrisGeographyController.php`, plus `Requests/Carrier/SyncNawrisGeographyRequest.php`, `Requests/Carrier/ApproveNawrisGeographyChangeRequest.php`, `Resources/NawrisGeographyRunResource.php`, `Resources/NawrisGeographyChangeResource.php`.
- Tests: `tests/Feature/Carrier/NawrisNameIndexTest.php`, `NawrisGeographySyncTest.php`, `NawrisGeographyDecisionTest.php`, `NawrisGeographyApiTest.php`.

**Backend: modify**
- `app/Domain/Delivery/Models/City.php`, `Region.php`: casts only. The new columns are not fillable and are written with `forceFill`, like today.
- `app/Domain/Audit/Enums/AuditSubject.php`: add `NawrisGeographyChange = 'nawris_geography_change'`.
- `tests/Feature/Audit/ModelConventionsTest.php`: add `NawrisGeographyRun` to `NOT_A_BUSINESS_RECORD`.
- `app/Domain/Carrier/CarrierService.php`: door methods.
- `app/Domain/Notification/Enums/NotificationType.php`: new case.
- `app/Providers/AppServiceProvider.php`: `Event::listen`.
- `bootstrap/app.php`: the schedule entry.
- `routes/api.php`: routes next to the other `carrier/*` routes (~line 772).

**Backend: delete**
- `app/Domain/Carrier/Actions/MatchNawrisGeography.php`, `app/Domain/Carrier/DTOs/GeographyMatchReport.php`, `app/Console/Commands/MapNawrisGeography.php`, `tests/Feature/Carrier/NawrisGeographyMatchingTest.php` (its cases move to `NawrisNameIndexTest` and `NawrisGeographySyncTest`).

**Frontend: create / modify**
- Create `lib/features/carrier/models/nawris_geography.dart` (freezed), `usecases/nawris_geography.dart`, `presentation/viewmodel/nawris_geography_cubit.dart`, `presentation/views/nawris_geography_page.dart`, `presentation/widgets/nawris_geography_change_tile.dart`.
- Modify `repositories/carrier_repository.dart` + `_impl.dart`, `core/network/api_endpoints.dart` (`CarrierEndpoints`), `core/di/injector.dart`, `core/router/app_router.dart`, `features/root/presentation/widgets/root_drawer.dart`.
- Tests: `test/features/carrier/nawris_geography_cubit_test.dart`, `nawris_geography_page_test.dart`.

**Docs:** `Docs/nawris/NAWRIS-INTEGRATION.md` §4, `Docs/nawris/NAWRIS-CHANGES.md` (deployment checklist), `Docs/nawris/NAWRIS-FRONTEND-INTEGRATION.md`.

---

### Task 1: Extract the name matching into `NawrisNameIndex`

A pure refactor. Behaviour is identical, and the existing matching tests prove it.

**Files:**
- Create: `backend/app/Domain/Carrier/Support/NawrisNameIndex.php`
- Modify: `backend/app/Domain/Carrier/Actions/MatchNawrisGeography.php` (use the index; delete `byName`, `theirRowFor`, `nearest`)
- Test: `backend/tests/Feature/Carrier/NawrisNameIndexTest.php`

**Interfaces:**
- Produces:
  ```php
  final class NawrisNameIndex {
      /** @param list<array<string,mixed>> $rows  their rows, each with 'id' and 'name' */
      public static function of(array $rows): self;
      /** @return array{id: string, name: string, approximate: bool}|null */
      public function find(?string $ours): ?array;          // strict → article-free → nearest (ties refused)
      /** @return array{id: string, name: string}|null */
      public function byId(?string $remoteId): ?array;      // exact id
      /** @return array{id: string, name: string}|null */
      public function byExactName(?string $name): ?array;   // byte-for-byte, no normalisation
      /** @return list<array{id: string, name: string}> */
      public function all(): array;
  }
  ```
  `byName` keeps its rules exactly as they are: the first duplicate wins, and names that collide in the article-free pass are dropped from it.

- [ ] **Step 1: Write the failing tests.** Port the pure-matching cases from `NawrisGeographyMatchingTest` and drop the HTTP and DB layers:
  - `test_finds_a_name_after_arabic_normalisation`: `of([['id'=>7,'name'=>'الزاويه']])->find('الزاوية')` → `['id'=>'7','name'=>'الزاويه','approximate'=>false]`
  - `test_matches_through_a_routing_suffix`: `'اجدابيا(s444)'` is found for `'أجدابيا'` as non-approximate. Copy the expectation from the existing test at lines 105–125.
  - `test_a_near_miss_is_marked_approximate`: `'صلاح الدين'` for `'صلاج الدين'` → `approximate === true`
  - `test_a_tie_is_refused`: two names at equal distance → `null`
  - `test_by_id_and_by_exact_name_do_not_normalise`: `byExactName('الزاوية')` is `null` when theirs is `'الزاويه'`; `byId('7')` finds it.
- [ ] **Step 2: Run them.** `cd backend && php artisan test tests/Feature/Carrier/NawrisNameIndexTest.php` → FAIL (class not found)
- [ ] **Step 3: Implement `NawrisNameIndex`** by moving `byName` / `theirRowFor` / `nearest` / `mapped` out of `MatchNawrisGeography` and pointing `MatchNawrisGeography` at it.
- [ ] **Step 4: Run.** `php artisan test tests/Feature/Carrier/NawrisNameIndexTest.php tests/Feature/Carrier/NawrisGeographyMatchingTest.php` → all PASS
- [ ] **Step 5: Commit.**
  ```bash
  git add backend/app/Domain/Carrier/Support/NawrisNameIndex.php backend/app/Domain/Carrier/Actions/MatchNawrisGeography.php backend/tests/Feature/Carrier/NawrisNameIndexTest.php
  git commit -m "refactor(carrier): move Nawris name matching into NawrisNameIndex"
  ```

---

### Task 2: Schema, enums and models

**Files:**
- Create: the migration, three enums, two models (see File Structure)
- Modify: `City.php`, `Region.php`, `AuditSubject.php`, `ModelConventionsTest.php`
- Test: `backend/tests/Feature/Audit/ModelConventionsTest.php` (existing), plus `NawrisGeographySyncTest::test_pending_fingerprint_is_unique_but_decided_ones_may_repeat`

**Interfaces:**
- Migration `2026_12_03_100000_add_nawris_geography_sync`:
  - `cities.nawris_government_remote_id` string(40) null, after `nawris_government_id`. `regions.nawris_area_remote_id` string(40) null, after `nawris_area_id`.
  - `nawris_geography_runs`: `id`, `trigger` string(16), `dry_run` bool default false, `user_id` fk users null, `status` string(16) (`running|finished|failed`), `report` json null, `error` string(500) null, `started_at` timestamp, `finished_at` timestamp null, timestamps. Index `(dry_run, status, id)`.
  - `nawris_geography_changes`: `id`, `run_id` fk, `kind` string(32), `status` string(16), `city_id` fk null, `region_id` fk null, `old_name` / `new_name` string null, `old_remote_id` / `new_remote_id` string(40) null, `affected_orders` unsigned integer default 0, `fingerprint` string(64), `decided_by` fk users null, `decided_at` null, timestamps, `softDeletes()->index()`. **Partial unique** on `fingerprint WHERE status = 'pending' AND deleted_at IS NULL`. Index `(status, id)`.
  - `down()` drops all of it.
- `NawrisGeographyChangeKind`: string-backed cases `CityRenamed='city_renamed'`, `RegionRenamed`, `CityRenumbered`, `RegionRenumbered`, `CityLinked`, `RegionLinked`, `CityProposed`, `RegionProposed`, `CityMissing`, `RegionMissing`, `AreaNew='area_new'`. Methods `isAutomatic(): bool` (true for the six renamed/renumbered/linked cases) and `label(): string` (Arabic, e.g. `AreaNew` → «منطقة جديدة لدى نورس», `CityMissing` → «مدينة اختفت من قائمة نورس»).
- `NawrisGeographyChangeStatus`: `Applied`, `Pending`, `Approved`, `Rejected`, `Superseded`.
- `NawrisGeographyTrigger`: `Schedule='schedule'`, `Manual='manual'`, `Console='console'`.
- `NawrisGeographyRun` (not audited, not soft-deleted; add it to `NOT_A_BUSINESS_RECORD` with the reason "a log of one sync run, the same kind of record as the webhook log"): casts `trigger`, `dry_run`, `report` (array), timestamps. Methods `markFinished(array $report): void`, `markFailed(string $error): void` (truncates to 500).
- `NawrisGeographyChange`: `Auditable`, `SoftDeletes`, `AuditSubject::NawrisGeographyChange`. Casts kind and status. Relations `run()`, `city()`, `region()`, `decidedBy()`. Static `fingerprintFor(NawrisGeographyChangeKind $kind, ?int $cityId, ?int $regionId, ?string $newRemoteId, ?string $newName): string` = `sha256` of those fields joined with `|`.

- [ ] **Step 1: Write the failing test** `test_pending_fingerprint_is_unique_but_decided_ones_may_repeat`: inserting two `pending` rows with the same fingerprint throws `UniqueConstraintViolationException`; one `rejected` plus one `pending` with the same fingerprint is allowed.
- [ ] **Step 2: Run.** `php artisan test --filter=test_pending_fingerprint_is_unique` → FAIL
- [ ] **Step 3: Implement** the migration, enums, models and the convention changes.
- [ ] **Step 4: Run.** `php artisan test tests/Feature/Audit/ModelConventionsTest.php --filter="test_pending_fingerprint|ModelConventions"` → PASS
- [ ] **Step 5: Commit** `feat(carrier): add tables for Nawris geography sync runs and changes`

---

### Task 3: `SyncNawrisGeography`, the comparison

**Files:**
- Create: `Actions/SyncNawrisGeography.php`, `DTOs/NawrisGeographyFinding.php`, `Exceptions/NawrisGeographyLooksIncomplete.php`
- Test: `backend/tests/Feature/Carrier/NawrisGeographySyncTest.php`

**Interfaces:**
- Consumes: `NawrisNameIndex` (Task 1), the models and enums (Task 2), and `NawrisClient::governments()` / `areas(string $governmentRemoteId)`.
- Produces:
  ```php
  final class SyncNawrisGeography {
      public function __invoke(NawrisGeographyRun $run): NawrisGeographyRun; // honours $run->dry_run
  }
  final readonly class NawrisGeographyFinding {
      public NawrisGeographyChangeKind $kind; public ?int $cityId; public ?int $regionId;
      public ?string $oldName; public ?string $newName; public ?string $oldRemoteId; public ?string $newRemoteId;
      public int $affectedOrders = 0; // set for CityMissing / RegionMissing only; not part of the fingerprint
      public function fingerprint(): string; // NawrisGeographyChange::fingerprintFor(...)
  }
  final class OrdersAwaitingNawrisDestination {
      /** @return Builder<Order> */ public function forCity(int $cityId): Builder;
      /** @return Builder<Order> */ public function forRegion(int $regionId): Builder;
      // status not OutForDelivery and not isClosed() (the Order::destinationIsEditable() rule, as a
      // whereIn over OrderStatus::cases()), and no NawrisParcelOrder link whose parcel has closed_at null
  }
  ```
  The run's `report` (also what a dry run returns) has this shape: `{findings: list<{kind, city_id, city_name, region_id, region_name, old_name, new_name, affected_orders}>, unmatched_cities: list<string>, unmatched_regions: list<string>, skipped_cities: list<string>, applied: int, pending: int, superseded: int}`.

**The algorithm.** Steps 1–5 do all the HTTP first, then step 6 does all the writing inside one `DB::transaction`:

1. `governments()`. **Empty list → throw `NawrisGeographyLooksIncomplete`.**
2. For every `FulfilmentType::Delivery` city:
   - **Linked** (non-blank `nawris_government_id`). Look up their row: `byId(remote_id)` first, then `byExactName(nawris_government_id)`.
     - Found by id with a different name → `CityRenamed`.
     - Found by name with a different, non-null number → `CityRenumbered`. With a null number → silent fill (no finding, but still written).
     - Not found → `find(nawris_government_id ?? name)`. A hit → `CityProposed`. No hit → `CityMissing`.
   - **Unlinked.** `find(name)` non-approximate → `CityLinked`. Approximate → `CityProposed`. None → `unmatched_cities`.
3. **The loss guard:** if `CityMissing` count > ⅓ of linked cities → throw `NawrisGeographyLooksIncomplete`.
4. For each city with a usable their-row: `areas(their id)`. If the list is empty **and** the city has linked regions → add the city name to `skipped_cities` and don't touch its regions. Otherwise do the same as step 2 for regions (`Region*` kinds). Then every one of their areas that no region of this city now points at (by number, or by exact name) → `AreaNew`, with `new_name` = their name and `new_remote_id` = their id.
5. Drop findings whose fingerprint has a `rejected` change (`Rejected` is final).
6. If the run is not a dry run, write:
   - Automatic kinds: write the columns with `forceFill` and create a change row with status `applied`.
   - Review kinds: `firstOrCreate` a `pending` row by fingerprint, then refresh `affected_orders` on it (the count is live; the fingerprint is not).
   - Then mark as `superseded` every `pending` row not seen in this run. Rows belonging to a `skipped_cities` city are left alone.
   - Then fire `NawrisGeographyChanged` (Task 5) when `applied + new pending > 0`.
   - In a dry run, write nothing but the report.

- [ ] **Step 1: Write the failing tests** (one `carrierAnswers()` helper like the existing test's):
  - `test_a_renamed_government_updates_the_stored_name_and_is_logged_as_applied`: city `nawris_government_id='الحشان(s18)'`, remote `18`; theirs `[18 => 'الحشان(s19)']` → city column becomes `'الحشان(s19)'`, `city.name` unchanged, one `applied` `CityRenamed` row.
  - `test_a_renumbered_government_updates_the_number`: stored `4`, theirs `[232 => same name]` → remote id `'232'`, one `applied` `CityRenumbered`.
  - `test_the_first_number_is_filled_silently`: remote id null → becomes `'18'`, **zero** change rows.
  - `test_name_and_number_both_changed_is_proposed_not_applied`: column unchanged, one `pending` `CityProposed` with `new_name`.
  - `test_a_vanished_government_is_flagged_missing_and_left_linked`
  - `test_an_unlinked_city_is_linked_on_an_exact_match_and_proposed_on_an_approximate_one`
  - `test_a_new_area_is_suggested_once`: run twice → exactly one `pending` `AreaNew`.
  - `test_a_rejected_change_is_not_proposed_again`
  - `test_a_pending_change_that_no_longer_applies_is_superseded`
  - `test_dry_run_writes_nothing_but_reports_the_same_findings`: same fixtures as the rename test with `dry_run=true` → the city is unchanged, there are 0 change rows, and `report.findings[0].kind === 'city_renamed'`.
  - `test_an_empty_government_list_fails_the_run_and_writes_nothing`: expects `NawrisGeographyLooksIncomplete`; there are 0 changes and the cities are unchanged.
  - `test_a_run_that_would_lose_over_a_third_of_linked_cities_is_refused`: 3 linked cities, theirs lists only 1 → throws and writes nothing.
  - `test_an_empty_area_list_skips_the_city_instead_of_flagging_its_regions`: `skipped_cities === ['مصراتة']`, 0 `RegionMissing`.
  - `test_a_rename_leaves_open_parcels_destination_alone`: `NawrisParcel::factory()` with `government='الحشان(s18)'` → still `'الحشان(s18)'` after the rename.
  - `test_office_pickup_cities_are_ignored`
  - `test_missing_area_counts_only_orders_not_sent_yet`: region «السبعة» goes missing. Orders on it: 2 at `Ready`, 1 at `New`, 1 at `OutForDelivery`, 1 `Delivered`, and 1 at `Ready` with an open parcel → `affected_orders === 3` on the change row and in the report.
  - `test_the_count_is_refreshed_on_the_next_run`: a 4th order is added and the run repeats → still one pending row, `affected_orders === 4`.
- [ ] **Step 2: Run.** `php artisan test tests/Feature/Carrier/NawrisGeographySyncTest.php` → FAIL
- [ ] **Step 3: Implement** `SyncNawrisGeography`, `OrdersAwaitingNawrisDestination`, `NawrisGeographyFinding` and `NawrisGeographyLooksIncomplete` (Arabic message, e.g. «قائمة نورس وصلت ناقصة — لم يُغيَّر شيء»).
- [ ] **Step 4: Run** the same command → PASS
- [ ] **Step 5: Commit** `feat(carrier): compare Nawris geography with ours and record changes`

---

### Task 4: Job, lock, command and nightly schedule; remove the old matcher

**Files:**
- Create: `Jobs/SyncNawrisGeographyJob.php`, `Exceptions/NawrisGeographySyncAlreadyRunning.php`, `Console/Commands/SyncNawrisGeographyCommand.php`
- Modify: `CarrierService.php`, `bootstrap/app.php`
- Delete: `MatchNawrisGeography.php`, `GeographyMatchReport.php`, `MapNawrisGeography.php`, `NawrisGeographyMatchingTest.php` (only after checking that every case of it now lives in `NawrisNameIndexTest` or `NawrisGeographySyncTest`)
- Test: `NawrisGeographySyncTest` (additions)

**Interfaces:**
- `CarrierService::startGeographySync(NawrisGeographyTrigger $trigger, bool $dryRun, ?int $userId): NawrisGeographyRun`
  - Refuses with `NawrisGeographySyncAlreadyRunning` («مزامنة مناطق نورس جارية الآن») when a `running` run younger than 15 minutes exists.
  - Otherwise creates the run (`status=running`, `started_at=now()`) and dispatches the job.
- `CarrierService::runGeographySync(NawrisGeographyRun $run): NawrisGeographyRun`
  - Takes `Cache::lock('nawris:geography-sync', 900)->get(fn () => …)`. When the lock isn't acquired, it marks the run failed with the same message.
  - Inside the lock it calls the action wrapped in `rescue(fn () => …, function (Throwable $e) use ($run) { $run->markFailed($e->getMessage()); throw $e; }, report: true)`, so **the job and the command both mark failures** without a `catch`.
- `SyncNawrisGeographyJob(int $runId)`: `$tries = 1`, `handle(CarrierService $carrier)`.
- Scheduling a job needs a run row, so the schedule entry calls a closure:
  ```php
  $schedule->call(fn () => app(CarrierService::class)->startGeographySync(NawrisGeographyTrigger::Schedule, false, null))
      ->name('nawris:geography-sync')->dailyAt('03:00')
      ->timezone((string) config('app.business_timezone', 'Africa/Tripoli'))
      ->when(fn () => filled(config('services.nawris.authentication_key')))
      ->withoutOverlapping();
  ```
- Command `nawris:sync-geography {--dry-run}` with `protected $aliases = ['nawris:map-geography']`, so the deploy docs' old name still works. It runs **synchronously**: it creates a `Console` run and calls `runGeographySync`, then prints the same sections the old command printed («تم التحديث», «مطابقات تقريبية — راجعها», «مدن لا مقابل لها عندهم», «مناطق لا مقابل لها عندهم»), plus «بانتظار المراجعة: N».

- [ ] **Step 1: Write the failing tests:**
  - `test_a_second_sync_while_one_runs_is_refused`: a `running` run exists → `startGeographySync` throws `NawrisGeographySyncAlreadyRunning`, still 1 run row.
  - `test_a_failed_run_is_marked_failed_with_the_reason`: empty government list → run `status=failed` and `error` contains «ناقصة».
  - `test_the_command_dry_run_prints_and_writes_nothing`: `$this->artisan('nawris:sync-geography --dry-run')->expectsOutputToContain('معاينة')->assertSuccessful()` and 0 change rows.
  - `test_the_old_command_name_still_works`: `$this->artisan('nawris:map-geography --dry-run')->assertSuccessful()`.
  - `test_the_nightly_sync_is_scheduled`: `collect(app(Schedule::class)->events())->contains(fn ($e) => $e->description === 'nawris:geography-sync')`.
- [ ] **Step 2: Run.** `php artisan test tests/Feature/Carrier/NawrisGeographySyncTest.php` → the new tests FAIL
- [ ] **Step 3: Implement** the code, then delete the four old files.
- [ ] **Step 4: Run the whole carrier suite plus the guards.** `php artisan test tests/Feature/Carrier tests/Feature/ErrorHandlingTest.php tests/Feature/Audit/ModelConventionsTest.php` → PASS
- [ ] **Step 5: Commit** `feat(carrier): run the Nawris geography sync nightly and on demand`

---

### Task 5: Approve / reject, and the notification

**Files:**
- Create: `Actions/DecideNawrisGeographyChange.php`, `Exceptions/NawrisGeographyChangeAlreadyDecided.php`, `Events/NawrisGeographyChanged.php`, `Notification/Definitions/NawrisGeographyNeedsReview.php`, `Notification/Listeners/NotifyWhenNawrisGeographyChanges.php`
- Modify: `CarrierService.php`, `NotificationType.php`, `AppServiceProvider.php`
- Test: `backend/tests/Feature/Carrier/NawrisGeographyDecisionTest.php`

**Interfaces:**
- `CarrierService::approveGeographyChange(NawrisGeographyChange $change, int $userId, ?string $regionName = null): NawrisGeographyChange`
- `CarrierService::rejectGeographyChange(NawrisGeographyChange $change, int $userId): NawrisGeographyChange`
- Both lock the row (`lockForUpdate`) and throw `NawrisGeographyChangeAlreadyDecided` («هذا التغيير حُسم من قبل») unless it is `pending`. They set `status`, `decided_by` and `decided_at`.
- What approval does:
  - `CityProposed` / `RegionProposed`: write `new_name` and `new_remote_id` onto the row.
  - `CityMissing` / `RegionMissing`: set both Nawris columns to null, so dispatch refuses by name with `CityHasNoNawrisMapping`.
  - `AreaNew`: create the region under `city_id` through Delivery's existing region-creation path (`DeliveryService`, the same call `RegionController::store` uses), named `$regionName ?? strip_suffix(new_name)`. Then `forceFill` `nawris_area_id = new_name` and `nawris_area_remote_id = new_remote_id`. `strip_suffix` removes a trailing `(s18)` / `[S5]`: `/\s*[\(\[][sS]\d+[\)\]]\s*$/u`.
- `NawrisGeographyChanged(int $runId, int $applied, int $pending, array $missingWithOrders)`.
- `NotificationType::NawrisGeographyChanged = 'carrier.geography_changed'` → `NawrisGeographyNeedsReview`:
  - `GroupNotification`, group permission `ManageDeliveryLocations`, `OneSwitch`.
  - Title «تحديث مناطق نورس», body from payload such as «طُبّق 3 تحديثات، و2 بانتظار مراجعتك», route `/nawris-geography`.
  - **When the run raised a missing city/region with `affected_orders > 0`**, the body leads with it: «منطقة السبعة (طرابلس) اختفت من نورس — 4 طلبيات لم تُرسل بعد تستخدمها», plus «… وN تغييرات أخرى» when there are more. The event carries `list<array{name: string, orders: int}> $missingWithOrders` for this, sorted by `orders` descending.
  - Fill in `icon()` and `label()` in the enum's `match` arms.
- The listener `implements ShouldQueue`, sets `$afterCommit = true` and uses `dedupeKey: 'nawris_geography_run:'.$runId`. It mirrors `NotifyWhenInstantPricesChange`.

- [ ] **Step 1: Write the failing tests:**
  - `test_approving_a_proposal_links_the_city`
  - `test_approving_missing_unlinks_so_dispatch_refuses_by_name`: after approval, `DispatchToNawris` throws `CityHasNoNawrisMapping`.
  - `test_approving_a_new_area_creates_the_region_with_a_clean_name`: `new_name='إقزير[S5]'` → region name `'إقزير'`, `nawris_area_id='إقزير[S5]'`.
  - `test_approving_a_new_area_uses_the_name_the_admin_typed`
  - `test_rejecting_keeps_our_rows_untouched`
  - `test_a_decided_change_cannot_be_decided_again`
  - `test_a_run_with_changes_notifies_location_managers_once`: `Event::fake([NawrisGeographyChanged::class])` is dispatched once with `applied=1`, and a run with no findings dispatches nothing.
  - `test_the_notification_names_the_missing_area_and_its_orders`: render the definition with `missingWithOrders=[['name'=>'السبعة (طرابلس)','orders'=>4]]` → body contains «السبعة (طرابلس)» and «4 طلبيات».
- [ ] **Step 2: Run.** `php artisan test tests/Feature/Carrier/NawrisGeographyDecisionTest.php` → FAIL
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** the same command, plus `tests/Feature/Notifications` if that folder exists → PASS
- [ ] **Step 5: Commit** `feat(carrier): approve or reject Nawris geography changes and notify`

---

### Task 6: The API

**Files:**
- Create: the controller, two requests and two resources (see File Structure)
- Modify: `routes/api.php`, next to the `carrier/*` block
- Test: `backend/tests/Feature/Carrier/NawrisGeographyApiTest.php`

**Interfaces** (all inside the `auth:sanctum` group):

| Method + path | Middleware | Body / query | Answer |
|---|---|---|---|
| `GET carrier/geography/runs` | `can:carrier.view` | `page` | paginated `NawrisGeographyRunResource`, newest first |
| `GET carrier/geography/runs/{run}` | `can:carrier.view` | | one run, with `report` (polled by the app) |
| `POST carrier/geography/sync` | `can:cities.manage` | `dry_run` boolean (accepts `1/0`) | **202** + run, message «بدأت المزامنة» |
| `GET carrier/geography/changes` | `can:carrier.view` | `status` in `pending\|applied\|decided` (default `pending`), `page` | paginated `NawrisGeographyChangeResource` |
| `GET carrier/geography/changes/{change}/orders` | `can:carrier.view` | `page` | paginated `OrderResource` from `OrdersAwaitingNawrisDestination` (city or region, by the change's kind; empty for other kinds), like `CarrierController::notLodged` |
| `POST carrier/geography/changes/{change}/approve` | `can:cities.manage` | `name` nullable string max 100 (used only for `area_new`) | the change |
| `POST carrier/geography/changes/{change}/reject` | `can:cities.manage` | | the change |

- `NawrisGeographyRunResource`: `id, trigger, dry_run, status, started_at, finished_at, error, report`. **`report` only on `show`.**
- `NawrisGeographyChangeResource`: `id, kind, kind_label, status, city {id,name}|null, region {id,name}|null, old_name, new_name, affected_orders, detected_at (created_at), decided_by {id,name}|null, decided_at`.
- `decided` = `approved` + `rejected` + `superseded`.

- [ ] **Step 1: Write the failing tests:**
  - `test_viewer_without_cities_manage_cannot_start_a_sync` (403)
  - `test_sync_returns_202_and_queues_the_job` (`Queue::fake()`, `assertPushed(SyncNawrisGeographyJob::class)`)
  - `test_sync_while_running_answers_with_the_arabic_message` (422 or 409, matching how other `DomainException`s render. Assert the message text.)
  - `test_changes_default_to_pending`
  - `test_approve_and_reject_routes_need_cities_manage`
  - `test_run_show_includes_the_report`
  - `test_change_orders_lists_only_orders_not_sent_yet`
- [ ] **Step 2: Run.** `php artisan test tests/Feature/Carrier/NawrisGeographyApiTest.php` → FAIL
- [ ] **Step 3: Implement.** Keep the controller thin: each method calls one `CarrierService` method, using the same response helpers as `CarrierController` (`success`, `successWithPagination`, `created`). Use a plain `success(..., 202)` if the base controller supports it; check before adding a helper.
- [ ] **Step 4: Run** the same command, plus `tests/Feature/Carrier` → PASS
- [ ] **Step 5: Commit** `feat(carrier): expose Nawris geography sync and review endpoints`

---

### Task 7: Flutter data layer

**Files:**
- Create: `frontend/lib/features/carrier/models/nawris_geography.dart`, `frontend/lib/features/carrier/usecases/nawris_geography.dart`
- Modify: `carrier_repository.dart`, `carrier_repository_impl.dart`, `core/network/api_endpoints.dart`, `core/di/injector.dart`
- Test: covered by Task 8's cubit test with a fake repository

**Interfaces:**
- Models (freezed + json, snake_case keys like `nawris_settlement.dart`):
  - `NawrisGeographyRun {int id; String trigger; bool dryRun; String status; DateTime startedAt; DateTime? finishedAt; String? error; NawrisGeographyReport? report;}` with getter `bool get isRunning => status == 'running'`.
  - `NawrisGeographyReport {List<NawrisGeographyFinding> findings; List<String> unmatchedCities; List<String> unmatchedRegions; List<String> skippedCities; int applied; int pending;}`
  - `NawrisGeographyFinding {String kind; int? cityId; String? cityName; int? regionId; String? regionName; String? oldName; String? newName;}`
  - `NawrisGeographyChange {int id; String kind; String kindLabel; String status; NamedRef? city; NamedRef? region; String? oldName; String? newName; int affectedOrders; DateTime detectedAt; NamedRef? decidedBy; DateTime? decidedAt;}`. Reuse an existing `{id,name}` model if the project has one; otherwise add `NamedRef` here.
- `CarrierEndpoints`: `geographyRuns = '/carrier/geography/runs'`, `geographyRun(int id)`, `geographySync = '/carrier/geography/sync'`, `geographyChanges = '/carrier/geography/changes'`, `approveGeographyChange(int id)`, `rejectGeographyChange(int id)`.
- `CarrierRepository`:
  - `Future<Either<Failure, Paginated<NawrisGeographyRun>>> geographyRuns({required int page});`
  - `Future<Either<Failure, NawrisGeographyRun>> geographyRun(int id);`
  - `Future<Either<Failure, NawrisGeographyRun>> syncGeography({required bool dryRun});`
  - `Future<Either<Failure, Paginated<NawrisGeographyChange>>> geographyChanges({required String status, required int page});`
  - `Future<Either<Failure, NawrisGeographyChange>> approveGeographyChange(int id, {String? name});`
  - `Future<Either<Failure, NawrisGeographyChange>> rejectGeographyChange(int id);`
  - `Future<Either<Failure, Paginated<Order>>> geographyChangeOrders(int id, {required int page});` (parses with the orders feature's `Order.fromJson`)
- Use cases in one file, one class per call, in the `SyncCarrierMoney` style. Register them in `injector.dart` beside the settlement use cases.

- [ ] **Step 1: Implement** the models, endpoints, repository and use cases.
- [ ] **Step 2: Generate.** `C:\Users\ONYX\dev\flutter\bin\dart.bat run build_runner build --delete-conflicting-outputs` (**no `--build-filter`**). Then `git status --short frontend | grep "^ D"` → must print nothing.
- [ ] **Step 3: Analyze.** `C:\Users\ONYX\dev\flutter\bin\flutter.bat analyze lib/features/carrier lib/core` → no issues
- [ ] **Step 4: Commit** (the new files, their `.freezed.dart` / `.g.dart`, and the four modified files, named one by one) `feat(carrier): add Nawris geography models and repository calls`

---

### Task 8: Flutter screen «مناطق نورس»

**Files:**
- Create: `presentation/viewmodel/nawris_geography_cubit.dart`, `presentation/views/nawris_geography_page.dart`, `presentation/widgets/nawris_geography_change_tile.dart`
- Modify: `app_router.dart` (`Routes.nawrisGeography = '/nawris-geography'`, redirect home unless `can(AppPermission.viewCarrierParcels)`), `root_drawer.dart` (a `_Link` «مناطق نورس» with permission `viewCarrierParcels`, next to «تسوية ملف النورس»)
- Test: `frontend/test/features/carrier/nawris_geography_cubit_test.dart`, `nawris_geography_page_test.dart`

**Interfaces:**
- `NawrisGeographyCubit(…use cases)` with freezed state `{NawrisGeographyRun? latestRun; NawrisGeographyRun? preview; List<NawrisGeographyChange> pending; List<NawrisGeographyChange> history; bool loading; bool syncing; String? error;}`.
- Methods:
  - `load()`: latest non-dry run, pending changes, and the `applied` history (page 1).
  - `sync({required bool dryRun})`: start, then poll `geographyRun(id)` every 2 s until it is not running, for at most 90 polls. A dry run puts the result in `preview`; a real run reloads.
  - `approve(int id, {String? name})`, `reject(int id)`: remove the row from `pending` and reload `history`.
- The page:
  - A header card: «آخر مزامنة: …» (time + «نجحت» / «فشلت: {error}»).
  - Two buttons, shown only with `manageDeliveryLocations`: «معاينة» (dry run → bottom sheet listing `preview.report.findings` and the unmatched/skipped lists) and «مزامنة الآن».
  - Two tabs: «بانتظار المراجعة (N)» and «ما طُبّق».
  - Each pending tile shows `kindLabel`, «المدينة — المنطقة», and `oldName → newName`, with «موافقة» / «رفض» (only with `manageDeliveryLocations`). For `area_new`, «موافقة» opens a dialog with a text field pre-filled with the suffix-stripped name.
  - When `affectedOrders > 0`, the tile shows a red line «4 طلبيات لم تُرسل بعد تستخدمها». Tapping it opens a bottom sheet listing those orders (code, customer, status), and each row opens `Routes.order(id)`.

- [ ] **Step 1: Write the failing tests:**
  - cubit: `sync(dryRun: true)` polls until finished and puts the result in `preview` without reloading `pending`.
  - cubit: a failed run sets `latestRun.status == 'failed'` and the error is shown.
  - cubit: `approve` removes the row from `pending`.
  - page: without `manageDeliveryLocations`, the sync buttons and the approve/reject buttons are absent.
  - page: a missing-area change with `affectedOrders: 4` shows «4 طلبيات لم تُرسل بعد تستخدمها»; with `0` it shows no such line.
- [ ] **Step 2: Run.** `C:\Users\ONYX\dev\flutter\bin\flutter.bat test test/features/carrier/nawris_geography_cubit_test.dart test/features/carrier/nawris_geography_page_test.dart` → FAIL
- [ ] **Step 3: Implement**, then regenerate as in Task 7 (unfiltered, and check for `^ D`).
- [ ] **Step 4: Run** the same tests plus `flutter.bat analyze` → PASS
- [ ] **Step 5: Commit** `feat(carrier): add the Nawris areas screen with sync and review`

---

### Task 9: Docs and deployment notes

**Files:** `Docs/nawris/NAWRIS-INTEGRATION.md` §4, `Docs/nawris/NAWRIS-CHANGES.md`, `Docs/nawris/NAWRIS-FRONTEND-INTEGRATION.md`

- [ ] **Step 1: §4.** Replace the "used once to populate that mapping" paragraph with a short subsection that links here:
  - the decision table above;
  - the two guards (an empty list, and a loss of more than ⅓ of linked cities);
  - that approximate matches are now proposals instead of being written;
  - that `nawris:map-geography` is an alias of `nawris:sync-geography`.
- [ ] **Step 2: `NAWRIS-CHANGES.md` checklist.**
  - The `* * * * * php artisan schedule:run` cron must be running, or the nightly sync never happens.
  - The queue worker must be running, or "Sync now" stays at "running".
  - Run `php artisan nawris:sync-geography --dry-run` once after deploying and read the output.
- [ ] **Step 3: Commit** `docs(carrier): describe the Nawris geography sync`

---

## Not in this plan

- **Prices.** Nawris's API does not send them (confirmed by the owner, 2026-12-02).
- **Refusing to dispatch an order whose region is not linked.** Rejected by the owner, 2026-12-02: an unlinked region keeps sending with the city only.
- **Reacting to a refused parcel** («المدينة غير موجودة») by syncing that city at once. It's a small follow-up once this is in.
- Any change to `nawris_parcels` or to how dispatch resolves a destination.
