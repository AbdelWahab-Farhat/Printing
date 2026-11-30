import 'package:freezed_annotation/freezed_annotation.dart';

part 'new_product.freezed.dart';
part 'new_product.g.dart';

/// A product about to be saved — what the form collected, in the shape the API accepts.
///
/// Separate from [Product] because the two are genuinely different things: a `Product` has an
/// id, a code, timestamps and server-computed labels, none of which exist yet. Making the form
/// fill a half-empty `Product` would mean every reader downstream having to wonder which of its
/// fields are real.
///
/// The body is generated rather than assembled in the repository for one reason:
/// `variants[].price_tiers[]` as a hand-written `Map` literal is forty lines reachable only
/// through Dio, where here it is a pure function `flutter test` asserts on directly.
///
/// **`fromJson` is generated too, and never called — do not "tidy it away".** With
/// `@Freezed(toJson: true, fromJson: false)` the generator stops recognising the nested types
/// as serializable and emits `'variants': instance.variants`: Dart objects where the wire needs
/// maps. The request goes out malformed and nothing in the app notices. A few lines of unused
/// generated code is the price of the nesting working at all.
///
/// Money stays a `String` all the way through. Nothing here parses a price.
@freezed
abstract class NewProduct with _$NewProduct {
  const factory NewProduct({
    /// Omitted by this app: the server generates it from the name and the product's code, so
    /// nobody has to invent `shipping-bag` for a product called أكياس الشحن. Kept on the model
    /// because the API still accepts a deliberate one from an import.
    @JsonKey(includeIfNull: false) String? slug,
    required String name,

    /// Omitted from the body when absent — the API's rule is `nullable`, and sending `null`
    /// says something slightly different from not mentioning it.
    @JsonKey(includeIfNull: false) String? description,

    @JsonKey(includeIfNull: false) List<String>? features,

    /// «التصنيف» — the catalogue heading. Required by the API from today on.
    @JsonKey(name: 'product_category_id') required int productCategoryId,

    /// «المادة» — what the product is cut from, and the field that files each of its sizes onto a
    /// shelf on this very save.
    ///
    /// **Omitted from the body when null, and that is load-bearing on an update.** The API's rule
    /// is `nullable`, but its comment is explicit that omitting the key leaves the current
    /// material alone and that there is deliberately no way to *clear* it — clearing would detach
    /// every one of the product's sizes from its shelf in one save, and nobody would find out
    /// until an order was refused at «جاهزة». So «لم يُذكر» is the only thing this app can say,
    /// and `includeIfNull: false` is what says it.
    ///
    /// It is the opposite of [NewProductVariant.stockItemId] in that respect — see there.
    @JsonKey(name: 'stock_item_group_id', includeIfNull: false) int? stockItemGroupId,

    @JsonKey(name: 'pricing_unit') required String pricingUnit,

    @JsonKey(name: 'pricing_mode') required String pricingMode,

    /// A decimal string like `'100'`, already normalised out of whatever the keyboard produced.
    @JsonKey(name: 'min_order_quantity') required String minOrderQuantity,

    /// «متاح للبيع الفوري» (INSTANT-ORDERS-PLAN.md §3). Omitted when null, which on an update
    /// leaves the product's switch as it is.
    @JsonKey(name: 'is_instant_sale', includeIfNull: false) bool? isInstantSale,

    /// «المنتج نشط». Omitted when null, which on an update leaves the product as it is and on a
    /// create lets the server's default — active — stand. Turning it off is the ordinary way to
    /// retire a product that has been sold: it leaves the catalogue and the pickers, and its
    /// orders keep pointing at it.
    @JsonKey(name: 'is_active', includeIfNull: false) bool? isActive,

    /// Sizes. Empty is allowed: a quote-only product can exist before its sizes are known.
    @Default(<NewProductVariant>[]) List<NewProductVariant> variants,
  }) = _NewProduct;

  factory NewProduct.fromJson(Map<String, dynamic> json) => _$NewProductFromJson(json);
}

/// One size, and the price list under it.
@freezed
abstract class NewProductVariant with _$NewProductVariant {
  const factory NewProductVariant({
    /// **The id of a size that already exists, and the reason editing works at all.**
    ///
    /// `PUT /products/{id}` makes the list match exactly: a size carrying an id is updated in
    /// place, one without is created, and one left out is *removed*. Sending an existing size
    /// without its id would therefore delete it and create a lookalike — and the order lines
    /// pointing at the old row would be pointing at a deleted size.
    ///
    /// Null when creating, and omitted from the body then.
    @JsonKey(includeIfNull: false) int? id,

    /// **The shelf this size draws from — and the field that will bite whoever forgets it.**
    ///
    /// `PUT /products/{id}` replaces the whole variant set, and the server resolves each size's
    /// shelf from scratch on every save: an explicit id here wins, otherwise the product's
    /// material supplies one at that size, otherwise the size is left with none. So a size sent
    /// **without** this key does not keep what it had — it is re-resolved, and for a product with
    /// no material that means unlinked. An app that loaded a product, corrected a price and put
    /// the sizes back bare would detach every one of them from its pile, and nobody would find
    /// out until an order failed at «جاهزة».
    ///
    /// This app takes the round-trip: the form seeds every row from `data.variants[].stock_item_id`
    /// and sends it back untouched, so an explicit link survives an edit that had nothing to do
    /// with it. Null is therefore a real answer here — «اترك المادة تقرر» — which is why it is
    /// omitted from the body rather than sent as `null`.
    @JsonKey(name: 'stock_item_id', includeIfNull: false) int? stockItemId,

    /// «سعر التكلفة» — what a vendor charges us for this size. Only a size under a وسيط heading
    /// may carry one; the server refuses it anywhere else with a 422 on `variants.N.cost_price`.
    ///
    /// ⚠️ **Sent on every write, or it is cleared** — the same rule as [stockItemId], and for a
    /// stronger reason: `PUT /products/{id}` replaces the whole variant set, and a size sent
    /// without this key is saved with no cost. The form seeds every row from
    /// `data.variants[].cost_price` and sends it back untouched, or the first price edit wipes
    /// the costs of every other size. Omitted from the body when null so «لم تُحدَّد» stays
    /// distinguishable from «امسحها» in a log.
    ///
    /// A decimal string, normalised in [SaveProduct] like every other number on the form.
    @JsonKey(name: 'cost_price', includeIfNull: false) String? costPrice,

    required String label,

    /// Strings, not `int`s, and deliberately.
    ///
    /// `٢٥` is what a Libyan keyboard produces and `int.tryParse('٢٥')` is null. Parsing in the
    /// page would drop the dimension silently — the server accepts a null width, so nothing
    /// would complain and nobody would find out. Held as text here, normalised in
    /// [CreateProduct], which is the one file that converts anything.
    @JsonKey(name: 'width_cm', includeIfNull: false) int? widthCm,

    @JsonKey(name: 'height_cm', includeIfNull: false) int? heightCm,

    @JsonKey(name: 'price_tiers') @Default(<NewPriceTier>[]) List<NewPriceTier> priceTiers,
  }) = _NewProductVariant;

  factory NewProductVariant.fromJson(Map<String, dynamic> json) =>
      _$NewProductVariantFromJson(json);
}

/// "This many or more, at this price."
@freezed
abstract class NewPriceTier with _$NewPriceTier {
  const factory NewPriceTier({
    @JsonKey(name: 'min_quantity') required String minQuantity,
    @JsonKey(name: 'unit_price') required String unitPrice,
  }) = _NewPriceTier;

  factory NewPriceTier.fromJson(Map<String, dynamic> json) => _$NewPriceTierFromJson(json);
}
