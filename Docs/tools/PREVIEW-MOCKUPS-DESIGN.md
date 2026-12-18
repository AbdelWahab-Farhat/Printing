# Preview mockups — أصناف المعاينة

> **Status: built, uncommitted.** Date: 2026-12-16.
> Written in English by request; UI strings stay Arabic like the rest of the apps.
> Extends the bag preview tool in [TOOLS-DESIGN.md](TOOLS-DESIGN.md) §6, and answers its open
> question §7.1 ("where do the bag numbers live?"): **on the server, managed from the staff app.**

---

## 1. Why

The design preview tool (staff app and customer app) shows a customer's design on a bag before
it is printed. Today it knows exactly five bags, hard-coded in `enum BagType`
(`frontend/lib/features/tools/models/bag_type.dart`, mirrored in `frontend-client/`), with their
photos bundled as app assets. Adding a product, fixing a photo or correcting a margin needs a new
app release.

The owner wants:

1. **Dynamic items.** Add a preview item with any name and image, edit it, delete it.
2. **Real size control.** Make the design bigger or smaller on the product, precisely, not just by
   pinching.
3. **Ink color.** Paste a color code (e.g. `#E4002B`) into a field and see the design printed in
   that color.

## 2. Goals, non-goals, anti-goals

**Goals**

1. A `preview_mockups` record on the server: name, image, real size, four margins, where the
   product's face sits in the image, order, active flag.
2. A management screen in the staff app: list, add, edit, delete, reorder, switch on/off, and
   **mark the product's face on the image by dragging a box**.
3. Both apps' preview tools read the items from the server instead of `BagType`.
4. Size control: a slider plus the design's real width in cm (readable and typeable), with
   "fit", "fill" and "center" actions. Pinch and drag keep working.
5. Ink color: recolor the design in one ink. Paste/type a hex code, pick a quick swatch or open
   the color picker, or go back to the original colors. The exported preview image carries the
   ink.
6. Customers see the same **active** items, in the same order.

**Non-goals (this round)**

- Recoloring a multi-color design color by color. One ink only: a multi-color design becomes
  single-color when an ink is chosen.
- Changing the bag's own color.
- Linking a mockup to a catalog product or category.
- Saving a preview to an order or to the customer's design library (still forbidden, see
  TOOLS-DESIGN §7.4).
- Pre-filling the ink from an order's print colors (possible later, §10).
- Multiple faces per product (front/back) or several designs on one product.

**Anti-goals (failure even if it "works")**

- Any change to the placement rule: the design still never crosses the print area, and is still
  clipped at it (`DesignPlacement` keeps its math; only its input type changes).
- A preview that opens empty on release day. The five current bags must be on the server, with
  their current photos and numbers (faces ratio-corrected, §5.5), before the apps stop shipping
  them.
- A customer seeing an item staff switched off.
- The export differing from the screen (same painter for both, as today).

## 3. What exists today (and is reused)

| Piece | Where | Reuse |
|---|---|---|
| Placement rule (clamp, clip, fractions not pixels) | `tools/models/design_placement.dart` | Kept; parameter type `BagType` → `PreviewMockup` |
| Painter (mockup, guides, clip, `multiply` ink) | `tools/models/bag_preview_painter.dart` | Kept; gains the ink color filter |
| Canvas (drag + pinch, clamped every frame) | `tools/presentation/widgets/bag_canvas.dart` | Kept |
| Cubit/state (selected bag, design image, mockup image) | `tools/presentation/viewmodel/bag_preview_*` | Bag becomes a loaded list + selected id |
| Mockup loader (asset → `ui.Image`, cached for process life) | `tools/usecases/load_bag_mockup.dart` | Becomes URL → `ui.Image`, cached by URL |
| Hex parsing (`#E4002B`, forgiving on paste) | `core/utils/hex_color.dart` (`HexColor.normalize`) | As is (exists in both apps) |
| Ink swatches + color picker | `tools/presentation/widgets/qr_ink_picker.dart`, `core/widgets/app_color_picker.dart`, `tools/models/qr_ink.dart` | Generalized into one ink picker with an "original colors" option |
| Managed list with image, public disk, deletable | Backend `Marketing` billboards: `Billboard` model, `UploadBillboardImage`, `BillboardController`, client `Client\BillboardController`, permission migration `2026_09_16_110100_register_billboards_permission.php` | Copied as the backend pattern |
| Staff CRUD-with-image UI pattern | `features/products/.../product_categories_page.dart`, `product_category_sheet.dart`, `ReorderProductCategories` | UI and reorder pattern |

Both apps hold their own copy of the tool (`frontend/` = package `dayaa`, `frontend-client/` =
package `dayaa_client`). Every app-side change below is made in **both**, except the management
screen, which is staff-only.

## 4. Approaches considered

| Approach | Trade-off | Verdict |
|---|---|---|
| **A. Standalone `preview_mockups` table**, managed like billboards | Simple, truly deletable (nothing points at it), images are clean front-facing mockups chosen for the preview | **Chosen** |
| B. Print-area fields on product categories/products | Sizes from the real catalog, but catalog photos are marketing shots, not flat faces; products are archived not deleted; ties the tool to catalog rules | Rejected for now; a nullable link from A can be added later |
| C. Keep a list in the app | Fastest, but every change needs a release — the opposite of the request | Rejected |

Size control: **slider + width in cm** chosen over slider/± only, because each mockup knows its
real print size, and cm is the number the press works in.

Color: **recolor the design in one ink** (owner's decision, 2026-12-16), not the bag color.

## 5. Server

### 5.1 Domain and table

New domain folder `app/Domain/Preview/` (it is neither marketing nor catalog): model
`PreviewMockup`, actions `CreatePreviewMockup`, `UpdatePreviewMockup`, `DeletePreviewMockup`,
`UploadPreviewMockupImage`, `ReorderPreviewMockups`, DTO `PreviewMockupData`, and a
`PreviewMockupService` facade like `MarketingService`.

Table `preview_mockups`:

| Column | Type | Notes |
|---|---|---|
| `id` | bigint | |
| `name` | string(120) | Unique among non-deleted rows. Shown in the dropdown. |
| `disk`, `path`, `original_filename`, `mime_type`, `size_bytes`, `width_px`, `height_px` | as `billboards` | Media columns exactly like billboards, **public** disk (`config('media.disk')`) |
| `width_cm`, `height_cm` | decimal(6,1) | Whole product face, > 0 |
| `margin_top_cm`, `margin_bottom_cm`, `margin_start_cm`, `margin_end_cm` | decimal(5,1) | ≥ 0. `start`/`end`, not left/right (RTL, as in `BagType`) |
| `face_left`, `face_top`, `face_right`, `face_bottom` | decimal(5,4) | Fractions of the image, 0–1 |
| `sort_order` | unsigned int, default 0 | |
| `is_active` | boolean, default true | |
| `created_by` | nullable FK users | Stamped from the signed-in user, not fillable |
| timestamps, `deleted_at` | | Soft deletes, like billboards |

Uses `Auditable`, like `Billboard`.

**Validation (Store/Update requests)**

- `name`: required on store, string, max 120, unique (ignoring soft-deleted and, on update, self).
- `image`: required on store and on the image route; `mimetypes:image/jpeg,image/png,image/webp`,
  max 5 MB. Replacing an image keeps the old file (as billboards do); the row points at the new
  one.
- `width_cm`, `height_cm`: required on store, numeric, > 0, ≤ 500.
- margins: required on store, numeric, ≥ 0; and **width − start − end > 0** and
  **height − top − bottom > 0** (the printable area must exist; mirrors `BagType.isPrintable`).
  On update, the check uses the stored value for any field not sent.
- face: required on store, each 0–1, `face_left < face_right`, `face_top < face_bottom`. On
  update, same merge rule.
- `sort_order` integer ≥ 0, `is_active` boolean (multipart sends `1`/`0`, as the app already does
  for billboards/orders).
- Update follows the billboard rule: **a field left out is a field left alone.**
- Messages and attribute names in Arabic, like `StoreBillboardRequest`.

### 5.2 Permission

`PermissionName::ManagePreviewMockups = 'preview_mockups.manage'`, label
`إدارة أصناف المعاينة`. Registered by a migration and granted to nobody, exactly like
`billboards.manage` (administrators pass every gate already). Added to the staff app's
`AppPermission` enum too.

### 5.3 Routes

Staff (`routes/api.php`):

- `GET  preview-mockups` — **any signed-in staff member**, no permission (the tool itself has
  none). Active rows only, by `sort_order`, then `id`.
- Management, all guarded by `can:preview_mockups.manage`:
  - `GET    preview-mockups/all` — every non-deleted row, inactive included.
  - `POST   preview-mockups` — create, `multipart/form-data` with `image` and the fields.
  - `PATCH  preview-mockups/{mockup}` — JSON, fields only, partial.
  - `POST   preview-mockups/{mockup}/image` — multipart, replaces the image. POST because
    multipart, the same split as `product-categories/{product_category}/image`.
  - `DELETE preview-mockups/{mockup}` — soft delete.
  - `PATCH  preview-mockups/order` — body `{ids: [..]}`, rewrites `sort_order` 0..n, like
    `ReorderProductCategories`. Declared before the `{mockup}` routes so `order`/`all` are not
    read as ids.

Customer (`routes/api_client.php`): `GET preview-mockups` — active rows only, same order, in the
same group and auth as the client `billboards` route.

### 5.4 Resource

`PreviewMockupResource`:

```json
{
  "id": 3,
  "name": "أكياس شحن",
  "image_url": "https://…/storage/preview-mockups/uuid.webp",
  "image_width": 1200,
  "image_height": 1200,
  "width_cm": 35.0, "height_cm": 45.0,
  "margin_top_cm": 2.0, "margin_bottom_cm": 2.0, "margin_start_cm": 2.0, "margin_end_cm": 2.0,
  "face": {"left": 0.27, "top": 0.27, "right": 0.72, "bottom": 0.80},
  "sort_order": 0,
  "is_active": true,
  "updated_at": "…"
}
```

The client resource drops `is_active`, `sort_order` and `updated_at`. Numbers go out as JSON
numbers, not strings (cast decimals to float in the resource).

### 5.5 Moving today's five bags to the server

The five photos move from `frontend/assets/mockups/` into the backend at
`backend/database/data/preview-mockups/`, and a **`PreviewMockupSeeder`** creates the five rows
with today's numbers from `BagType` (names, sizes, margins) — **except `face`, whose height is
corrected to the product's ratio** (§9.3): keep today's face width and center, set the height so
`face_w · 1200 / (face_h · 1200) = width_cm / height_cm`, clamped inside the image (if it would
leave the image, shrink width and height together about the center). Today's faces break that
ratio by 1.01× (outer handle) to 1.52× (paper), and all of `BagType`'s numbers were already marked
eyeball estimates, so **each of the five gets a visual check in the new editor after release**
(and its sizes/margins a check with the press). The seeder computes the corrected values in code
from today's numbers, so the rule is visible rather than hidden in five magic constants. It is idempotent by
`name` (skips a name that exists), stores the images on the media disk the same way
`UploadPreviewMockupImage` does, and is run once in production after the migration
(`php artisan db:seed --class=PreviewMockupSeeder`). It is also called from `DatabaseSeeder` for
fresh installs. A seeder rather than a migration so the test suite, which runs migrations, never
writes these files.

Release order: **server + seeder first, then the apps.** The old apps keep working meanwhile,
because they never call the server for mockups.

## 6. Apps: the model and loading

### 6.1 `PreviewMockup` replaces `BagType`

A freezed + json model in `tools/models/preview_mockup.dart`, in both apps, with the same
surface `BagType` gives today so the geometry code barely moves:

- `id`, `name` (replaces `label`), `imageUrl` (replaces `asset`), `width`, `height`,
  `marginTop`, `marginBottom`, `marginStart`, `marginEnd`, `face` (a `Rect` built from the four
  fractions), `sortOrder`, `isActive` (staff only).
- Getters `printableWidth`, `printableHeight`, `isPrintable` — copied from `BagType`.

`DesignPlacement.printAreaIn`, `BagPreviewPainter.faceIn` and the painter take a
`PreviewMockup`. `bag_type.dart` and the `assets/mockups/` folder (and its `pubspec.yaml` entry)
are removed from both apps once nothing references them.

### 6.2 Repository and loader

- `PreviewMockupRepository` (abstract + Dio impl, per the app's usual feature layout — the tool
  now has a data source, so the "no repository" note in TOOLS-DESIGN §2 no longer applies):
  - both apps: `active()` → active mockups;
  - staff only: `all()`, `create(NewPreviewMockup, PickedFile image)`, `update(id, changes)`,
    `replaceImage(id, PickedFile image)`, `delete(id)`, `reorder(List<int> ids)`. The form saves
    fields and, if a new image was picked, the image after them.
- `LoadBagMockup` becomes `LoadMockupImage`: downloads the image bytes from the absolute `imageUrl`
  with a **bare Dio** (timeouts, but no auth interceptor and no base URL: production media is on
  S3, which rejects a foreign `Authorization` header), decodes to `ui.Image`, caches **by URL** for the process
  lifetime. A changed image gets a new UUID path, so a new URL, so the cache never serves a stale
  photo.

### 6.3 The preview screen's states

The cubit first loads the list:

- **Loading** — spinner where the dropdown and canvas go.
- **Failed** — the app's standard failure message and a retry button.
- **Empty** (no active items) — "لا توجد أصناف للمعاينة بعد". In the staff app, a staff member
  holding `preview_mockups.manage` also gets a button to the management screen.
- **Ready** — the first item is selected, as `BagType.initial` was. Everything after this is
  today's behavior: switching item keeps the design, a late image reply for an item no longer
  selected is ignored, etc.

The dropdown keeps today's subtitle (print area `W×H سم`).

## 7. Apps: size control

Under the canvas, once a design is loaded:

```
 حجم التصميم
 [−] ━━━━━━━●━━━━━━━━━ [+]
 العرض [ 18.0 ] سم   ×  الارتفاع 12.4 سم     (من 31 × 41 سم متاحة)
 [ ملء المساحة ]  [ احتواء ]  [ توسيط ]
```

- The slider drives `DesignPlacement.scale` between `minScale` (0.25) and `maxScale` (6),
  **logarithmically** (equal steps feel equal at 0.3× and at 5×).
- `−`/`+` multiply the scale by 0.9 / 1.1.
- **Width in cm** = design's drawn width ÷ print area's drawn width × `printableWidth`. It is
  shown live while pinching/sliding, one decimal place. Typing a width sets the scale that gives
  it, clamped to the scale limits; height follows the design's aspect ratio and is read-only.
  Values above the printable width are allowed (the design is clipped, as today — TOOLS-DESIGN
  §7.3).
- **احتواء** (fit) = scale 1: the whole design inside the print area.
  **ملء المساحة** (fill) = the scale where the design covers the print area on both axes
  (`max(areaW/designW, areaH/designH) ÷ min(…)`).
  **توسيط** = offset zero.
- After any of these, the placement is clamped with `DesignPlacement.clamped`, as the canvas does
  every frame.
- These are pure functions on `DesignPlacement` (e.g. `withScale`, `widthCm`,
  `scaleForWidthCm`, `fillScale`, `centered`), tested without widgets, like the existing rule.

Placement stays widget state, not cubit state (TOOLS-DESIGN reason: no `emit` per drag frame).

## 8. Apps: ink color

### 8.1 What the user sees

Under the size controls, once a design is loaded:

```
 لون الطباعة                                   #E4002B ⧉
 (الألوان الأصلية) ● ● ● ● ● ● (+)
 [ #E4002B            ] ■
```

- **الألوان الأصلية** chip, selected by default: the design as uploaded (today's behavior).
- Quick swatches: `QrInk.palette`.
- `(+)` opens the shared color picker sheet (`AppColorPicker`).
- A text field: paste or type a code. `HexColor.normalize` accepts `e4002b`, `E4002B`,
  ` #e4002b `. A full valid code applies immediately; an incomplete one changes nothing and shows
  no error until the field loses focus ("كود اللون غير صحيح — مثال: ‎#E4002B").
- The current code is shown and copyable, like the QR tool's `_InkCode`.

One shared widget, generalized from `QrInkPicker` (an "original" option that the QR tool does not
show), so the QR tool and the preview look and behave the same. The builder picks the exact
split; the QR tool's behavior must not change.

### 8.2 How the design is recolored

The ink is a `Color?` on the preview screen (`null` = original), passed to the painter together
with an **ink mode**. One ink means each point of the design is either printed or not; the two
modes are two ways of reading "printed" from an image file:

| Mode | Label | Printed where | Right for |
|---|---|---|---|
| `darkParts` | «الأجزاء الداكنة» | dark pixels; white = no ink, grays in between | a logo on a white background (JPG), a dark logo on transparency |
| `wholeShape` | «الشكل كاملاً» | every non-transparent pixel, solid | a white or light logo on transparency (made for dark bags) |

**darkParts** — a `ColorFilter.matrix` mapping luminance to ink, alpha kept. For ink `(r, g, b)`
(0–255), weights `(0.2126, 0.7152, 0.0722)`, each output channel `c ∈ {r,g,b}` is

```
out_c = ink_c + (255 − ink_c) × L,   L = 0.2126·R + 0.7152·G + 0.0722·B   (R,G,B in 0–1)
```

i.e. row `c` = `[k·0.2126, k·0.7152, k·0.0722, 0, ink_c]` with `k = 255 − ink_c` (Flutter's matrix
offsets are in 0–255), alpha row `[0, 0, 0, 1, 0]`.

**wholeShape** — row `c` = `[0, 0, 0, 0, ink_c]`, alpha row `[0, 0, 0, 1, 0]`: every pixel
becomes the ink at its own alpha.

Then the existing `multiply` layer applies as today: white vanishes into the bag and the ink takes
the bag's folds. The same painter draws the export, so the shared image carries the ink.

**The default mode is chosen when the design loads**, from one pass over a downsampled copy
(longest side ≤ 256 px, in the existing `LoadDesignImage` use case, off the UI thread's hot path):
`wholeShape` if at least 5% of pixels are transparent (alpha < 128) **and** the mean luminance of
the visible pixels (alpha ≥ 128) is above 0.75; otherwise `darkParts`. The result travels with the
loaded design (e.g. a `DesignImage { ui.Image image; InkMode suggestedMode; }`).

A two-option switch under the ink row («تلوين: الأجزاء الداكنة | الشكل كاملاً») shows the mode
and changes it; it is shown only while an ink is chosen. A new design resets the mode to that
design's suggestion; the ink itself is kept (below).

Pure, tested functions: `inkMatrix(Color, InkMode)` (darkParts: black → ink, white → white;
wholeShape: any color → ink; alpha unchanged in both) and `suggestInkMode(rgbaBytes)` (white logo
on transparency → wholeShape; black logo on transparency → darkParts; opaque JPG on white →
darkParts).

When a new design is uploaded, **placement resets (as today) and the ink is kept**: the clerk
often tries several files in the same ink.

## 9. Staff app: managing the items

### 9.1 Entry

On the preview screen's app bar, a "manage items" icon, shown only to holders of
`preview_mockups.manage`. Route `/tools/preview-mockups` (guarded by the same permission in the
router, like other permission routes). Returning from it reloads the preview's list.

### 9.2 The list

`/tools/preview-mockups`: every item, inactive included, in order.

- Row: thumbnail, name, print area `W×H سم`, an active switch (saves immediately), and a muted
  "موقوف" badge when off.
- Drag handle to reorder (saves the new order on drop), as product categories do.
- FAB "إضافة صنف".
- Tap a row → the form. Delete is in the form, with a confirm dialog
  ("حذف «الاسم»؟ لن يظهر في المعاينة بعد الآن.").

### 9.3 The form (a full page, not a sheet — it holds an image editor)

1. **الصورة** — pick from gallery/files (the existing `AttachmentPicker`). Recommended: square,
   ≥ 1000 px, product facing the camera; shown as a hint, not enforced.
2. **الاسم**.
3. **المقاس (سم)** — width, height.
4. **الهوامش (سم)** — top, bottom, start (right), end (left).
5. **وجه المنتج على الصورة** — the image with a box over it. Drag the box, drag any of its four
   corners to resize it. The box is the product's whole face (`face`); **inside it, the print
   area is drawn live** from the size and margins with the same dashed guide and shading the
   preview uses (`DesignPlacement.printAreaIn` + the painter's guides). A new item starts with a
   centered box covering 60% of the image.
6. **مفعّل** switch.
7. Save / Delete.

The face box is stored as fractions of the image, so it does not depend on the screen size. The
editor uses the same "image inside a square, letterboxed" rule as the preview canvas
(`BagPreviewPainter.imageRectIn`), so what is marked is exactly what the preview uses.

**The box keeps the product's real proportions.** Its width-to-height ratio *in image pixels* is
locked to `width_cm : height_cm`. Dragging a corner resizes it about the opposite corner with the
ratio kept; changing the cm size re-fits the box around its center (shrinking it if it would leave
the image). This is what makes the cm readout in §7 true: one cm across and one cm down are the
same number of pixels, so a 10 cm square logo is drawn square, and `DesignPlacement` (which keeps
the design's own aspect) needs no change. The cost: a photo taken at an angle cannot be marked
exactly, so the hint asks for a product photographed straight on.

In fraction terms (image `W×H` px): `(face_right − face_left) · W / ((face_bottom − face_top) · H)
= width_cm / height_cm`. The app enforces it; the server does not re-check it (my call: the server
cannot tell a deliberate photo crop from a mistake, and a 422 on a pixel rounding would be noise).

Client-side checks mirror the server's (printable area > 0, face box non-empty); the server's
422 messages are shown on their fields as elsewhere in the app.

## 10. Later (not this round)

- Pre-fill the ink from an order's print colors when the preview is opened from an order.
- A second ink.
- Bag color.
- Linking a mockup to a catalog category so the customer app can open the preview from a product.

## 11. Tests

**Backend** (feature tests, per `backend-test-running` notes):

- Staff list returns active only, ordered; `all` returns inactive too and needs the permission.
- Create with image stores the file on the media disk and returns the resource; validation:
  missing image, bad mime, margins eating the whole width/height, face box inverted or out of
  0–1, duplicate name.
- Update: partial update leaves other fields alone; the printable and face checks use stored
  values for missing fields. Image route replaces the path.
- Delete soft-deletes; a deleted item leaves both lists.
- Reorder rewrites `sort_order`.
- Permission: 403 without `preview_mockups.manage` on all write routes and `all`.
- Client list: active only, no `is_active` field.
- Seeder: creates five rows, running it twice still gives five.

**Apps** (both, except management = staff only):

- `PreviewMockup` JSON round trip; `printableWidth`, `isPrintable`.
- Existing `design_placement_test.dart` moved to `PreviewMockup`, plus the new size functions.
- `inkMatrix` in both modes and `suggestInkMode` (§8.2 cases).
- Face editor ratio lock: corner drag keeps `width_cm : height_cm` in pixels; changing cm re-fits.
- Seeder's corrected faces satisfy the ratio and stay inside the image.
- Cubit: list loading/failed/empty/ready; select keeps design; stale image reply ignored.
- Preview page: size controls change the cm readout; typing a width; ink field accepts a pasted
  code and ignores a partial one; "original colors" restores.
- Staff: management list (toggle, reorder, delete confirm), form validation, face editor keeps
  the box inside the image.

## 12. Calls made by the designer (check these)

- New domain folder `Preview` rather than `Marketing`/`Catalog`.
- Staff read route open to every signed-in staff member; management routes behind one permission
  granted to nobody by default.
- Soft delete, like billboards.
- Seeder (run once in production) instead of a data migration.
- Bundled mockup assets removed from both apps after the move.
- Ink kept when a new design is uploaded; placement reset; ink mode reset to the new design's
  suggestion.
- Face box locked to the product's real ratio (§9.3); the five seeded faces corrected to it and
  flagged for a visual check; no server-side ratio check.
- Two ink modes with an automatic default and a manual switch (§8.2), and the 5% / 0.75
  thresholds for the default.
- Management entry lives on the preview screen's app bar, not the drawer.
