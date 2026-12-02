# Instant-sale prices on the home screen — plan

**Source:** the owner's spec (`task.md`, Arabic, 14 sections, 26 acceptance tests) and 13 mockups,
plus the owner's decisions of 2026-12-02. The working notes are in
[INSTANT-PRICES-HANDOVER.md](INSTANT-PRICES-HANDOVER.md).
**Status (2026-12-02):** built (server and staff app), tested, **not committed, not migrated**.

## 1. What it is for

The shop changed the instant-sale price and counter staff kept quoting the old one. Now the counter
employee's home shows the prices the instant order is priced from, strikes through what changed
since *that employee* last looked, asks them to confirm reading it, tells them by push, and refuses
an order sent at a price that is no longer the price.

## 2. Owner decisions (2026-12-02)

1. Under «إنشاء طلب فوري», only «جديدة» and «تم الاستلام», the count centred under the title.
   Replaces the four statuses and the late card **for counter staff**; workshop managers
   (`orders.manage`) keep their tabs. Cards still open their orders.
   **Added later on 2026-12-02:** managers who sell instantly see the price cards too, alone,
   above their own «طلب فوري» and board (the spec only speaks of branch staff; this is the
   owner's call).
2. Each size shows its **first quantity tier**; «يبدأ من» when it has more than one.
3. **Who sees 32 struck at launch:** whoever was employed before the change. Anyone added later
   starts from the current price. *(Built as the handover's §4.4 rule: the baseline is the revision
   standing when the account was made. Someone hired between the 32 → 36 change and launch sees
   nothing struck — confirm with the owner if that matters.)*
4. An employee with several branches: availability comes from the **first** selling branch;
   `branch_id` switches it.
5. Admin view: a simple «الاطلاع على الأسعار» section on the product page (seen with time / not
   seen / not required, and counts). Placeholder until a real design.

## 3. Server

### 3.1 Data

- `instant_price_revisions` — one row each time what the counter sells a product at really
  changes: a frozen snapshot (`unit`, and per eligible size its label, dimensions, first-tier
  price and whether it is tiered), `is_initial`, `changed_by`. A save that moves no price writes
  nothing; a renamed size or a new quantity break is not a price change.
- `instant_price_acknowledgements` — «تم الاطلاع»: user, product, revision, `acknowledged_at`.
  Partial unique `(user_id, instant_price_revision_id) WHERE deleted_at IS NULL`.
- Both audited and soft-deleted, with `AuditSubject` cases and Arabic column labels.

### 3.2 Recording revisions (`RecordInstantPriceRevisions`)

- Runs after every catalogue save (`Catalog\Events\CatalogueChanged`, dispatched after commit from
  `CatalogService`: product create/update/activation, category update/activation/delete, pointing
  sizes at a stock item) and, as a safety net, before the home screen, an acknowledgement and the
  admin view read anything.
- One writer at a time under `pg_advisory_xact_lock`.
- **First run rebuilds history** from the soft-deleted price tiers: tier creation times clustered
  into saves (≤ 5 s apart), prices read as they stood at the end of each save, identical
  neighbours collapsed, real times kept, the author taken from the audit trail. Nothing invented.
- A change found by the safety net with no actor is credited to whoever created the newest tier.
- Live changes (never the rebuilt history) dispatch `InstantPricesChanged` after commit.
- `UpdateProduct` locks the product row first, so a price save and an order being priced at the
  old price never interleave.

### 3.3 What an employee last saw (`InstantPriceBaseline`)

The later of: the newest revision they acknowledged, and the revision standing when their account
was made (the initial one if they predate all history). None means the whole product is new to
them.

### 3.4 Endpoints

| Endpoint | Guard | What |
|---|---|---|
| `GET instant-sale/prices?branch_id=` | `instant_orders.create` | Every eligible product: `price {min,max}`, `previous`, `alert`, `is_new`, `needs_acknowledgement`, `revision_id`, `unit_label`, sizes with `price`, `tiered`, `previous_price`, `is_new`, `available_quantity`, `is_available`. `meta.branch`, `meta.warehouse` (null without a selling branch). |
| `POST instant-sale/prices/{product}/acknowledge` `{revision_id}` | `instant_orders.create` | Idempotent. **409** when `revision_id` is not the latest — prices changed again. |
| `GET products/{product}/instant-price-acknowledgements` | `products.view` | Latest change (time, author, price, previous, summary), counts, and each employee granted `instant_orders.create` by a role or directly: `seen` / `not_seen` / `not_required`. Administrators who hold it only through the gate are left out. |

Alerts: «تم تحديث السعر» (one price before and after), «تم توحيد أسعار المقاسات», «تم تحديث سعر
مقاس واحد», «… مقاسين», «… N مقاسات» (3–10), «… N مقاساً» (11+). A price back to what the employee
saw is no change.

### 3.5 Price check on create and edit

- Optional `items.*.expected_unit_price` on `POST instant-orders` and `PUT instant-orders/{order}`
  (older app builds still work).
- Inside the write transaction the products are locked `FOR SHARE` and every line quoted through
  `CatalogService::quote`. Create checks every line that sent a price; edit checks new lines and
  kept lines whose quantity moved (the only ones re-priced). A mismatch is **409** «تغيّر السعر
  أثناء إنشاء الطلب», nothing written, with `data.lines` (every line at its current price, `changed`
  flag) and `data.subtotal`.
- New infrastructure: `ProvidesApiFailureData` and `ApiEnvelope::fail(..., $data)` — a failure can
  now carry `data`.
- Orders already taken keep their prices.

## 4. Staff app

- **Home:** for workshop managers who sell instantly, the price cards alone above their own
  board. For counter staff, «البيع الفوري» per mockup `1334033e` — product cards (first open,
  others folded, any with something to read or with prices by size opens itself), range or single
  price, struck previous, yellow alert, sizes four to a row with width × height never mirrored,
  «يبدأ من», «صنف جديد» / «مقاس جديد», «غير متوفر», «تم الاطلاع على السعر الجديد» (stays on failure;
  a 409 re-reads), one «إنشاء طلب فوري», and the two counters.
- **States:** skeleton on first load; empty message; offline shows the last saved prices (kept per
  employee on the phone) with «الأسعار قد لا تكون محدثة» and a retry; creating an order waits for
  confirmed prices.
- **Refresh:** on opening the home, coming back to the front, pull-to-refresh, and any push that
  arrives while the app is open (the push carries no type to switch on).
- **Order form:** each line sends the price it was shown; a 409 opens the «تغير السعر أثناء إنشاء
  الطلب» sheet (mockup `440265565`) — «اعتماد السعر الجديد» sends again at the new prices,
  «العودة لمراجعة الطلب» keeps everything typed. A product on the order with an unread change is
  shown and confirmed first, and counts as read.
- **Product page:** «الاطلاع على الأسعار» for products on instant sale.

## 5. Notification

`instant_sale.price_changed`, «تحديث سعر البيع الفوري», to everybody holding
`instant_orders.create` (not the person who changed it), queued after commit, one per revision.
Body: «أكياس شحن سادة: 32 ← 36 د.ل للكيلو»; one size: «… — إكسترا: 36 ← 40 …»; several: the alert
sentence; a new product «… صنف جديد — 45 د.ل للكيلو»; a new size «… مقاس جديد — جامبو». A change
nobody needs to read (a size taken off sale) sends nothing. Opens the home.

## 6. Tests

- Server: `tests/Feature/InstantPrices/` (board, history, acknowledge, price check on create and
  edit, notification, catalogue wiring, admin view) and `tests/Unit/InstantPriceAlertTest.php`.
- App: `test/features/instant_prices/` (cubit, section, readers view) and
  `test/features/instant_orders/instant_order_price_check_test.dart`.
- Not tested on a device (frontend RULES: the owner tries it on the phone).

## 7. Still open

- **Migration:** `php artisan migrate` on the local dev DB needs the owner's approval; production
  deploys it as usual.
- **Production history:** check that production's soft-deleted tiers hold the 32 → 36 change. If
  not, the owner records it (spec §11) — no invented times.
- Decision 3 nuance above (§2).
- Reverb live refresh skipped in favour of the push; add later if needed.
- The admin view is a placeholder until a real design.
