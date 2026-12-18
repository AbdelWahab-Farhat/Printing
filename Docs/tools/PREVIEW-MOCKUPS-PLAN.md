# Preview mockups Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or
> superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`)
> syntax for tracking.

**Goal:** Preview items managed on the server (add/edit/delete/reorder with image and print area),
read by both apps' design preview, plus real-cm size control and one-ink recoloring of the design.

**Architecture:** A new Laravel `Preview` domain (table `preview_mockups`, public-disk images,
billboard-style CRUD + a client read route). In both Flutter apps, `PreviewMockup` (from JSON)
replaces `enum BagType`; geometry (`DesignPlacement`, `BagPreviewPainter`) keeps its math. Size
and ink are pure functions on top, wired into the existing preview page. The staff app gets a
management list and a form with a ratio-locked face-box editor.

**Tech Stack:** Laravel 12 / PHP 8.4, PHPUnit, Spatie permission; Flutter, freezed/json_serializable,
flutter_bloc, Dio, dartz `Either`, get_it (`sl`), go_router.

**Spec:** [PREVIEW-MOCKUPS-DESIGN.md](PREVIEW-MOCKUPS-DESIGN.md). Read it before your task; section
numbers below (§n) point into it.

## Global Constraints

- **Never `git commit`, never create a branch.** Leave every change uncommitted. Never `git add -A`.
- Code comments and doc comments: **English only**. User-facing strings: **Arabic**, exactly as
  given in the spec/plan.
- Backend tests: `cd backend; php -d memory_limit=1G vendor/bin/phpunit <path>`. Foreground only,
  never two suites at once. **Never run `php artisan migrate`** (tests migrate their own DB).
  Format with `vendor/bin/pint <changed files>`.
- Flutter SDK is not on PATH: use `C:\Users\ONYX\dev\flutter\bin\flutter.bat` and `dart.bat`.
- Codegen: run `dart.bat run build_runner build --delete-conflicting-outputs` **without**
  `--build-filter` (a filtered build deletes every other generated file). Afterwards run
  `git status --short` in that app and restore any generated file you did not mean to change with
  `git checkout -- <path>`. Generated `.freezed.dart`/`.g.dart` files are committed in this repo, so
  keep the ones your change produces.
- Gate for every Flutter task: `flutter.bat analyze lib test` clean (no new issues) and the task's
  tests pass. Follow the app's `RULES.md` (no hard-coded colors in screens, `try/catch` only in
  `safe_request.dart`, `Either<Failure, T>` from repositories/use cases).
- Two apps, two copies: `frontend/` (package `dayaa`, staff) and `frontend-client/` (package
  `dayaa_client`, customer). Tasks say which.
- Multipart booleans are sent as `1`/`0`.
- Numbers from the spec are exact: scale limits 0.25–6, ± factors 0.9/1.1, ink-mode thresholds 5%
  transparent (alpha < 128) and mean luminance > 0.75, luminance weights 0.2126/0.7152/0.0722,
  downsample longest side ≤ 256 px, image max 5 MB, name max 120, sizes ≤ 500 cm, new face box
  covers 60%.

## Review Focus

1. **A mockup image that fails to download** (offline, 404, S3) — the screen must show the
   standard failure for that item, not crash or spin forever; switching to another item still
   works. (Task 4 test `mockup image failure keeps the page usable`.)
2. **Auth header sent to the storage URL** — production media is S3 (`MEDIA_DISK=s3`), which
   rejects foreign `Authorization` headers. Mockup images must be fetched with a Dio that has
   **no auth interceptor and no base URL**. (Task 4 test asserts the injected Dio is used with the
   absolute `image_url`.)
3. **A list reload that removes the selected item** (deleted or switched off in the manage
   screen) — the preview must fall back to the first item, or to the empty state, never keep
   drawing a removed item. (Task 4 test `reload without the selected item selects the first`.)
4. **Typing an out-of-range width** (0, negative, letters, 999) — clamps to the scale limits or is
   ignored; never NaN/infinity in `DesignPlacement`. (Task 5 test `scaleForWidthCm clamps`.)
5. **A fully transparent or empty-visible design** — `suggestInkMode` must answer `darkParts`
   without dividing by zero. (Task 6 test `no visible pixels → darkParts`.)

---

## File map

**Backend (new):** `app/Domain/Preview/{Models/PreviewMockup.php, DTOs/PreviewMockupData.php,
Actions/{UploadPreviewMockupImage, CreatePreviewMockup, UpdatePreviewMockup,
ReplacePreviewMockupImage, DeletePreviewMockup, ReorderPreviewMockups}.php,
PreviewMockupService.php}`; `app/Application/Api/V1/Controllers/PreviewMockupController.php`;
`app/Application/Api/V1/Controllers/Client/PreviewMockupController.php`;
`app/Application/Api/V1/Requests/PreviewMockup/{Store, Update, ReplaceImage, Reorder}PreviewMockup(s)Request.php`;
`app/Application/Api/V1/Resources/PreviewMockupResource.php` + client resource (wherever the
client billboard resource lives); two migrations; `database/factories/PreviewMockupFactory.php`;
`database/seeders/PreviewMockupSeeder.php`; `database/data/preview-mockups/*` (5 images);
tests under `tests/Feature/Api/V1/`.
**Backend (modified):** `app/Domain/Identity/Enums/PermissionName.php`, `routes/api.php`,
`routes/api_client.php`, `database/seeders/DatabaseSeeder.php`.

**Each app, `lib/features/tools/` (new):** `models/preview_mockup.dart`,
`models/design_image.dart`, `models/ink_mode.dart`, `models/ink_filter.dart`,
`repositories/preview_mockup_repository.dart` (+ `_impl`), `usecases/get_preview_mockups.dart`,
`usecases/load_mockup_image.dart`, `presentation/viewmodel/preview_mockups_cubit.dart` (+ state),
`presentation/widgets/design_size_controls.dart`, `presentation/widgets/ink_picker.dart`.
**Removed:** `models/bag_type.dart`, `usecases/load_bag_mockup.dart`, `assets/mockups/`.
**Staff only (new):** `models/new_preview_mockup.dart`, `models/face_box.dart`,
`presentation/views/preview_mockups_page.dart`, `presentation/views/preview_mockup_form_page.dart`,
`presentation/widgets/face_box_editor.dart`, `presentation/viewmodel/manage_preview_mockups_cubit.dart`,
`presentation/viewmodel/save_preview_mockup_cubit.dart`.

---

### Task 1: Backend — staff API for preview mockups

**Files:**
- Create: the backend files listed above except the client controller/resource and the seeder.
- Modify: `PermissionName.php`, `routes/api.php`.
- Test: `backend/tests/Feature/Api/V1/PreviewMockupTest.php`

**Patterns to copy:** billboards end to end — `Billboard` model (`Auditable`, `SoftDeletes`,
`#[Fillable]`, `#[UseFactory]`), `UploadBillboardImage`, `CreateBillboard` (transaction,
`created_by` stamped, not fillable), `BillboardController` + `ResponseTrait` (`success`, `created`,
`successMessage`), `BillboardResource::imageUrl()`, `StoreBillboardRequest` (Arabic messages and
attributes), `2026_09_16_110000_create_billboards_table.php`,
`2026_09_16_110100_register_billboards_permission.php`, `tests/Feature/Api/V1/BillboardTest.php`
(`Storage::fake('public')`, permission setup). Reorder: `ReorderProductCategoriesRequest` +
`ReorderProductCategories` + route `PATCH product-categories/order`.

**Interfaces:**
- Produces: table `preview_mockups` (columns §5.1, decimals: cm `decimal(6,1)`/margins
  `decimal(5,1)`/face `decimal(5,4)`); `PermissionName::ManagePreviewMockups =
  'preview_mockups.manage'`; model `App\Domain\Preview\Models\PreviewMockup` with casts to `float`
  for every decimal, scopes `active()` (`is_active = true`) and `ordered()` (`sort_order`, `id`);
  `PreviewMockupService` methods `active(): Collection`, `all(): Collection`,
  `create(PreviewMockupData, UploadedFile, ?int $createdBy): PreviewMockup`,
  `update(PreviewMockup, PreviewMockupData): PreviewMockup`,
  `replaceImage(PreviewMockup, UploadedFile): PreviewMockup`, `delete(PreviewMockup): void`,
  `reorder(list<int> $ids): void`. `UploadPreviewMockupImage(UploadedFile): array` stores under
  folder `preview-mockups` on `config('media.disk')` (the seeder reuses it).
- Routes (all `auth` as the neighbours; names `preview-mockups.*`), **declared in this order**:
  `GET preview-mockups` (no `can:`; active, ordered) · `GET preview-mockups/all` ·
  `PATCH preview-mockups/order` · `POST preview-mockups` · `PATCH preview-mockups/{mockup}` ·
  `POST preview-mockups/{mockup}/image` · `DELETE preview-mockups/{mockup}` — every one except the
  first behind `can:preview_mockups.manage`.
- Resource JSON exactly as §5.4 (`face` nested object, numbers as numbers, `image_width`/
  `image_height` from `width_px`/`height_px`).
- Validation as §5.1. Cross-field checks in the request's `after()` hook, reading the stored value
  for any field not sent on update: printable width ≤ 0 → error on `margin_start_cm`
  «الهوامش أكبر من عرض المنتج»; printable height ≤ 0 → error on `margin_top_cm`
  «الهوامش أكبر من ارتفاع المنتج»; `face_left >= face_right` → `face_right` «إطار وجه المنتج غير صالح»;
  `face_top >= face_bottom` → `face_bottom`, same message. Name unique among non-deleted rows,
  «يوجد صنف بهذا الاسم». Image rules as billboards, `max:5120`.
- Success messages: store «تم إضافة الصنف», update «تم تحديث الصنف», image «تم تحديث الصورة»,
  delete «تم حذف الصنف», reorder «تم حفظ الترتيب».
- Permission migration registers the row, grants nobody (copy billboard migration).

- [ ] **Step 1: Write the failing tests** in `PreviewMockupTest` (Arrange-Act-Assert):
  - `test_any_staff_member_lists_active_mockups_in_order` — 3 rows (sort 2 active, sort 0 active,
    sort 1 inactive) → `GET preview-mockups` as a user with **no** permissions returns 2 ids in
    order [sort 0, sort 2]; JSON has `face.left` as a number.
  - `test_all_includes_inactive_and_needs_the_permission` — 403 without; 200 with 3 rows.
  - `test_creating_stores_the_image_and_returns_the_mockup` — multipart with fake 1200×1200 png,
    width 35, height 45, margins 2/2/2/2, face .27/.25/.72/.82, `is_active` `1` → 201,
    `Storage::disk('public')->assertExists($path)`, `created_by` = actor id,
    path starts `preview-mockups/`.
  - `test_create_validation` (data provider): missing image; `text/plain` file; margins start+end
    = width (→ `margin_start_cm`); top+bottom > height (→ `margin_top_cm`); face_left .8 > right
    .2 (→ `face_right`); face_bottom 1.2 (→ `face_bottom`); duplicate name (→ `name`).
  - `test_a_partial_update_leaves_other_fields_alone` — PATCH `{"is_active": false}` → name, size,
    face unchanged.
  - `test_update_checks_margins_against_the_stored_size` — stored width 30, PATCH
    `margin_start_cm` 15 + `margin_end_cm` 15 → 422 on `margin_start_cm`.
  - `test_replacing_the_image_points_at_the_new_file` — new path ≠ old, both files exist.
  - `test_deleting_soft_deletes_and_hides_from_both_lists`.
  - `test_reorder_rewrites_sort_order` — ids [c, a, b] → sort_order 0,1,2 in that order.
  - `test_write_routes_need_the_permission` (data provider over store/update/image/delete/
    reorder) → 403.
- [ ] **Step 2: Run** `php -d memory_limit=1G vendor/bin/phpunit tests/Feature/Api/V1/PreviewMockupTest.php` — FAIL (routes missing).
- [ ] **Step 3: Implement** migrations, model, factory, DTO (`PreviewMockupData::fromArray(array)`,
  all properties nullable, `toAttributes(): array` returns only the sent ones), actions, service
  (register as the billboard service is registered, if it is), requests, resource, controller,
  routes, permission enum case. Controller doc-blocks in English, like `BillboardController`.
- [ ] **Step 4: Run** the test file — PASS. Run `tests/Feature/Api/V1/BillboardTest.php` too
  (shares route file) — PASS. `vendor/bin/pint` on changed files.

### Task 2: Backend — customer read route

**Files:**
- Create: `app/Application/Api/V1/Controllers/Client/PreviewMockupController.php`, a client
  resource beside the client billboard resource (or reuse the staff one with fields dropped, as
  the client billboard does).
- Modify: `routes/api_client.php` (beside `billboards`, same group).
- Test: `backend/tests/Feature/Api/V1/Client/PreviewMockupTest.php`

**Interfaces:**
- Consumes: `PreviewMockupService::active()` (Task 1).
- Produces: `GET client/preview-mockups` (path as the client `billboards` route resolves) → active,
  ordered, §5.4 JSON **without** `is_active`, `sort_order`, `updated_at`.

- [ ] **Step 1: Tests** (copy auth setup from the client billboard tests):
  `test_customer_gets_active_mockups_in_order` (2 active + 1 inactive + 1 deleted → 2, ordered);
  `test_customer_payload_has_no_management_fields` (`assertJsonMissingPath('data.0.is_active')`,
  same for `sort_order`); `test_guest_is_refused` if the client billboard route requires auth (match
  its behaviour exactly; if billboards are public, assert public).
- [ ] **Step 2: Run** — FAIL. **Step 3: Implement.** **Step 4: Run** — PASS; pint.

### Task 3: Backend — seed today's five bags

**Files:**
- Create: `backend/database/seeders/PreviewMockupSeeder.php`,
  `backend/database/data/preview-mockups/` (copy the 5 files from `frontend/assets/mockups/`:
  `shipping-bag.webp`, `transparent-bag.webp`, `paper-bag.webp`, `handle.jpg`,
  `outer-hand-bag.webp`).
- Modify: `backend/database/seeders/DatabaseSeeder.php` (call it).
- Test: `backend/tests/Feature/Api/V1/PreviewMockupSeederTest.php`

**Interfaces:**
- Consumes: `UploadPreviewMockupImage` (wrap each file as `new UploadedFile($path, $name, $mime,
  null, true)`), `PreviewMockup`.
- Values (from `frontend/lib/features/tools/models/bag_type.dart`, sort_order = enum order 0–4):

| name | file | w×h cm | margins t/b/s/e | today's face L,T,R,B |
|---|---|---|---|---|
| أكياس شحن | shipping-bag.webp | 35×45 | 2/2/2/2 | .27,.27,.72,.80 |
| أكياس شفافة | transparent-bag.webp | 30×40 | 4/2/2/2 | .21,.32,.74,.80 |
| أكياس ورقية | paper-bag.webp | 32×42 | 3/3/2/2 | .32,.29,.68,.60 |
| أكياس يد داخلية | handle.jpg | 30×40 | 5/2/2/2 | .29,.30,.69,.76 |
| حقيبة يد خارجية | outer-hand-bag.webp | 35×40 | 4/2/2/2 | .28,.28,.72,.78 |

- Face correction (§5.5), computed in a private method from today's face and the image's real
  pixel size (`getimagesize`): keep center and width fraction `fw`; `fh = fw·imgW / (imgH ·
  (w_cm/h_cm))`; if the box leaves [0,1] on any side, scale `fw` and `fh` down together about the
  center until it fits. Round to 4 decimals.
- Idempotent by `name` (skip existing). Uses `config('media.disk')`.

- [ ] **Step 1: Tests:** `test_seeds_five_mockups_with_their_images` (`Storage::fake('public')`,
  run seeder → 5 rows, each path exists); `test_running_twice_keeps_five`;
  `test_seeded_faces_match_the_real_ratio_and_stay_inside` — for each row,
  `abs((R−L)·imgW / ((B−T)·imgH) − w/h) < 0.002` and 0 ≤ L<R ≤ 1, 0 ≤ T<B ≤ 1;
  `test_shipping_face_keeps_its_width_and_center` (L .27, R .72, center y .535 ± .0005).
- [ ] **Step 2: Run** — FAIL. **Step 3: Implement.** **Step 4: Run** — PASS; pint.

### Task 4: Staff app — preview reads mockups from the server

**Files (all `frontend/`):**
- Create: `lib/features/tools/models/preview_mockup.dart`,
  `lib/features/tools/repositories/preview_mockup_repository.dart` (+ `_impl.dart`),
  `lib/features/tools/usecases/get_preview_mockups.dart`,
  `lib/features/tools/usecases/load_mockup_image.dart`,
  `lib/features/tools/presentation/viewmodel/preview_mockups_cubit.dart` (+ `preview_mockups_state.dart`).
- Modify: `design_placement.dart`, `bag_preview_painter.dart`, `bag_canvas.dart`,
  `bag_preview_cubit.dart`/`bag_preview_state.dart`, `bag_preview_page.dart`,
  `save_bag_preview_image.dart`, `lib/core/network/api_endpoints.dart`, `lib/core/di/injector.dart`
  (`_registerTools`), `pubspec.yaml` (drop `assets/mockups/`).
- Delete: `models/bag_type.dart`, `usecases/load_bag_mockup.dart`, `assets/mockups/`.
- Test: `test/features/tools/preview_mockup_test.dart`, `load_mockup_image_test.dart`,
  `preview_mockups_cubit_test.dart`; update `design_placement_test.dart`,
  `bag_preview_cubit_test.dart`, `bag_preview_page_test.dart`.

**Interfaces:**
- Produces:
  - `PreviewMockup` (freezed + json, snake_case keys of §5.4): `int id`, `String name`,
    `String imageUrl`, `double width` (`width_cm`), `double height`, `double marginTop`,
    `marginBottom`, `marginStart`, `marginEnd` (`margin_*_cm`), `double faceLeft/faceTop/
    faceRight/faceBottom` (read from nested `face` via `JsonKey(readValue:)`), `int? imageWidth`,
    `int? imageHeight`, `int sortOrder` (default 0), `bool isActive` (default true). Getters
    `Rect face`, `printableWidth`, `printableHeight`, `isPrintable` (same math as `BagType`).
    `toJson` is not needed in this task.
  - `PreviewMockupEndpoints` in `api_endpoints.dart`: `index = '/preview-mockups'`,
    `all = '/preview-mockups/all'`, `order = '/preview-mockups/order'`,
    `static String one(int id)`, `static String image(int id)` (match the file's path style — check
    whether other staff endpoints carry a prefix).
  - `abstract class PreviewMockupRepository { Future<Either<Failure, List<PreviewMockup>>> active(); }`
    (Task 7 adds methods).
  - `GetPreviewMockups { Future<Either<Failure, List<PreviewMockup>>> call(); }`.
  - `LoadMockupImage(Dio imageDio)` — `Future<Either<Failure, ui.Image>> call(PreviewMockup m)`:
    `safeDownload(() => imageDio.get<List<int>>(m.imageUrl, options: Options(responseType:
    ResponseType.bytes)))`, decode with `ui.instantiateImageCodec`, cache `Map<String, ui.Image>`
    by URL on the instance (registered lazy singleton). The `imageDio` is a **separate `Dio()`
    with no interceptors and no baseUrl**, registered in DI under its own type/instance name.
    Decode errors become `Failure.unexpected(message: 'تعذّر تحميل صورة الصنف', cause: ...)` via
    `safePlatformCall` or the guard pattern (no `try/catch` outside `safe_request.dart`).
  - `PreviewMockupsCubit(GetPreviewMockups)` with freezed sealed state
    `loading() | failed(Failure) | empty() | ready(List<PreviewMockup> mockups)`, method
    `Future<void> load()`.
  - `BagPreviewCubit({required LoadDesignImage loadImage, required LoadMockupImage loadMockup,
    required PreviewMockup initial})`; state field `bag` is now `PreviewMockup`; `selectBag
    (PreviewMockup)` compares by `id` for the stale-reply check. DI: `registerFactoryParam`.
  - `DesignPlacement.printAreaIn(Rect, PreviewMockup)`, `BagPreviewPainter.faceIn(Rect,
    PreviewMockup)`; `BagPreviewPainter.paintGuides(Canvas, Rect face, Rect printArea, {Color
    guideColor, Color marginColor})` becomes a public static (Task 7 reuses it).
- Page (§6.3): `PreviewMockupsCubit` provided at the page; `loading` → centered spinner;
  `failed` → `context` standard failure text + `AppButton` «إعادة المحاولة»; `empty` → text
  «لا توجد أصناف للمعاينة بعد» (Task 7 adds the manage button); `ready` → today's page with a
  `BagPreviewCubit` created with `mockups.first`. Dropdown: `items` = mockups, `labelOf` = name,
  `keyOf` = `'${m.id}'`, subtitle unchanged. **On every new `ready` list:** if the selected id is
  in it, `selectBag(theUpdatedItem)`; else if list non-empty `selectBag(list.first)`.
  Mockup-image failure: canvas stays empty and `context.showFailure` once; dropdown still works.

- [ ] **Step 1: Write failing tests:**
  - `preview_mockup_test`: `fromJson` of the §5.4 sample → `face == Rect.fromLTRB(.27,.27,.72,.80)`,
    `printableWidth == 31`; margins 18+18 on width 35 → `isPrintable == false`.
  - `design_placement_test`: replace every `BagType.x` with an equivalent `PreviewMockup` fixture
    (a test helper `mockupFixture({...})` in `test/features/tools/fixtures.dart`); all existing
    assertions unchanged.
  - `load_mockup_image_test`: a mocked `Dio` answering PNG bytes for the absolute URL →
    `Right(image)` with right width; second call does **not** hit Dio (cache); a 404 →
    `Left(Failure)`; verify the call used the given absolute URL.
  - `preview_mockups_cubit_test`: success with items → `[loading, ready]`; empty → `[loading,
    empty]`; failure → `[loading, failed]`.
  - `bag_preview_cubit_test`: existing cases moved to `PreviewMockup`; `stale reply ignored`
    compares ids.
  - `bag_preview_page_test`: `failed` shows «إعادة المحاولة» and tapping calls `load()` again;
    `empty` text; `mockup image failure keeps the page usable`; `reload without the selected item
    selects the first`.
- [ ] **Step 2: Run** `flutter.bat test test/features/tools` — FAIL.
- [ ] **Step 3: Implement**; run build_runner (see Global Constraints); delete `bag_type.dart`,
  `load_bag_mockup.dart`, `assets/mockups/` and the pubspec entry; `grep -rn "BagType\|
  LoadBagMockup\|assets/mockups" lib test` returns nothing.
- [ ] **Step 4: Run** `flutter.bat test test/features/tools` — PASS; `flutter.bat analyze lib test`
  — clean.

### Task 5: Staff app — size control

**Files:** Modify `lib/features/tools/models/design_placement.dart`, `bag_preview_page.dart`.
Create `lib/features/tools/presentation/widgets/design_size_controls.dart`.
Test: `test/features/tools/design_placement_test.dart`, `design_size_controls_test.dart`.

**Interfaces (all cm-space, valid because the face box is ratio-locked — §9.3):**
- `Size drawnSizeIn(Rect printArea, Size designSize)` — the existing `_sizeIn`, made public.
- `double widthCm(Size designSize, PreviewMockup bag)` / `double heightCm(...)` — the design's
  size on the product: `designSize · min(pw/dw, ph/dh) · scale`, `pw = bag.printableWidth`,
  `ph = bag.printableHeight`.
- `static double scaleForWidthCm(double cm, Size designSize, PreviewMockup bag)` — inverse of
  `widthCm`, clamped to `[minScale, maxScale]`; non-finite or ≤ 0 input → `minScale`.
- `static double fillScale(Size designSize, PreviewMockup bag)` —
  `max(pw/dw, ph/dh) / min(pw/dw, ph/dh)`, clamped to `maxScale`.
- `DesignPlacement withScale(double scale)` (clamped), `DesignPlacement centered()` (offset zero).
- `DesignPlacement clampedFor(PreviewMockup bag, Size designSize)` = `clamped(Rect.fromLTWH(0, 0,
  pw, ph), designSize)`.
- `static double sliderOf(double scale)` = `(ln s − ln 0.25) / (ln 6 − ln 0.25)`;
  `static double scaleOfSlider(double v)` its inverse.
- `DesignSizeControls({required DesignPlacement placement, required Size designSize, required
  PreviewMockup bag, required ValueChanged<DesignPlacement> onChanged})` — layout and Arabic copy
  exactly as the §7 sketch: title «حجم التصميم»; `−` / slider / `+`; «العرض» numeric field (one
  decimal, updates live from `placement`, applies on submit or focus loss) «سم», «الارتفاع
  {h} سم», «(من {pw} × {ph} سم متاحة)»; buttons «ملء المساحة», «احتواء», «توسيط». Every change
  passes through `clampedFor` before `onChanged`.
- Page: shown under the canvas only when a design is loaded; `onChanged` sets `_placement`.

- [ ] **Step 1: Failing tests:** `widthCm` of a 1000×500 design on a 31×41 area at scale 1 is 31,
  height 15.5; at scale 0.5 → 15.5; `scaleForWidthCm(15.5, …) == 0.5`; `scaleForWidthCm clamps`
  (0, −3, NaN, 999 → 0.25, 0.25, 0.25, 6); `fillScale` of 1000×500 on 31×41 = (41/500)/(31/1000)
  ≈ 2.645; `sliderOf(scaleOfSlider(0.37)) ≈ 0.37`; `sliderOf(0.25) == 0`, `sliderOf(6) == 1`;
  widget: typing «15.5» + submit calls `onChanged` with scale 0.5; tapping «توسيط» gives offset
  zero; tapping `+` multiplies scale by 1.1.
- [ ] **Step 2: Run** — FAIL. **Step 3: Implement.** **Step 4: Run** tools tests — PASS; analyze clean.

### Task 6: Staff app — ink color

**Files:** Create `lib/features/tools/models/ink_mode.dart`, `models/ink_filter.dart`,
`models/design_image.dart`, `presentation/widgets/ink_picker.dart`. Modify
`usecases/load_design_image.dart`, `bag_preview_cubit.dart`/state (design is a `DesignImage`),
`bag_preview_painter.dart`, `bag_canvas.dart`, `save_bag_preview_image.dart`,
`bag_preview_page.dart`, `qr_ink_picker.dart` (becomes a thin use of `InkPicker`, or its call site
switches — QR behaviour unchanged). Test: `ink_filter_test.dart`, `ink_picker_test.dart`, update
`bag_preview_cubit_test.dart`, `bag_preview_page_test.dart`, `qr_tool_page_test.dart` must still
pass untouched.

**Interfaces:**
- `enum InkMode { darkParts('الأجزاء الداكنة'), wholeShape('الشكل كاملاً'); final String label; }`
- `List<double> inkMatrix(Color ink, InkMode mode)` — 20 values, rows per §8.2 (offsets 0–255).
- `InkMode suggestInkMode(Uint8List rgba)` — rgba = raw RGBA bytes; `wholeShape` iff
  transparent share (alpha < 128) ≥ 0.05 **and** mean luminance (0–1) of pixels with alpha ≥ 128
  > 0.75; no visible pixels → `darkParts`.
- `class DesignImage { DesignImage(this.image, this.suggestedMode); final ui.Image image; final
  InkMode suggestedMode; void dispose() => image.dispose(); }`
- `LoadDesignImage.call(PickedFile) → Future<Either<Failure, DesignImage>>`: decode full image as
  today, then decode again with `targetWidth`/`targetHeight` so the longest side ≤ 256, read
  `toByteData(format: ui.ImageByteFormat.rawRgba)`, `suggestInkMode`, dispose the small image.
- `BagPreviewPainter` gains `Color? ink` and `InkMode inkMode` (default `darkParts`); when `ink !=
  null` the design's `Paint` gets `colorFilter: ColorFilter.matrix(inkMatrix(ink, inkMode))`;
  `shouldRepaint` compares both. `BagCanvas` and `SaveBagPreviewImage.call` take and pass them.
- `InkPicker({required Color? selected, required ValueChanged<Color?> onSelected, required String
  label, bool allowOriginal = false, bool showCodeField = false})` — extracted from `QrInkPicker`
  (swatches `QrInk.palette`, custom swatch → existing color sheet, copyable code line). With
  `allowOriginal`, a first chip «الألوان الأصلية» selected when `selected == null`, tapping it
  sends `null`. With `showCodeField`, an `AppTextField` (hint `#E4002B`) under the row:
  `HexColor.normalize` on every change → valid code calls `onSelected`; invalid text shows no
  error until focus is lost, then «كود اللون غير صحيح — مثال: ‎#E4002B».
- Page: `Color? _ink` (start `null`), `InkMode _inkMode`; `InkPicker(label: 'لون الطباعة',
  allowOriginal: true, showCodeField: true)` under the size controls when a design is loaded;
  under it, only while `_ink != null`, two `FilterOptionChip`s (or the app's segmented control)
  «تلوين:» `InkMode.darkParts.label` | `InkMode.wholeShape.label`. On a new design:
  `_inkMode = design.suggestedMode`, `_ink` kept, placement reset (as today).

- [ ] **Step 1: Failing tests** (`ink_filter_test`): apply the matrix to a pixel (helper that
  multiplies the 4×5 matrix by `[r,g,b,a,1]`): darkParts + ink `#E4002B`: black (0,0,0,255) →
  (228,0,43,255); white → (255,255,255,255); 50% alpha black keeps alpha 128. wholeShape: white →
  (228,0,43,255); alpha kept. `suggestInkMode`: 100 px, 50 transparent + 50 white opaque →
  wholeShape; 50 transparent + 50 black → darkParts; 100 opaque white/black JPG-like (alpha 255,
  mixed) → darkParts; `no visible pixels → darkParts` (all alpha 0). `ink_picker_test`: pasting
  «e4002b» calls `onSelected(Color(0xFFE4002B))`; typing «#E40» calls nothing and shows no error;
  after unfocus shows the error text; tapping «الألوان الأصلية» sends null. Page test: choosing an
  ink shows the mode chips; uploading a new design keeps the ink.
- [ ] **Step 2: Run** — FAIL. **Step 3: Implement.** **Step 4: Run** `flutter.bat test
  test/features/tools` — PASS (including `qr_tool_page_test.dart`); analyze clean.

### Task 7: Staff app — manage preview mockups

**Files (frontend/):** Create `models/new_preview_mockup.dart`, `models/face_box.dart`,
`presentation/views/preview_mockups_page.dart`, `presentation/views/preview_mockup_form_page.dart`,
`presentation/widgets/face_box_editor.dart`, `presentation/viewmodel/manage_preview_mockups_cubit.dart`
(+ state), `presentation/viewmodel/save_preview_mockup_cubit.dart` (+ state). Modify
`preview_mockup_repository.dart` (+ impl), `lib/core/permissions/app_permission.dart`,
`lib/core/router/app_router.dart`, `injector.dart`, `bag_preview_page.dart`. Tests:
`face_box_test.dart`, `manage_preview_mockups_cubit_test.dart`, `save_preview_mockup_cubit_test.dart`,
`preview_mockups_page_test.dart`, `preview_mockup_form_page_test.dart`.

**Patterns to copy:** `product_categories_page.dart` (list + reorder + delete flow),
`product_category_sheet.dart` (image pick via `AttachmentPicker`, save cubit, server field errors),
product repository multipart upload, router `redirect` with `sl<Session>().can(...)`.

**Interfaces:**
- `AppPermission.managePreviewMockups('preview_mockups.manage', 'إدارة أصناف المعاينة')`.
- `NewPreviewMockup` (freezed, `toJson` snake_case for the §5.1 fields; `face_*` flat keys;
  `is_active` as `1`/`0` in multipart).
- Repository adds: `all()`, `create(NewPreviewMockup, PickedFile image) → PreviewMockup`,
  `update(int id, NewPreviewMockup changes) → PreviewMockup` (JSON PATCH), `replaceImage(int id,
  PickedFile image) → PreviewMockup`, `delete(int id) → String`, `reorder(List<int> ids) → String`.
- `face_box.dart` (fractions of the image; `ratioCm = widthCm / heightCm`; `imagePx` = image size):
  - `Rect initialFace({required double ratioCm, required Size imagePx})` — centered, largest box
    with the ratio whose bigger side fraction is 0.6.
  - `Rect refitFace(Rect face, {required double ratioCm, required Size imagePx})` — keep center and
    width, set height by ratio, shrink both about the center to stay in [0,1].
  - `Rect moveFace(Rect face, Offset delta)` — translate, clamped inside [0,1].
  - `Rect dragCorner(Rect face, FaceCorner corner, Offset delta, {required double ratioCm,
    required Size imagePx})` — opposite corner fixed, ratio kept (width follows the larger
    relative pointer move), min width 0.05, clamped inside [0,1].
  - `enum FaceCorner { topLeft, topRight, bottomLeft, bottomRight }`.
  - Ratio invariant: `face.width · imagePx.width / (face.height · imagePx.height) == ratioCm`.
- `FaceBoxEditor({required ui.Image image, required Rect face, required PreviewMockup draft,
  required ValueChanged<Rect> onChanged})` — square `AspectRatio(1)`, image letterboxed with
  `BagPreviewPainter.imageRectIn`, box with four corner handles (≥ 44 logical px hit area), body
  drag moves, print area drawn with `DesignPlacement.printAreaIn(face, draft)` +
  `BagPreviewPainter.paintGuides`. Pointer deltas converted to fractions of the drawn image rect.
- List page `/tools/preview-mockups` (§9.2): rows thumbnail (`CachedNetworkImage`), name,
  «مساحة الطباعة {w}×{h} سم», `Switch` (calls `update(id, isActive)`), «موقوف» badge when off,
  `ReorderableListView` saving on drop, FAB «إضافة صنف». Empty: «لا توجد أصناف بعد».
- Form page `/tools/preview-mockups/new` and `/tools/preview-mockups/:id` (item via `extra`)
  (§9.3): sections «الصورة» (hint «صورة مربعة من الأمام، ١٠٠٠ بكسل أو أكثر»), «الاسم», «المقاس (سم)»
  (العرض/الارتفاع), «الهوامش (سم)» (أعلى/أسفل/يمين/يسار → top/bottom/start/end), «وجه المنتج على
  الصورة» (`FaceBoxEditor`), «مفعّل», save «حفظ», delete «حذف» with dialog «حذف «{name}»؟ لن يظهر في
  المعاينة بعد الآن.». Changing width/height cm calls `refitFace`; a new image calls
  `initialFace`. Client checks before save: required fields, printable area > 0 (same Arabic
  messages as the server). Save: create (multipart) or update (JSON) then `replaceImage` if a new
  image was picked; server 422s shown on their fields. Pops with `true` on change.
- Routes guarded: no permission → redirect to `Routes.bagPreview`. Preview page app bar: icon
  (`AppIcons` settings/tune icon) tooltip «إدارة الأصناف», only when
  `sl<Session>().can(AppPermission.managePreviewMockups)`; after returning, `PreviewMockupsCubit
  .load()`. The preview's empty state shows `AppButton` «إضافة صنف» for permission holders.

- [ ] **Step 1: Failing tests:** `face_box_test`: `initialFace(ratioCm: 35/45, imagePx: 1200×1200)`
  satisfies the invariant (±1e-6), height 0.6, centered; `refitFace` after changing ratio keeps
  center/width and the invariant; a refit that would leave the image stays inside;
  `dragCorner(bottomRight, +0.1,+0.1)` keeps topLeft fixed and the invariant; dragging past the
  edge clamps; `moveFace` cannot leave [0,1]; min width 0.05. Cubit tests: manage list loads/
  toggles/reorders/deletes via a mocked repository; save cubit calls `create` then not
  `replaceImage` for a new item, and `update` then `replaceImage` when editing with a new image.
  Page tests: switch calls update with `isActive: false`; delete asks for confirmation;
  form shows «الهوامش أكبر من عرض المنتج» when start+end ≥ width; the manage icon is hidden without
  the permission.
- [ ] **Step 2: Run** — FAIL. **Step 3: Implement**; build_runner. **Step 4: Run** `flutter.bat
  test test/features/tools` — PASS; analyze clean.

### Task 8: Customer app — preview reads mockups from the server

Mirror **Task 4** in `frontend-client/` (package `dayaa_client`), with these differences:
- Endpoint: `PreviewMockupEndpoints.index = '/client/preview-mockups'` (style of
  `BillboardEndpoints`). Repository has only `active()`.
- No manage button anywhere; `PreviewMockup` without `isActive`/`sortOrder` (client JSON drops
  them) — keep the fields optional with defaults so the shared shape stays identical.
- The client page keeps its own extras (the «الأدوات» chip row, title).
- Check `frontend-client/tool/make_billboards.dart` and `assets/billboards/` do not use
  `assets/mockups/` before deleting it.
- Tests: the client copies of the Task 4 tests (`frontend-client/test/features/tools/`).

- [ ] Steps as Task 4, commands run in `frontend-client/`.

### Task 9: Customer app — size and ink, and the docs

- Mirror **Task 5** and **Task 6** in `frontend-client/` (the client also has `QrInkPicker`,
  `hex_color.dart`, `app_color_picker.dart`). Tests: client copies of Task 5/6 tests;
  `frontend-client/test/features/tools/qr_tool_page_test.dart` still passes.
- Docs: in `Docs/tools/TOOLS-DESIGN.md`, mark §7.1 answered («on the server — see
  PREVIEW-MOCKUPS-DESIGN.md»), update the §2 file tree for `bag_type.dart`/`load_bag_mockup.dart`
  removal and the §2 "no repository" note; set the status line of `PREVIEW-MOCKUPS-DESIGN.md` to
  «built, uncommitted» with today's date. English for new text in the design doc; TOOLS-DESIGN is
  Arabic — keep its edits Arabic.

- [ ] Steps as Tasks 5–6 in `frontend-client/`; then the doc edits.

---

## Release notes (for the owner)

1. Deploy the backend, run migrations, then once: `php artisan db:seed --class=PreviewMockupSeeder`.
2. Tick `إدارة أصناف المعاينة` onto the roles that should manage items.
3. Ship the apps. Then open each of the five items in the editor and check the face box against
   the photo; check sizes and margins with the press.
