# Handover: Nawris geography sync

Written 2026-12-02, to pick this work up in a fresh session. The plan is
[NAWRIS-GEOGRAPHY-SYNC-PLAN.md](NAWRIS-GEOGRAPHY-SYNC-PLAN.md): the decision table at its top is
the owner's spec, and Tasks 1–9 are the build. **Read the decision table before changing
behaviour, and don't reopen a decision recorded there or below.**

## What the feature is

Our cities and regions are linked to Nawris's governments and areas by name (plus, from this work,
by their number). Today that link is made once by hand with `nawris:map-geography` and never
updated. This work:

- **checks their lists every night** (option A). Safe changes apply on their own; risky ones wait
  in a review list.
- **adds a «مناطق نورس» screen** with «معاينة» (preview) and «مزامنة الآن» (sync now) (option C).

**Prices are out of scope.** Nawris's API does not send them (owner, 2026-12-02).

## Owner decisions (2026-12-02), all already in the plan

| Decision | Where |
|---|---|
| Option A (nightly + review list) and option C (button with preview). No prices | Plan, Goal |
| Renames, renumbers and exact links apply on their own. Proposals, missing places and new areas wait for an admin | Plan, decision table |
| New areas are **suggested**, never created on their own | Plan, decision table |
| A missing city or area **counts the orders not sent yet** that use it. The count goes into the notification and the review screen lists those orders | Plan, decision table + Tasks 3, 5, 6, 8 |
| **Dispatch is NOT changed.** An unlinked region still sends with the city only. The owner rejected "refuse to send" | Plan, "Not in this plan" |

## Where things stand

| | State |
|---|---|
| Git | **Nothing is committed.** All the work is uncommitted on `main` (based on `db357c08`). **The owner commits it themselves, so don't commit or branch.** The working tree is shared with other sessions. |
| Task 1 | `NawrisNameIndex`, the matching moved out of `MatchNawrisGeography`. **Reviewed, approved.** |
| Task 2 | Migration `2026_12_03_100000_add_nawris_geography_sync`, 3 enums, `NawrisGeographyRun` and `NawrisGeographyChange`. **Reviewed, approved.** |
| Task 3 | `SyncNawrisGeography`, `OrdersAwaitingNawrisDestination`, `NawrisGeographyFinding`, `NawrisGeographyLooksIncomplete`. 18/18 sync tests and 319/319 in the carrier suite. **Built but NOT reviewed.** The review was stopped when this handover was asked for. |
| Tasks 4–9 | Not started |
| Local DB (`printing_bags`) | **The new migration has not been applied.** Tests use `printing_bags_test` through `RefreshDatabase`. |
| Nawris | **No real call has been made.** Every test uses `Http::fake()`. |

## Next steps, in order

1. **Review Task 3.** Its files: `SyncNawrisGeography.php`, `NawrisGeographyFinding.php`,
   `NawrisGeographyLooksIncomplete.php`, `Queries/OrdersAwaitingNawrisDestination.php`, and the tests
   appended to `NawrisGeographySyncTest.php` (all uncommitted). Brief: the "Task 3" section of the plan.
   The implementer's report lists calls the brief left open. Check each one against the decision table:
   1. A city that is only *proposed* does not have its areas read.
   2. Pending region rows of a city that is proposed, missing or unmatched in a run get superseded.
      Only `skipped_cities` are protected.
   3. A region still proposed for an area means that area is not also suggested as `AreaNew`.
   4. The ⅓ loss guard counts missing cities before rejected fingerprints are dropped.
   5. A dry run reports the counts a real run would give.

   Risks worth one focused check each:
   - the loss guard runs before any write;
   - supersede never touches rows the run did not re-examine;
   - rejected `AreaNew` never comes back;
   - the affected-orders query excludes open parcels and soft-deleted parcel or link rows;
   - a first fill of a null number writes no change row.
2. **Tasks 4–9 as the plan says**, with Rulings B and D below folded in.
3. A final whole-branch review, then the owner decides on merging.

## Rulings made during the build (binding on the remaining tasks)

- **A.** `tests/Feature/Carrier/NawrisGeographySyncTest.php` was created in Task 2. Later tasks
  append to it. Its helper is `run_(bool $dryRun = false)`.
- **B.** Task 3 fires **no** event. **Task 5 defines `NawrisGeographyChanged` and adds the dispatch
  inside `SyncNawrisGeography`**: after commit, real runs only, when `report.applied + report.pending > 0`
  (`pending` = newly created pending rows). Task 5 owns that test.
- **C. Do not commit or create branches.** The owner commits the work themselves, so ignore the plan's
  "Commit" steps (owner, 2026-12-02).
- **D. Not yet written into the plan. Add it while doing Tasks 5, 6 and 8.** The first real run
  raises one `AreaNew` for every Nawris area we have no region for, which could be hundreds. So:
  - **Task 5:** `CarrierService::rejectNewAreasFor(int $cityId, int $userId): int` rejects every
    pending `AreaNew` of that city. Their fingerprints are then remembered as rejected.
  - **Task 6:** `POST carrier/geography/cities/{city}/reject-new-areas` (`can:cities.manage`) answers `{rejected: n}`.
  - **Task 8:** pending `AreaNew` rows are grouped by city, with a «تجاهل كل المناطق الجديدة لهذه
    المدينة» button behind a confirm dialog.

  This was told to the owner, who did not object before asking for this handover. **Confirm it with
  them** if it matters.

## Things that will trip you up

- **`php` is only on the PowerShell PATH** (Laravel Herd), not in Git Bash. Run backend commands
  through PowerShell from `backend/`.
- **The carrier suite needs more memory:** `php -d memory_limit=2G vendor/bin/phpunit tests/Feature/Carrier`.
  Plain `php artisan test tests/Feature/Carrier` dies at 128 MB in `NawrisSettlementImportTest`.
  That problem was there before this branch.
- **This test fails on `main` too, so ignore it here:** `AuditAttributeLabelsTest` wants labels for
  `user.photo_disk` and `user.photo_path` (from `de72ee1f`, staff profile photos). It is outside this
  work, and it is worth telling the owner.
- **No `try {` / `catch (` in `backend/app/`.** `ErrorHandlingTest` fails the build. Task 4's failure
  marking uses `rescue(..., function ($e) use ($run) { $run->markFailed(...); throw $e; })`.
- **The new remote-id columns are not fillable.** Write them with `forceFill`, as the sync already does.
- **Run status is a plain string**, `running | finished | failed`. There is no enum.
- **Flutter (Tasks 7–8):** never run `build_runner` with `--build-filter`. It deletes every other
  generated file. Run it unfiltered, then check `git status --short frontend | grep "^ D"` and
  expect nothing. The SDK is at `C:\Users\ONYX\dev\flutter\bin`, not on PATH.
- `MatchNawrisGeography`, `GeographyMatchReport`, `MapNawrisGeography` and
  `NawrisGeographyMatchingTest` still exist. **Task 4 deletes them** after checking every matching
  test has a home in `NawrisNameIndexTest` or `NawrisGeographySyncTest`. The command name
  `nawris:map-geography` must survive as an alias of `nawris:sync-geography`.

## Before this reaches production

- Apply the migration through the normal deploy.
- The `* * * * * php artisan schedule:run` cron must be running, or the nightly sync never happens.
- The queue worker must be running (webhooks already need it), or «مزامنة الآن» stays at "running".
- Run `php artisan nawris:sync-geography --dry-run` once after deploying and read the output **before**
  the first real run. It is also the first real look at what their `get-government` and `get-area`
  return.
- Expect the first real run to fill in every linked city's Nawris number silently, and to raise many
  `AreaNew` suggestions (see Ruling D).

## Session notes

The working ledger (`.superpowers/sdd/NAWRIS-GEOGRAPHY-SYNC-PLAN/progress.md`) and the per-task
briefs and reports sit beside it. They are git-ignored and live only in this working tree.
Everything that matters from them is in this file.
