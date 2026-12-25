# Order bundles list: a calmer page — design

Date: 2026-12-25. **Approved by the owner (version A, soft cards).** Mockup:
[claude.ai](https://claude.ai/artifact/D5LH9SVd6S45uvhZneMwj7). Replaces the look of "List page" in
[ORDER-BUNDLES-READINESS-DESIGN.md §6](../../order-bundles/ORDER-BUNDLES-READINESS-DESIGN.md).

## Why

The owner asked for the page to look smooth. Three things stood in the way: the filter chips sat
centred, out of line with the search box and the cards; the loudest thing on each row was the
"Remaining" pill while readiness, the reason for the page, was its smallest text; and coming back
from a bundle replaced the whole list with placeholders and threw it to the top.

## Goals

- **Ring** in place of the icon tile: one segment per order that counts, filled for each ready one,
  in the readiness colour. A tick in the middle once the bundle is ready or delivered.
- **Two lines:** code and customer, then the readiness label. The order count is drawn only when it
  differs from the number of orders that count (a cancelled one), or when readiness is missing.
- **Money** as a plain figure over «المتبقي», written with `.grouped`. Nothing left to pay on a
  bundle that costs something reads «مدفوعة بالكامل». A bundle that costs nothing shows no money.
- **Filters** in one bar as wide as the cards, with a highlight that slides to the choice at once,
  also while an earlier answer is still on its way.
- **Back from a bundle** only its row changes: updated, taken off when deleted or no longer under
  the chosen filter. No request, and the list keeps its place.

## Non-goals

No server change. No change to the search box (every list shares it), the readiness rule, its
colours or labels, the bundle page, or `PagedListView`.

## Rules

- A row under a filter follows the server's `state` rule: open = not ready, partly ready or ready;
  not ready = not ready or partly ready; ready = ready. A missing or unknown state stays.
- The bundle page left with a move unanswered (`stale`) means the list reads itself again, as the
  orders lists do. A page that never loaded hands nothing back, and the list stays as it is.
- Only the highlight moves, by offset. With reduced motion it jumps and no ticker runs.
- A ring of more than 12 orders is drawn as one unbroken arc: the gaps would eat the segments.

## Approaches

- **A, soft cards (chosen by the owner):** borderless filled cards, in line with the rest of the app.
- **B, one continuous list:** hairlines and no cards. Fits slightly more rows, looks like no other page.
