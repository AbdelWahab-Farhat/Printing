# Instant-sale prices on the home screen — handover

**Status (2026-12-02):** **all six build steps (§6) are done, not committed.** What was built is
written up in [INSTANT-PRICES-PLAN.md](INSTANT-PRICES-PLAN.md); this file stays as the working
notes. The migration has **not** been run on the local dev DB, which was only read, never written.

Notes from step 1:
- Routes: `GET instant-sale/prices`, `POST instant-sale/prices/{product}/acknowledge` (both
  `can:instant_orders.create`). `meta` is `{branch: {id,name}|null, warehouse: {id,name}|null}`.
- Cross-context reads added: `CatalogService::priceTierHistory()`, `AuditService::creatorsOf()`.
- `PricingUnit::priceLabel()` gives «سعر الكيلو» / «سعر القطعة».
- `previous` (header) is the range of the last-seen prices of the current sizes; the app decides
  how to draw it when only some sizes changed.
- The acknowledge action records revisions first, so a change nothing has recorded yet still
  gets a 409.
- `InstantPricesChanged` is dispatched only for live changes, never for the rebuilt history.
  Nothing listens to it yet (step 3).
- Decision 3 vs §4.4: the baseline is the revision standing when the employee joined, so someone
  hired *between* the 32 → 36 change and launch sees nothing struck. That is the §4.4 rule; the
  owner's wording ("every current employee") would differ only for those people.

**Environment:** local development (`APP_ENV=local`, DB `printing_bags`). Tests run on
`printing_bags_test`. Do not migrate the local dev DB without asking. Do not commit unless asked.

---

## 1. Source material

- Spec: `C:\Users\ONYX\Desktop\New folder (3)\task.md` (Arabic, 14 sections, 26 acceptance tests).
- 13 mockups in the same folder. Mapping:

| File (prefix) | State |
|---|---|
| `1334033e` | Full home, single price 36 — **the reference design, correct RTL** |
| `39c1c271` | Single price 36 + «تم الاطلاع على السعر الجديد» button |
| `fa8b94d4` | Single price, no alert |
| `ce194660` | 32 struck → 36, alert «تم تحديث السعر» |
| `3aadae81` | Per-size prices, range 36–42 |
| `ebede83d` | One size changed (Extra 36 → 40), yellow-bordered size |
| `e18d0f5b` | Three sizes changed, 34–42, alert «تم تحديث أسعار 3 مقاسات» |
| `4625810e` | Prices unified (36–42 struck → 36), alert «تم توحيد أسعار المقاسات» |
| `90f92e6b` | Several items, one folded, one open |
| `b499c5ce` | «صنف جديد» badge |
| `eb11d544` | «مقاس جديد» (Jumbo 60×70) |
| `c18a984b` | «متوفر» / «غير متوفر» per size |
| `440265565` | «تغير السعر أثناء إنشاء الطلب» dialog (old struck, new, «اعتماد السعر الجديد», «العودة لمراجعة الطلب») |

**Only `1334033e` has the RTL layout the spec asks for.** The other 12 are mirrored (price on the
right, sizes start with Extra on the right, dimensions as 35×25). Build from `1334033e` and the
spec; take only content and states from the others. Sizes right-to-left: صغير، متوسط، كبير،
إكسترا; dimensions width×height as 25 × 35. No mockup exists for the offline state or the admin view.

## 2. Owner decisions (2026-12-02)

1. **Counter cards under the button: only «جديدة» and «تم الاستلام»**, count centred under the
   title (spec §3, mockups). This replaces the four statuses + «متأخرة» from the 2026-11-29
   decision in INSTANT-ORDERS-PLAN.md §11 for the counter-staff home. Keep the card tap behaviour.
2. **Quantity tiers:** the home shows each size's **first tier** (lowest `min_quantity`); when a
   size has more than one tier, prefix «يبدأ من».
3. **Who sees 32 struck at launch:** every current branch employee. Anyone added later starts from
   the current price, nothing struck.
4. **Employee with several branches:** availability comes from the **first** selling branch
   (`BranchAccess::sellingBranchesFor`), with a way to switch later.
5. **Admin view:** a simple "seen / not seen" section on the product page in the staff app,
   for the latest price change: each branch employee, seen (with time) or not seen yet, and a
   count. Placeholder until a real design arrives.

## 3. What the code has today (verified)

- Instant orders are built (INSTANT-ORDERS-PLAN.md). Eligibility: `App\Domain\Order\Support\InstantSaleEligibility`
  (`eligibleProducts()` returns products with only their eligible sizes; does **not** filter on
  stock, which is what §7.4 needs).
- Picker endpoint: `InstantOrderController::products` (`GET instant-orders/products?branch_id=`),
  resource `InstantProductResource` (no width/height today).
- Prices: `product_price_tiers` (`min_quantity`, `unit_price`, decimal:3), one or more per size,
  `Auditable` + `SoftDeletes`. `ProductVariant::priceTierFor($qty)`; quoting via
  `CatalogService::quote()`.
- **`SyncProductVariants` deletes every tier and creates it again on every product save**, even when
  nothing changed. So diffing the audit log is noisy — hence a dedicated revisions table.
- **Old tiers are soft-deleted, so history is rebuildable with real times.** Local DB, product 7
  «أكياس شحن - سادة»: 32 (Aug 23) → 32/35/37/40 (Aug 25) → 32 (Aug 27) … current 32 on all four
  sizes, one tier each from 1 kg. Production presumably holds 36 (not checked).
- Tier creators are in `activity_log` (`subject_type = 'product_price_tier'`, `event = 'created'`,
  `causer_id`).
- «أكياس شحن - مطبوعة» has `is_instant_sale = true` but eligibility drops it (printed). Fine.
- Price writers: `CatalogService::create/update/setActive`, category update/activation/delete,
  `pointVariantsAtStockItem`. Stock-item unit changes (Inventory) also affect eligibility.
- `UpdateProduct` runs in a transaction but does **not** lock the product row (only updates it if
  dirty).
- **Editing an instant order re-prices a kept line when its quantity changes**
  (`SyncOrderItems` → `AddOrderItem::reprice`). So the price check must cover edits too.
- `CreateInstantOrder` loads products **before** the transaction (eligibility), then
  `CreateOrder` prices lines inside it via `AddOrderItem` → `CatalogService::quote`.
- Failures render via `bootstrap/app.php` → `ApiEnvelope::fail($message, $code, $errors)`, which
  has **no way to return `data`** today.
- Notifications: add a `NotificationType` case + a `Definitions/` class (`GroupNotification`,
  `OneSwitch`, `NotificationAudience::permission(...)`), publish from a queued `$afterCommit`
  listener with `PendingNotification::about(...)`. Example: `NotifyWhenOrderEntersShortage`.
- Events are registered with `Event::listen` in `AppServiceProvider` (~line 214).
- Rules: `backend/RULES.md` (test first, AAA; no try/catch in `app/`; every model `Auditable` +
  `SoftDeletes` + an `AuditSubject` case — enforced by `ModelConventionsTest`; forward-only
  migrations; partial unique indexes `WHERE deleted_at IS NULL`; Catalog must never import Order —
  use a domain event). Root `CLAUDE.md`: comments in **English**, user strings Arabic.
- Test helpers: `tests/Support/SellsAtTheCounter.php` (`counterBranch`, `plainProduct`,
  `stockUp`, `branchEmployee` with role «موظف الفرع», `headersFor`, `sale`).
- App: home board widget `frontend/lib/features/home/presentation/widgets/instant_board_section.dart`;
  instant order feature in `frontend/lib/features/instant_orders/`.

## 4. Backend design (settled)

### 4.1 Tables (one migration, reversible)

- `instant_price_revisions`: `id`, `product_id` (FK), `snapshot` jsonb, `is_initial` bool default
  false, `changed_by` nullable FK users (null on delete), timestamps, `softDeletes()->index()`,
  index `(product_id, id)`.
- `instant_price_acknowledgements`: `id`, `user_id`, `product_id`, `instant_price_revision_id`,
  `acknowledged_at`, timestamps, soft deletes; **partial unique** `(user_id,
  instant_price_revision_id) WHERE deleted_at IS NULL`; index `(user_id, product_id)`.
- Models in `App\Domain\Order\Models` (`InstantPriceRevision`, `InstantPriceAcknowledgement`),
  `Auditable` + `SoftDeletes` + factories + `AuditSubject` cases (value, class map, Arabic label).
  No fillable server fields; force-fill.

### 4.2 Snapshot (`Order/Support/InstantPriceSnapshot`)

From an eligible product (eligible sizes only), ordered by `sort_order`, id:
`{unit, sizes: [{id, label, width_cm, height_cm, price (first tier, string 3dp), tiered (bool)}]}`.
Compared by a normalised fingerprint. Price uniform ⇔ all size prices equal.

### 4.3 Recording revisions (`Order/Actions/RecordInstantPriceRevisions`)

- Under `pg_advisory_xact_lock(hashtext('instant-price-revisions'))` in a transaction.
- For each eligible product: if no revision, or latest snapshot ≠ current → insert a revision
  (`changed_by` = actor or null).
- **First ever run (table empty):** for each product, **rebuild history from soft-deleted tiers**
  instead of recording only "now": cluster tier `created_at` values per product into saves
  (gap ≤ 5 s), evaluate active tiers at each cluster end `t` (`created_at <= t AND (deleted_at IS NULL OR deleted_at > t)`),
  build a snapshot (current labels/dimensions), collapse consecutive identical snapshots, insert
  with `created_at = t`, `changed_by` from `activity_log` (tier `created` causer) when found. The
  first one is `is_initial = true`. If the last rebuilt snapshot ≠ current, append current.
  No invented times (spec §11).
- A product with no revision while the table is **not** empty = newly enabled → not initial
  (shows «صنف جديد»).
- After inserting non-initial revisions, dispatch `Order\Events\InstantPricesChanged(revisionIds,
  actorId)`.
- Triggers:
  - **Catalog event** `Catalog\Events\CatalogueChanged(?int actorId)`, `ShouldDispatchAfterCommit`,
    dispatched from the `CatalogService` writers listed in §3 (actor = `Auth::id()`, as `Auditable`
    already does). Listener `Order\Listeners\RecordInstantPricesWhenCatalogueChanges` (sync).
  - **Safety net:** the board endpoint calls the action before reading (covers stock-item unit
    changes and anything missed).
- `UpdateProduct`: lock the product row (`lockForUpdate`) at the start of its transaction.

### 4.4 What an employee last saw (`Order/Support/InstantPriceBaseline`)

Per product: the highest acknowledged revision; else the latest revision with `created_at <=
user.created_at`; else the first revision if `is_initial`; else none (whole product is new).
This gives decision 3 with no seeded rows: staff hired before the 32 → 36 change see it struck.

### 4.5 Board endpoint — `GET instant-sale/prices` (`can:instant_orders.create`)

Optional `branch_id` (must be one of the user's selling branches); default first selling branch;
none → availability null. Per product:
`id, name, unit, unit_label (سعر الكيلو / سعر القطعة), revision_id, is_new, price {min,max},
previous {min,max}|null, alert|null, needs_acknowledgement, sizes[{id, label, width_cm, height_cm,
price, tiered, previous_price|null, is_new, available_quantity|null, is_available}]` +
`meta.warehouse`.

- Compare current snapshot with the baseline snapshot. Changed size = same id, different price.
- `previous` (header) only when something changed; `previous_price` per size only for changed sizes.
- Alerts: uniform→uniform changed «تم تحديث السعر»; range→uniform «تم توحيد أسعار المقاسات»;
  otherwise by count: 1 «تم تحديث سعر مقاس واحد», 2 «تم تحديث أسعار مقاسين», 3–10 «تم تحديث
  أسعار N مقاسات», 11+ «… N مقاساً».
- Price back to what the employee last saw → no alert, nothing struck (§5.4).
- `needs_acknowledgement` when there is a price change, a new size or a new product.
- Stopped sizes/products are simply absent (eligibility); out-of-stock sizes stay with price.

### 4.6 Acknowledge — `POST instant-sale/prices/{product}/acknowledge` `{revision_id}`

`Order/Actions/AcknowledgeInstantPrices`: lock the user row, refuse with **409**
`InstantPriceRevisionOutdated` if `revision_id` ≠ the product's latest revision (returns nothing
stale; the app refetches), else `firstOrCreate` the ack. Idempotent.

### 4.7 Price check on create and edit (§9)

- Optional `items.*.expected_unit_price` (numeric) on store and update requests
  (`StoreInstantOrderRequest::lineRules`). Optional keeps older app builds working.
- `InstantOrderData::expectedPrices()` → index ⇒ ?string.
- Inside the transaction: lock the products `FOR SHARE` (`sharedLock`), reload with
  `InstantSaleEligibility::RELATIONS`, quote every line with `CatalogService::quote`. Create:
  check every line that sent a price. Edit: check new lines and kept lines whose quantity
  changed. Any mismatch → **409** `InstantPriceChanged` (nothing written) with `data`:
  `lines[{index, product_id, product_variant_id, product_name, size_label, quantity,
  expected_unit_price, unit_price, line_total}]`, `subtotal`.
- Needs a small infra change: new interface `App\Support\Exceptions\ProvidesApiFailureData`
  (`failureData(): array`), `ApiEnvelope::fail(..., ?array $data = null)`, and the
  `ProvidesApiFailure` renderer in `bootstrap/app.php` passing it.
- Past orders keep their prices (already true).

### 4.8 Notification

`NotificationType::InstantPriceChanged = 'instant_sale.price_changed'`, definition
`InstantPriceWasUpdated` (`GroupNotification`, `OneSwitch`, group permission
`CreateInstantOrders`, audience = that permission, `notifiesCauser() = false`, route `/`, icon
`announcement`, label «تحديث سعر البيع الفوري»). Body: «أكياس شحن سادة: 32 ← 36 د.ل للكيلو» for a
uniform change, else the alert sentence. Queued `$afterCommit` listener
`NotifyWhenInstantPricesChange` on `InstantPricesChanged`, payload frozen from the revision and
its predecessor, `dedupeKey = 'instant_price:'.$revisionId`. Note: INSTANT-ORDERS-PLAN.md §12 said
no staff pushes for the instant *order* flow; this is a different notification.

### 4.9 Admin view — `GET products/{product}/instant-price-acknowledgements` (`can:products.view`)

Latest revision (time, who, summary vs the previous revision) and every active user holding
`instant_orders.create`: `status` = `seen` (with `seen_at`) / `not_seen` / `not_required`
(their baseline is already the latest, e.g. hired after), plus counts.

### 4.10 Controller and routes

`InstantPriceController` (`board`, `acknowledge`, `acknowledgements`). Routes next to the instant
order group in `routes/api.php` (~line 546). Run `php artisan scramble:analyze`.

### 4.11 Backend tests (`tests/Feature/InstantPrices/`)

Cover spec §12 tests 01–26 that are server-side, especially: history rebuild from soft-deleted
tiers; baseline by hire date; per-employee isolation (03/04/05); single/multiple size changes and
decreases (08–10); unify (11); several changes before acknowledging (12); back to the seen price;
new product/size (13); stopped size absent (14); out of stock keeps price (15); stale
acknowledgement 409 (22); idempotent acknowledgement; price changed during create and during edit
(18) with nothing written; old orders untouched (19); branch employee cannot edit prices (20);
notification audience; admin view statuses; `ModelConventionsTest`; `ErrorHandlingTest`.
Then re-run `tests/Feature/InstantOrders`, `tests/Feature/Products*`, notifications and audit tests;
the full suite once in the background (~13 min, never two at once).

## 5. App design (settled, not started)

- New home section «البيع الفوري» replacing `InstantBoardSection` for counter staff, per mockup
  `1334033e`: header with bolt icon; foldable item cards (first always open; auto-open on unread
  change or per-size prices); size grid wrapping after 4, RTL; yellow alert, struck previous price,
  yellow border on changed sizes, «غير متوفر» in the error colour, «صنف جديد» / «مقاس جديد»
  badges; «تم الاطلاع على السعر الجديد» per item (stays on failure, retry); one full-width
  «إنشاء طلب فوري»; two counter cards «جديدة» (right) and «تم الاستلام» (left), count under the title.
- Refetch on app open, return to home, and on the `instant_sale.price_changed` push; retry button.
- States: skeleton on first load (no fake prices); empty → message + create disabled; offline →
  last saved prices + «الأسعار قد لا تكون محدثة», create disabled until the server answers.
- Instant order form: send `expected_unit_price` per line; on 409 show the mockup `440265565`
  dialog, keep all input; «اعتماد السعر الجديد» resends with the new prices; «العودة لمراجعة
  الطلب» returns to the form. Unacknowledged changed item → show the new price and confirm first.
- Product page (admin): «الاطلاع على الأسعار» section from §4.9.
- Workshop managers (`orders.manage`) keep their tabs layout; only the counter-staff home changes,
  unless the owner says otherwise.
- Follow `frontend/RULES.md` (not read yet), add to `app_permission.dart`/`api_endpoints.dart`/
  `injector.dart` as needed, rebuild freezed with filtered `build_runner`, scoped `dart analyze`,
  targeted `flutter test`.

## 6. Build order

1. Backend: migration, models, snapshot, revisions (with history rebuild), baseline, board,
   acknowledge — tests first.
2. Backend: price check on create/edit + failure `data` in the envelope.
3. Backend: notification, admin endpoint, catalogue event wiring, `UpdateProduct` lock.
4. App: home section and its states.
5. App: instant order form 409 dialog, product page acknowledgement list.
6. Docs: fold this into a plan doc; update INSTANT-ORDERS-PLAN.md §11 for decision 1.

## 7. Open after build

- Production check: confirm the 32 → 36 change is in production's soft-deleted tiers; if it is not,
  the owner records it (spec §11) — no invented times.
- The local dev DB still has 32; `php artisan migrate` there needs the owner's approval.
- Reverb live refresh skipped in favour of the push; add later if needed.
