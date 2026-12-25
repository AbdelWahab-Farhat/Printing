# Order bundles list redesign — plan

**Goal:** build version A of the bundles list in the staff app.
**Spec:** [2026-12-25-order-bundles-list-redesign-design.md](../specs/2026-12-25-order-bundles-list-redesign-design.md)
**Constraints:** Flutter app only. English comments. Colours from the scheme and `bundleTone`. Icons
from `AppIcons`, without editing it (another session has it open). Tests first.

### Task 1: the list takes the bundle back
Files: `order_bundles_cubit.dart`, `order_bundles_page.dart`, their two tests.
- [x] `void takeBack(int id, OrderBundle? bundle)`: null removes the row, otherwise it is replaced.
- [x] `bool belongs(OrderBundle item)` follows the filter rule in the spec.
- [x] `_open` uses `pushForResult<BundleHandBack>`; `stale` refreshes, null does nothing.

### Task 2: the ring
Files: `bundle_readiness_ring.dart` (new), `bundle_readiness_ring_test.dart` (new).
- [x] `BundleReadinessRing({required BundleReadiness? readiness})` over
  `BundleRingPainter({segments, filled, color, track})`.

### Task 3: the row
Files: `bundle_row.dart`, the page test.
- [x] Ring, two lines, money, borderless card. Fits 320 wide, and text at twice its size.

### Task 4: the filter bar
Files: `bundle_filter_bar.dart` (new), `order_bundles_page.dart`, the page test.
- [x] `BundleFilterBar({required BundleFilter selected, required ValueChanged<BundleFilter> onSelected})`.
- [x] As wide as the search box; moves at once while a reply is pending; still with reduced motion.

### Task 5: check
- [x] Bundle and order tests, `dart analyze`, `dart format`, and a rendered picture in dark and light.
