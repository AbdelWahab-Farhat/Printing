# Handover: «تراجع عن الحالة» (order status undo)

Written 2026-12-01 to carry the work into a fresh session. The design and every owner decision
live in [ORDER-STATUS-UNDO.md](ORDER-STATUS-UNDO.md): §2 per status, §6 and §8 for decisions 1–20,
§9 and §9.1–9.2 for the owner's answers, §10 for the build state. **Read §6–§10 before changing
behaviour.** Do not reopen a decision that is already answered there.

## Where things stand

| | State |
|---|---|
| Branch | `order-status-undo`, cut from `main` at `dc263831`. **Nothing committed.** |
| Phase 1: groundwork | Done. Full suite green (4856 passed, 1 skipped). |
| Phase 2: backend undo | Done. 20 + 10 new tests green. The full suite ran once with 4 expected failures; all are fixed and their files re-run green. **The full suite has not been re-run since those fixes.** |
| Phase 3: staff app (`frontend/`) | Done 2026-12-01; see §10 of the plan doc. Orders tests and the permission contract test green. Not tried on a phone. |
| Local DB (`printing_bags`) | Both new migrations applied, **by `--path` only**. All 16 past undo rows got linked. Another pending migration, `2026_11_28_100100_create_order_line_edits_table`, belongs to other work and was deliberately left unapplied. |

The owner asked to approve each phase before it starts. Phase 3 was approved and built on
2026-12-01: the button sits on the dial for every status, and the old three undos were deleted from
the app (their server endpoints stay).

## What the feature does (backend)

- **One step back per press.** The destination is the `from_status` of the last *live* move,
  meaning moves already undone are skipped. It is never chosen by the caller.
- **What gets reversed is what that move did**, read from `order_status_transitions.effects`, and
  never inferred from what the status usually does. Example: a second visit to «جاهزة للطباعة»
  draws no stock, so undoing it must not return any.
- **Endpoints**, both behind `can:orders.status.undo`. That permission is granted to nobody;
  administrators get it through `Gate::before`.
  - `GET  /api/v1/orders/{id}/undo-status`: the plan. Returns
    `{from, to, to_label, effects[], warnings[], questions[], refusal}` and writes nothing.
  - `POST /api/v1/orders/{id}/undo-status`: takes `reason` (required), `from_status` (required;
    refused if the order has moved since) and `answers`.
- **Question keys used in `answers`:**
  - `printed.{itemId}`: a number from 0 up to the drawn quantity, in the line's stock unit.
  - `scrap.{entryId}`: `keep` or `reverse`.
  - `payment`: `keep` or `reverse`. There is no default.
  - `still_has_printed`: a boolean.

  An unanswered question returns 422 under `answers.{key}`.
- `OrderResource` now carries `undo_status_to` and `undo_status_to_label`, which give the button its
  label. The full plan comes from the GET, because the controller has to supply Nawris and shortage
  facts (`UndoContext`) that `Order` may not look up itself (RULES §3).
- **«تم التسوية» and «إلغاء تام»** are handed to the existing `UnsettleOrder` and
  `ReinstateCancelledOrder` actions. Every other status is reversed inside `UndoOrderStatus`.
- **Notifications:** the new type `order.status_undone` goes to staff holding `orders.view`, as one
  switch in push preferences. The customer is never told, and `OrderStatusChanged` is not fired.

## Key files

**Backend, new:**
- `app/Domain/Order/Support/TransitionEffects.php`: the shape of `effects`.
- `app/Domain/Order/Actions/PlanStatusUndo.php`: the read-only planner, one `planX()` per status.
- `app/Domain/Order/Actions/UndoOrderStatus.php`: performs the undo.
- `app/Domain/Order/Actions/ReverseScrapLoss.php`: puts spoiled bags back on their batches.
- `app/Domain/Order/Support/{StatusUndoPlan,UndoQuestion}.php`.
- `app/Domain/Order/DTOs/{UndoAnswers,UndoContext}.php`.
- `app/Domain/Order/Exceptions/{OrderStatusUndoRefused,UndoNeedsAnswers}.php`.
- `app/Domain/Order/Events/{OrderStatusUndone,OrderScrapReversed}.php`.
- `app/Application/Api/V1/Controllers/OrderStatusUndoController.php`.
- `app/Application/Api/V1/Requests/Order/UndoOrderStatusRequest.php`.
- `app/Domain/Notification/Definitions/OrderStatusWasUndone.php`.
- `app/Domain/Notification/Listeners/NotifyWhenOrderStatusIsUndone.php`.
- `app/Domain/Investor/Listeners/ReversePurchaseWhenScrapIsReversed.php`.
- Migrations `2026_11_30_100000_*` (`undoes_transition_id` and `effects`, plus linking past undos)
  and `2026_11_30_100100_*` (the permission).
- Tests: `tests/Feature/Orders/OrderStatusTransitionEffectsTest.php` and `OrderStatusUndoTest.php`.

**Backend, changed:**
- `ChangeOrderStatus`: records `effects` on every move. Recording only; no behaviour change.
- `RecordStatusTransition`: optional `effects` and `undoes` parameters.
- `Order`: `liveTransitions()` and `liveMoveInto()`, which `statusBeforeDelivery()` and
  `statusBeforeCancellation()` now use.
- `UndoOrderDelivery`, `UnsettleOrder`, `ReinstateCancelledOrder`: link their history row.
- `GuardShelfCovers`: a new non-throwing `refusal()`.
- `ShortageRevision::Undone`, plus `SyncShortagesFromOrder::withdrawUndoneArrivals()`.
- `CarrierService::carrierReportedDelivery()`.
- `ShortageService::hasPurchasesForOrder()`.
- `InventoryService::scrapMovementIdsForOrder()`.
- `PostDealStockPurchases::reverseForMovement()`.
- `NotificationType`, `PermissionName`, the audit labels and hidden attributes,
  `AppServiceProvider`, `routes/api.php`.
- Tests updated: `PushPreferenceTest` (9 group types) and `OrderArchiveResourceTest` (new offered
  keys).

## Next steps

1. **Re-run the full backend suite** before anything else, then commit if it's green.
   - Commit only if the owner asks.
   - English Conventional Commits. No `Co-Authored-By` trailer (see the memory note).
   - Name each file in `git add`, because several sessions share this working tree.
   - Suggested split: `feat(orders): record what each status move did` for Phase 1, then
     `feat(orders): undo an order's current status one step` for Phase 2.
2. **Phase 3 in `frontend/`**, after the owner approves it:
   - The order model gets `undoStatusTo` and `undoStatusToLabel`.
   - `api_endpoints.dart` gets the `undo-status` endpoint.
   - The repository, use case and `order_detail_cubit` get `previewUndo` and `undoStatus`.
   - [undo_order_step_dialog.dart](../../frontend/lib/features/orders/presentation/widgets/undo_order_step_dialog.dart)
     grows the effects list, the warnings and the questions. Question kinds are `number` (with
     `unit` and `max`), `choice` (with `options`) and `yes_no`. Errors arrive under `answers.*`.
   - `order_detail_page.dart`: one «تراجع إلى «X»» button replaces the reinstate, unsettle and
     undo-delivery buttons (decision 11). The old endpoints stay for older app versions.
   - `app_permission.dart` gets a copy of `orders.status.undo` (label «التراجع عن حالة الطلبية خطوةً إلى الوراء»).
   - The notification type `order.status_undone` may need an icon or route mapping in the app;
     check how `order.status` is handled there.
   - Find the Dart test `order_resource_contract_test.dart`, which keeps its own allowlist of
     OrderResource keys, and add the two new keys.
   - **Ask the owner to run build_runner with `--build-filter`.** It stalls when launched from
     Bash. Revert any unrelated `.freezed.dart` changes it produces.

## Known gaps and risks

- **Pairing scrap entries with their stock movements:** `ReverseScrapLoss` matches the n-th scrap
  entry to the n-th `ScrapLoss` movement on the order. That holds because `RecordScrapLoss` writes
  both in order. A mismatch is refused by name.
- **Printed bags recorded as scrap on undo (D13):** they are drawn again first-in-first-out after
  the whole draw returns. Usually that takes the same deal batch, but not always.
- **Shortage arrivals:** withdrawing «وصلت من الطلبية» rows only drops whole rows (newest first). A
  row larger than what remains is kept, and the requirement grows instead.
- **Older moves with no `effects`:** stock draws, costs and money are inferred within a 10-second
  window. Shortage moves and the walk-back from «عربون مدفوع» are refused as «حركة قديمة».
- **Notifications already sent can't be recalled.** Profit already paid out in a closed investor
  period isn't clawed back; that gap predates this work.
- **The plan doc §7 was wrong once:** the old undo-delivery endpoint *does* refuse
  Nawris-reported deliveries, in the controller. Corrected in §2 and §8. The new button allows it
  with a warning (D18).
- **Not covered by tests:** the plain-bag partial delivery refused for a short shelf (it relies on
  `GuardShelfCovers`, which has its own tests), and the «جاري التوصيل» refusal while a parcel is open.

## Environment notes for this repo

- PHP: `/c/Users/ONYX/.config/herd/bin/php84/php.exe`.
  - Full suite: `php.exe -d memory_limit=2G vendor/bin/phpunit` from `backend/`. It takes 13–47
    minutes, so run it in the background.
  - **Never run two suites at once, and never edit files while a suite runs.**
- **Business code may not use `try/catch`** (`ErrorHandlingTest`). Throw a `DomainException`, or
  return the refusal.
- **Lazy loading is disabled.** Eager-load relations such as `orderItem.variant.stockItem`.
- **Scope Pint to changed paths only.** Edit files with the Edit tool, not `php -r` or sed.
- Flutter: `/c/Users/ONYX/dev/flutter/bin/flutter.bat`. Check with `dart analyze <paths>` only; never
  `dart format` existing files.
- **The owner reads English.** Repo docs are in Arabic. Code comments are English only.
