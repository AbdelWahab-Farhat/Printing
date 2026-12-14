# Product archive (deleting a product)

> Requested 2026-11-30: a way to delete a product that was entered by mistake, through an archive
> rather than a hard delete, allowed only while the product has no orders. Also requested: the
> "Product active" switch in the edit form, which the app was missing.

---

## 1. Two ways to retire a product

| | Deactivate ("stop") | Archive ("delete") |
|---|---|---|
| for | a product that has been sold and is no longer made | a product that should never have been entered: a duplicate, a typo, a trial |
| allowed when | always | only while nothing refers to the product (§2) |
| the catalogue listing | still listed, marked as stopped | gone |
| pickers (orders, instant sale) | gone | gone |
| `GET /products/{id}` | works | 404 |
| undo | the "Product active" switch in the edit form | "Restore" on the product archive screen |
| grant | `products.manage` | `products.archive` |

Archiving is a soft delete (`products.deleted_at`). The product's sizes, prices and photos are
not touched, so a restore brings it back whole. The code (`P27`) and the slug stay reserved while
the product is archived. `GenerateProductSlug` already counts archived rows.

## 2. What blocks archiving

`ArchiveProduct` refuses with 422 if any of these tables has a row naming the product. Rows that
are themselves soft-deleted count too, for example a line on an archived order:

| table | named in the message as |
|---|---|
| `order_items` | طلبيات (orders) |
| `shortages` | نواقص (shortages) |
| `investor_deals` | صفقات مستثمرين (investor deals) |
| `billboards` | إعلانات تطبيق العميل (customer app billboards) |
| `manufacturing_cost_rates` | معدلات تكلفة التصنيع (manufacturing cost rates) |

**Why refuse instead of allowing it and handling it downstream.** These records read the product
through the ordinary relation, which hides archived rows, and some of them dereference it without
a null check (`OrderItemResource::product_code`, `SyncOrderItems`). Archiving a sold product would
break the screens of its orders. Restricting the archive to unused products keeps every existing
reader correct with no change to it.

The check runs inside a transaction, after a `SELECT … FOR UPDATE` on the product row. Two
concurrent archive calls cannot both pass. A line added to an order at the very same moment is
not serialised against the archive, because order writes lock the order and not the product.
That window is accepted.

## 3. API

| | route | grant |
|---|---|---|
| archive | `DELETE /products/{product}` | `products.archive` |
| the archive | `GET /products/archive` (same filters as `GET /products`) | `products.view` + `products.archive` |
| restore | `POST /products/{product}/restore` (binding `withTrashed()`) | `products.archive` |

- `GET /products/archive` is declared before the `products/{product}` routes, so the word
  "archive" is never read as an id.
- The archive flag is set by the route and never read from the query string.
  `GET /products?archived=1` cannot reach the archive.
- Only the restore route resolves an archived product. Show, update, quote, activation and images
  all answer 404 for one, so an archived product cannot be edited or priced.
- `ProductResource` carries `archived_at`. It is null everywhere except the archive listing and
  the response to an archive call.
- Restoring a product that is not archived is a no-op and returns 200. A restored product keeps
  the `is_active` it had when it was archived.
- Archive and restore are audited as the `deleted` and `restored` events in the product's history.

`products.archive` is a new permission. The administrator role holds every permission by rule.
Other roles get it from the roles screen. `permissions:sync` creates the row on deploy.

## 4. Staff app

- **Product detail page:** a "Delete product" action in the floating menu, in the warning tone,
  behind `products.archive`. It asks for confirmation first. The dialog says the product moves to
  the archive and can be restored, and that a product with orders should be stopped instead. A
  refusal shows the server's message as sent. On success the screen hands the archived row back
  (the catalogue drops it through `ProductsCubit.belongs`) and closes.
- **Catalogue:** an archive icon in the app bar, behind `products.archive`, opens the product
  archive screen. The catalogue reloads on return only if something was restored there.
- **Product archive screen** (`/products/archive`): the archived products, with search. Tapping a
  card offers "Restore", and the restored product leaves the list with no reload.
- **Product form (edit only):** a "Product active" switch, sent as `is_active` on `PUT /products/{id}`.
  The add form does not show it, because a new product starts active.

## 5. Deploy

No migration: `products.deleted_at` already exists. After the code is in place, run
`permissions:sync`, then `optimize`, then reload PHP-FPM.
