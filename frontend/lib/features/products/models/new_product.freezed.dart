// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'new_product.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NewProduct {

/// Omitted by this app: the server generates it from the name and the product's code, so
/// nobody has to invent `shipping-bag` for a product called أكياس الشحن. Kept on the model
/// because the API still accepts a deliberate one from an import.
@JsonKey(includeIfNull: false) String? get slug; String get name;/// Omitted from the body when absent — the API's rule is `nullable`, and sending `null`
/// says something slightly different from not mentioning it.
@JsonKey(includeIfNull: false) String? get description;@JsonKey(includeIfNull: false) List<String>? get features;/// «التصنيف» — the catalogue heading. Required by the API from today on.
@JsonKey(name: 'product_category_id') int get productCategoryId;/// «المادة» — what the product is cut from, and the field that files each of its sizes onto a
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
@JsonKey(name: 'stock_item_group_id', includeIfNull: false) int? get stockItemGroupId;@JsonKey(name: 'pricing_unit') String get pricingUnit;@JsonKey(name: 'pricing_mode') String get pricingMode;/// A decimal string like `'100'`, already normalised out of whatever the keyboard produced.
@JsonKey(name: 'min_order_quantity') String get minOrderQuantity;/// «متاح للبيع الفوري» (INSTANT-ORDERS-PLAN.md §3). Omitted when null, which on an update
/// leaves the product's switch as it is.
@JsonKey(name: 'is_instant_sale', includeIfNull: false) bool? get isInstantSale;/// «المنتج نشط». Omitted when null, which on an update leaves the product as it is and on a
/// create lets the server's default — active — stand. Turning it off is the ordinary way to
/// retire a product that has been sold: it leaves the catalogue and the pickers, and its
/// orders keep pointing at it.
@JsonKey(name: 'is_active', includeIfNull: false) bool? get isActive;/// Sizes. Empty is allowed: a quote-only product can exist before its sizes are known.
 List<NewProductVariant> get variants;
/// Create a copy of NewProduct
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewProductCopyWith<NewProduct> get copyWith => _$NewProductCopyWithImpl<NewProduct>(this as NewProduct, _$identity);

  /// Serializes this NewProduct to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NewProduct;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewProduct&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.features, _this.features)&&(identical(other.productCategoryId, _this.productCategoryId) || other.productCategoryId == _this.productCategoryId)&&(identical(other.stockItemGroupId, _this.stockItemGroupId) || other.stockItemGroupId == _this.stockItemGroupId)&&(identical(other.pricingUnit, _this.pricingUnit) || other.pricingUnit == _this.pricingUnit)&&(identical(other.pricingMode, _this.pricingMode) || other.pricingMode == _this.pricingMode)&&(identical(other.minOrderQuantity, _this.minOrderQuantity) || other.minOrderQuantity == _this.minOrderQuantity)&&(identical(other.isInstantSale, _this.isInstantSale) || other.isInstantSale == _this.isInstantSale)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&const DeepCollectionEquality().equals(other.variants, _this.variants));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NewProduct;
  return Object.hash(runtimeType,_this.slug,_this.name,_this.description,const DeepCollectionEquality().hash(_this.features),_this.productCategoryId,_this.stockItemGroupId,_this.pricingUnit,_this.pricingMode,_this.minOrderQuantity,_this.isInstantSale,_this.isActive,const DeepCollectionEquality().hash(_this.variants));
}

@override
String toString() {
  final _this = this as NewProduct;
  return 'NewProduct(slug: ${_this.slug}, name: ${_this.name}, description: ${_this.description}, features: ${_this.features}, productCategoryId: ${_this.productCategoryId}, stockItemGroupId: ${_this.stockItemGroupId}, pricingUnit: ${_this.pricingUnit}, pricingMode: ${_this.pricingMode}, minOrderQuantity: ${_this.minOrderQuantity}, isInstantSale: ${_this.isInstantSale}, isActive: ${_this.isActive}, variants: ${_this.variants})';
}


}

/// @nodoc
abstract mixin class $NewProductCopyWith<$Res>  {
  factory $NewProductCopyWith(NewProduct value, $Res Function(NewProduct) _then) = _$NewProductCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeIfNull: false) String? slug, String name,@JsonKey(includeIfNull: false) String? description,@JsonKey(includeIfNull: false) List<String>? features,@JsonKey(name: 'product_category_id') int productCategoryId,@JsonKey(name: 'stock_item_group_id', includeIfNull: false) int? stockItemGroupId,@JsonKey(name: 'pricing_unit') String pricingUnit,@JsonKey(name: 'pricing_mode') String pricingMode,@JsonKey(name: 'min_order_quantity') String minOrderQuantity,@JsonKey(name: 'is_instant_sale', includeIfNull: false) bool? isInstantSale,@JsonKey(name: 'is_active', includeIfNull: false) bool? isActive, List<NewProductVariant> variants
});




}
/// @nodoc
class _$NewProductCopyWithImpl<$Res>
    implements $NewProductCopyWith<$Res> {
  _$NewProductCopyWithImpl(this._self, this._then);

  final NewProduct _self;
  final $Res Function(NewProduct) _then;

/// Create a copy of NewProduct
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slug = freezed,Object? name = null,Object? description = freezed,Object? features = freezed,Object? productCategoryId = null,Object? stockItemGroupId = freezed,Object? pricingUnit = null,Object? pricingMode = null,Object? minOrderQuantity = null,Object? isInstantSale = freezed,Object? isActive = freezed,Object? variants = null,}) {
  return _then(NewProduct(
slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,features: freezed == features ? _self.features : features // ignore: cast_nullable_to_non_nullable
as List<String>?,productCategoryId: null == productCategoryId ? _self.productCategoryId : productCategoryId // ignore: cast_nullable_to_non_nullable
as int,stockItemGroupId: freezed == stockItemGroupId ? _self.stockItemGroupId : stockItemGroupId // ignore: cast_nullable_to_non_nullable
as int?,pricingUnit: null == pricingUnit ? _self.pricingUnit : pricingUnit // ignore: cast_nullable_to_non_nullable
as String,pricingMode: null == pricingMode ? _self.pricingMode : pricingMode // ignore: cast_nullable_to_non_nullable
as String,minOrderQuantity: null == minOrderQuantity ? _self.minOrderQuantity : minOrderQuantity // ignore: cast_nullable_to_non_nullable
as String,isInstantSale: freezed == isInstantSale ? _self.isInstantSale : isInstantSale // ignore: cast_nullable_to_non_nullable
as bool?,isActive: freezed == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool?,variants: null == variants ? _self.variants : variants // ignore: cast_nullable_to_non_nullable
as List<NewProductVariant>,
  ));
}

}


/// Adds pattern-matching-related methods to [NewProduct].
extension NewProductPatterns on NewProduct {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewProduct value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewProduct() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewProduct value)  $default,){
final _that = this;
switch (_that) {
case _NewProduct():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewProduct value)?  $default,){
final _that = this;
switch (_that) {
case _NewProduct() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeIfNull: false)  String? slug,  String name, @JsonKey(includeIfNull: false)  String? description, @JsonKey(includeIfNull: false)  List<String>? features, @JsonKey(name: 'product_category_id')  int productCategoryId, @JsonKey(name: 'stock_item_group_id', includeIfNull: false)  int? stockItemGroupId, @JsonKey(name: 'pricing_unit')  String pricingUnit, @JsonKey(name: 'pricing_mode')  String pricingMode, @JsonKey(name: 'min_order_quantity')  String minOrderQuantity, @JsonKey(name: 'is_instant_sale', includeIfNull: false)  bool? isInstantSale, @JsonKey(name: 'is_active', includeIfNull: false)  bool? isActive,  List<NewProductVariant> variants)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewProduct() when $default != null:
return $default(_that.slug,_that.name,_that.description,_that.features,_that.productCategoryId,_that.stockItemGroupId,_that.pricingUnit,_that.pricingMode,_that.minOrderQuantity,_that.isInstantSale,_that.isActive,_that.variants);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeIfNull: false)  String? slug,  String name, @JsonKey(includeIfNull: false)  String? description, @JsonKey(includeIfNull: false)  List<String>? features, @JsonKey(name: 'product_category_id')  int productCategoryId, @JsonKey(name: 'stock_item_group_id', includeIfNull: false)  int? stockItemGroupId, @JsonKey(name: 'pricing_unit')  String pricingUnit, @JsonKey(name: 'pricing_mode')  String pricingMode, @JsonKey(name: 'min_order_quantity')  String minOrderQuantity, @JsonKey(name: 'is_instant_sale', includeIfNull: false)  bool? isInstantSale, @JsonKey(name: 'is_active', includeIfNull: false)  bool? isActive,  List<NewProductVariant> variants)  $default,) {final _that = this;
switch (_that) {
case _NewProduct():
return $default(_that.slug,_that.name,_that.description,_that.features,_that.productCategoryId,_that.stockItemGroupId,_that.pricingUnit,_that.pricingMode,_that.minOrderQuantity,_that.isInstantSale,_that.isActive,_that.variants);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeIfNull: false)  String? slug,  String name, @JsonKey(includeIfNull: false)  String? description, @JsonKey(includeIfNull: false)  List<String>? features, @JsonKey(name: 'product_category_id')  int productCategoryId, @JsonKey(name: 'stock_item_group_id', includeIfNull: false)  int? stockItemGroupId, @JsonKey(name: 'pricing_unit')  String pricingUnit, @JsonKey(name: 'pricing_mode')  String pricingMode, @JsonKey(name: 'min_order_quantity')  String minOrderQuantity, @JsonKey(name: 'is_instant_sale', includeIfNull: false)  bool? isInstantSale, @JsonKey(name: 'is_active', includeIfNull: false)  bool? isActive,  List<NewProductVariant> variants)?  $default,) {final _that = this;
switch (_that) {
case _NewProduct() when $default != null:
return $default(_that.slug,_that.name,_that.description,_that.features,_that.productCategoryId,_that.stockItemGroupId,_that.pricingUnit,_that.pricingMode,_that.minOrderQuantity,_that.isInstantSale,_that.isActive,_that.variants);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NewProduct implements NewProduct {
  const _NewProduct({@JsonKey(includeIfNull: false) this.slug, required this.name, @JsonKey(includeIfNull: false) this.description, @JsonKey(includeIfNull: false)  List<String>? features, @JsonKey(name: 'product_category_id') required this.productCategoryId, @JsonKey(name: 'stock_item_group_id', includeIfNull: false) this.stockItemGroupId, @JsonKey(name: 'pricing_unit') required this.pricingUnit, @JsonKey(name: 'pricing_mode') required this.pricingMode, @JsonKey(name: 'min_order_quantity') required this.minOrderQuantity, @JsonKey(name: 'is_instant_sale', includeIfNull: false) this.isInstantSale, @JsonKey(name: 'is_active', includeIfNull: false) this.isActive,  List<NewProductVariant> variants = const <NewProductVariant>[]}): _features = features,_variants = variants;
  factory _NewProduct.fromJson(Map<String, dynamic> json) => _$NewProductFromJson(json);

/// Omitted by this app: the server generates it from the name and the product's code, so
/// nobody has to invent `shipping-bag` for a product called أكياس الشحن. Kept on the model
/// because the API still accepts a deliberate one from an import.
@override@JsonKey(includeIfNull: false) final  String? slug;
@override final  String name;
/// Omitted from the body when absent — the API's rule is `nullable`, and sending `null`
/// says something slightly different from not mentioning it.
@override@JsonKey(includeIfNull: false) final  String? description;
 final  List<String>? _features;
@override@JsonKey(includeIfNull: false) List<String>? get features {
  final value = _features;
  if (value == null) return null;
  if (_features is EqualUnmodifiableListView) return _features;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// «التصنيف» — the catalogue heading. Required by the API from today on.
@override@JsonKey(name: 'product_category_id') final  int productCategoryId;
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
@override@JsonKey(name: 'stock_item_group_id', includeIfNull: false) final  int? stockItemGroupId;
@override@JsonKey(name: 'pricing_unit') final  String pricingUnit;
@override@JsonKey(name: 'pricing_mode') final  String pricingMode;
/// A decimal string like `'100'`, already normalised out of whatever the keyboard produced.
@override@JsonKey(name: 'min_order_quantity') final  String minOrderQuantity;
/// «متاح للبيع الفوري» (INSTANT-ORDERS-PLAN.md §3). Omitted when null, which on an update
/// leaves the product's switch as it is.
@override@JsonKey(name: 'is_instant_sale', includeIfNull: false) final  bool? isInstantSale;
/// «المنتج نشط». Omitted when null, which on an update leaves the product as it is and on a
/// create lets the server's default — active — stand. Turning it off is the ordinary way to
/// retire a product that has been sold: it leaves the catalogue and the pickers, and its
/// orders keep pointing at it.
@override@JsonKey(name: 'is_active', includeIfNull: false) final  bool? isActive;
/// Sizes. Empty is allowed: a quote-only product can exist before its sizes are known.
 final  List<NewProductVariant> _variants;
/// Sizes. Empty is allowed: a quote-only product can exist before its sizes are known.
@override@JsonKey() List<NewProductVariant> get variants {
  if (_variants is EqualUnmodifiableListView) return _variants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_variants);
}


/// Create a copy of NewProduct
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewProductCopyWith<_NewProduct> get copyWith => __$NewProductCopyWithImpl<_NewProduct>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NewProductToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewProduct&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.features, _features)&&(identical(other.productCategoryId, productCategoryId) || other.productCategoryId == productCategoryId)&&(identical(other.stockItemGroupId, stockItemGroupId) || other.stockItemGroupId == stockItemGroupId)&&(identical(other.pricingUnit, pricingUnit) || other.pricingUnit == pricingUnit)&&(identical(other.pricingMode, pricingMode) || other.pricingMode == pricingMode)&&(identical(other.minOrderQuantity, minOrderQuantity) || other.minOrderQuantity == minOrderQuantity)&&(identical(other.isInstantSale, isInstantSale) || other.isInstantSale == isInstantSale)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other.variants, _variants));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,slug,name,description,const DeepCollectionEquality().hash(_features),productCategoryId,stockItemGroupId,pricingUnit,pricingMode,minOrderQuantity,isInstantSale,isActive,const DeepCollectionEquality().hash(_variants));
}

@override
String toString() {
    return 'NewProduct(slug: $slug, name: $name, description: $description, features: $features, productCategoryId: $productCategoryId, stockItemGroupId: $stockItemGroupId, pricingUnit: $pricingUnit, pricingMode: $pricingMode, minOrderQuantity: $minOrderQuantity, isInstantSale: $isInstantSale, isActive: $isActive, variants: $variants)';
}


}

/// @nodoc
abstract mixin class _$NewProductCopyWith<$Res> implements $NewProductCopyWith<$Res> {
  factory _$NewProductCopyWith(_NewProduct value, $Res Function(_NewProduct) _then) = __$NewProductCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeIfNull: false) String? slug, String name,@JsonKey(includeIfNull: false) String? description,@JsonKey(includeIfNull: false) List<String>? features,@JsonKey(name: 'product_category_id') int productCategoryId,@JsonKey(name: 'stock_item_group_id', includeIfNull: false) int? stockItemGroupId,@JsonKey(name: 'pricing_unit') String pricingUnit,@JsonKey(name: 'pricing_mode') String pricingMode,@JsonKey(name: 'min_order_quantity') String minOrderQuantity,@JsonKey(name: 'is_instant_sale', includeIfNull: false) bool? isInstantSale,@JsonKey(name: 'is_active', includeIfNull: false) bool? isActive, List<NewProductVariant> variants
});




}
/// @nodoc
class __$NewProductCopyWithImpl<$Res>
    implements _$NewProductCopyWith<$Res> {
  __$NewProductCopyWithImpl(this._self, this._then);

  final _NewProduct _self;
  final $Res Function(_NewProduct) _then;

/// Create a copy of NewProduct
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slug = freezed,Object? name = null,Object? description = freezed,Object? features = freezed,Object? productCategoryId = null,Object? stockItemGroupId = freezed,Object? pricingUnit = null,Object? pricingMode = null,Object? minOrderQuantity = null,Object? isInstantSale = freezed,Object? isActive = freezed,Object? variants = null,}) {
  return _then(_NewProduct(
slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,features: freezed == features ? _self._features : features // ignore: cast_nullable_to_non_nullable
as List<String>?,productCategoryId: null == productCategoryId ? _self.productCategoryId : productCategoryId // ignore: cast_nullable_to_non_nullable
as int,stockItemGroupId: freezed == stockItemGroupId ? _self.stockItemGroupId : stockItemGroupId // ignore: cast_nullable_to_non_nullable
as int?,pricingUnit: null == pricingUnit ? _self.pricingUnit : pricingUnit // ignore: cast_nullable_to_non_nullable
as String,pricingMode: null == pricingMode ? _self.pricingMode : pricingMode // ignore: cast_nullable_to_non_nullable
as String,minOrderQuantity: null == minOrderQuantity ? _self.minOrderQuantity : minOrderQuantity // ignore: cast_nullable_to_non_nullable
as String,isInstantSale: freezed == isInstantSale ? _self.isInstantSale : isInstantSale // ignore: cast_nullable_to_non_nullable
as bool?,isActive: freezed == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool?,variants: null == variants ? _self._variants : variants // ignore: cast_nullable_to_non_nullable
as List<NewProductVariant>,
  ));
}


}


/// @nodoc
mixin _$NewProductVariant {

/// **The id of a size that already exists, and the reason editing works at all.**
///
/// `PUT /products/{id}` makes the list match exactly: a size carrying an id is updated in
/// place, one without is created, and one left out is *removed*. Sending an existing size
/// without its id would therefore delete it and create a lookalike — and the order lines
/// pointing at the old row would be pointing at a deleted size.
///
/// Null when creating, and omitted from the body then.
@JsonKey(includeIfNull: false) int? get id;/// **The shelf this size draws from — and the field that will bite whoever forgets it.**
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
@JsonKey(name: 'stock_item_id', includeIfNull: false) int? get stockItemId;/// «سعر التكلفة» — what a vendor charges us for this size. Only a size under a وسيط heading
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
@JsonKey(name: 'cost_price', includeIfNull: false) String? get costPrice; String get label;/// Strings, not `int`s, and deliberately.
///
/// `٢٥` is what a Libyan keyboard produces and `int.tryParse('٢٥')` is null. Parsing in the
/// page would drop the dimension silently — the server accepts a null width, so nothing
/// would complain and nobody would find out. Held as text here, normalised in
/// [CreateProduct], which is the one file that converts anything.
@JsonKey(name: 'width_cm', includeIfNull: false) int? get widthCm;@JsonKey(name: 'height_cm', includeIfNull: false) int? get heightCm;@JsonKey(name: 'price_tiers') List<NewPriceTier> get priceTiers;
/// Create a copy of NewProductVariant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewProductVariantCopyWith<NewProductVariant> get copyWith => _$NewProductVariantCopyWithImpl<NewProductVariant>(this as NewProductVariant, _$identity);

  /// Serializes this NewProductVariant to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NewProductVariant;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewProductVariant&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.stockItemId, _this.stockItemId) || other.stockItemId == _this.stockItemId)&&(identical(other.costPrice, _this.costPrice) || other.costPrice == _this.costPrice)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.widthCm, _this.widthCm) || other.widthCm == _this.widthCm)&&(identical(other.heightCm, _this.heightCm) || other.heightCm == _this.heightCm)&&const DeepCollectionEquality().equals(other.priceTiers, _this.priceTiers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NewProductVariant;
  return Object.hash(runtimeType,_this.id,_this.stockItemId,_this.costPrice,_this.label,_this.widthCm,_this.heightCm,const DeepCollectionEquality().hash(_this.priceTiers));
}

@override
String toString() {
  final _this = this as NewProductVariant;
  return 'NewProductVariant(id: ${_this.id}, stockItemId: ${_this.stockItemId}, costPrice: ${_this.costPrice}, label: ${_this.label}, widthCm: ${_this.widthCm}, heightCm: ${_this.heightCm}, priceTiers: ${_this.priceTiers})';
}


}

/// @nodoc
abstract mixin class $NewProductVariantCopyWith<$Res>  {
  factory $NewProductVariantCopyWith(NewProductVariant value, $Res Function(NewProductVariant) _then) = _$NewProductVariantCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeIfNull: false) int? id,@JsonKey(name: 'stock_item_id', includeIfNull: false) int? stockItemId,@JsonKey(name: 'cost_price', includeIfNull: false) String? costPrice, String label,@JsonKey(name: 'width_cm', includeIfNull: false) int? widthCm,@JsonKey(name: 'height_cm', includeIfNull: false) int? heightCm,@JsonKey(name: 'price_tiers') List<NewPriceTier> priceTiers
});




}
/// @nodoc
class _$NewProductVariantCopyWithImpl<$Res>
    implements $NewProductVariantCopyWith<$Res> {
  _$NewProductVariantCopyWithImpl(this._self, this._then);

  final NewProductVariant _self;
  final $Res Function(NewProductVariant) _then;

/// Create a copy of NewProductVariant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? stockItemId = freezed,Object? costPrice = freezed,Object? label = null,Object? widthCm = freezed,Object? heightCm = freezed,Object? priceTiers = null,}) {
  return _then(NewProductVariant(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,stockItemId: freezed == stockItemId ? _self.stockItemId : stockItemId // ignore: cast_nullable_to_non_nullable
as int?,costPrice: freezed == costPrice ? _self.costPrice : costPrice // ignore: cast_nullable_to_non_nullable
as String?,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,widthCm: freezed == widthCm ? _self.widthCm : widthCm // ignore: cast_nullable_to_non_nullable
as int?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as int?,priceTiers: null == priceTiers ? _self.priceTiers : priceTiers // ignore: cast_nullable_to_non_nullable
as List<NewPriceTier>,
  ));
}

}


/// Adds pattern-matching-related methods to [NewProductVariant].
extension NewProductVariantPatterns on NewProductVariant {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewProductVariant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewProductVariant() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewProductVariant value)  $default,){
final _that = this;
switch (_that) {
case _NewProductVariant():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewProductVariant value)?  $default,){
final _that = this;
switch (_that) {
case _NewProductVariant() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeIfNull: false)  int? id, @JsonKey(name: 'stock_item_id', includeIfNull: false)  int? stockItemId, @JsonKey(name: 'cost_price', includeIfNull: false)  String? costPrice,  String label, @JsonKey(name: 'width_cm', includeIfNull: false)  int? widthCm, @JsonKey(name: 'height_cm', includeIfNull: false)  int? heightCm, @JsonKey(name: 'price_tiers')  List<NewPriceTier> priceTiers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewProductVariant() when $default != null:
return $default(_that.id,_that.stockItemId,_that.costPrice,_that.label,_that.widthCm,_that.heightCm,_that.priceTiers);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeIfNull: false)  int? id, @JsonKey(name: 'stock_item_id', includeIfNull: false)  int? stockItemId, @JsonKey(name: 'cost_price', includeIfNull: false)  String? costPrice,  String label, @JsonKey(name: 'width_cm', includeIfNull: false)  int? widthCm, @JsonKey(name: 'height_cm', includeIfNull: false)  int? heightCm, @JsonKey(name: 'price_tiers')  List<NewPriceTier> priceTiers)  $default,) {final _that = this;
switch (_that) {
case _NewProductVariant():
return $default(_that.id,_that.stockItemId,_that.costPrice,_that.label,_that.widthCm,_that.heightCm,_that.priceTiers);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeIfNull: false)  int? id, @JsonKey(name: 'stock_item_id', includeIfNull: false)  int? stockItemId, @JsonKey(name: 'cost_price', includeIfNull: false)  String? costPrice,  String label, @JsonKey(name: 'width_cm', includeIfNull: false)  int? widthCm, @JsonKey(name: 'height_cm', includeIfNull: false)  int? heightCm, @JsonKey(name: 'price_tiers')  List<NewPriceTier> priceTiers)?  $default,) {final _that = this;
switch (_that) {
case _NewProductVariant() when $default != null:
return $default(_that.id,_that.stockItemId,_that.costPrice,_that.label,_that.widthCm,_that.heightCm,_that.priceTiers);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NewProductVariant implements NewProductVariant {
  const _NewProductVariant({@JsonKey(includeIfNull: false) this.id, @JsonKey(name: 'stock_item_id', includeIfNull: false) this.stockItemId, @JsonKey(name: 'cost_price', includeIfNull: false) this.costPrice, required this.label, @JsonKey(name: 'width_cm', includeIfNull: false) this.widthCm, @JsonKey(name: 'height_cm', includeIfNull: false) this.heightCm, @JsonKey(name: 'price_tiers')  List<NewPriceTier> priceTiers = const <NewPriceTier>[]}): _priceTiers = priceTiers;
  factory _NewProductVariant.fromJson(Map<String, dynamic> json) => _$NewProductVariantFromJson(json);

/// **The id of a size that already exists, and the reason editing works at all.**
///
/// `PUT /products/{id}` makes the list match exactly: a size carrying an id is updated in
/// place, one without is created, and one left out is *removed*. Sending an existing size
/// without its id would therefore delete it and create a lookalike — and the order lines
/// pointing at the old row would be pointing at a deleted size.
///
/// Null when creating, and omitted from the body then.
@override@JsonKey(includeIfNull: false) final  int? id;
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
@override@JsonKey(name: 'stock_item_id', includeIfNull: false) final  int? stockItemId;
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
@override@JsonKey(name: 'cost_price', includeIfNull: false) final  String? costPrice;
@override final  String label;
/// Strings, not `int`s, and deliberately.
///
/// `٢٥` is what a Libyan keyboard produces and `int.tryParse('٢٥')` is null. Parsing in the
/// page would drop the dimension silently — the server accepts a null width, so nothing
/// would complain and nobody would find out. Held as text here, normalised in
/// [CreateProduct], which is the one file that converts anything.
@override@JsonKey(name: 'width_cm', includeIfNull: false) final  int? widthCm;
@override@JsonKey(name: 'height_cm', includeIfNull: false) final  int? heightCm;
 final  List<NewPriceTier> _priceTiers;
@override@JsonKey(name: 'price_tiers') List<NewPriceTier> get priceTiers {
  if (_priceTiers is EqualUnmodifiableListView) return _priceTiers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_priceTiers);
}


/// Create a copy of NewProductVariant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewProductVariantCopyWith<_NewProductVariant> get copyWith => __$NewProductVariantCopyWithImpl<_NewProductVariant>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NewProductVariantToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewProductVariant&&(identical(other.id, id) || other.id == id)&&(identical(other.stockItemId, stockItemId) || other.stockItemId == stockItemId)&&(identical(other.costPrice, costPrice) || other.costPrice == costPrice)&&(identical(other.label, label) || other.label == label)&&(identical(other.widthCm, widthCm) || other.widthCm == widthCm)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&const DeepCollectionEquality().equals(other.priceTiers, _priceTiers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,stockItemId,costPrice,label,widthCm,heightCm,const DeepCollectionEquality().hash(_priceTiers));
}

@override
String toString() {
    return 'NewProductVariant(id: $id, stockItemId: $stockItemId, costPrice: $costPrice, label: $label, widthCm: $widthCm, heightCm: $heightCm, priceTiers: $priceTiers)';
}


}

/// @nodoc
abstract mixin class _$NewProductVariantCopyWith<$Res> implements $NewProductVariantCopyWith<$Res> {
  factory _$NewProductVariantCopyWith(_NewProductVariant value, $Res Function(_NewProductVariant) _then) = __$NewProductVariantCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeIfNull: false) int? id,@JsonKey(name: 'stock_item_id', includeIfNull: false) int? stockItemId,@JsonKey(name: 'cost_price', includeIfNull: false) String? costPrice, String label,@JsonKey(name: 'width_cm', includeIfNull: false) int? widthCm,@JsonKey(name: 'height_cm', includeIfNull: false) int? heightCm,@JsonKey(name: 'price_tiers') List<NewPriceTier> priceTiers
});




}
/// @nodoc
class __$NewProductVariantCopyWithImpl<$Res>
    implements _$NewProductVariantCopyWith<$Res> {
  __$NewProductVariantCopyWithImpl(this._self, this._then);

  final _NewProductVariant _self;
  final $Res Function(_NewProductVariant) _then;

/// Create a copy of NewProductVariant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? stockItemId = freezed,Object? costPrice = freezed,Object? label = null,Object? widthCm = freezed,Object? heightCm = freezed,Object? priceTiers = null,}) {
  return _then(_NewProductVariant(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,stockItemId: freezed == stockItemId ? _self.stockItemId : stockItemId // ignore: cast_nullable_to_non_nullable
as int?,costPrice: freezed == costPrice ? _self.costPrice : costPrice // ignore: cast_nullable_to_non_nullable
as String?,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,widthCm: freezed == widthCm ? _self.widthCm : widthCm // ignore: cast_nullable_to_non_nullable
as int?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as int?,priceTiers: null == priceTiers ? _self._priceTiers : priceTiers // ignore: cast_nullable_to_non_nullable
as List<NewPriceTier>,
  ));
}


}


/// @nodoc
mixin _$NewPriceTier {

@JsonKey(name: 'min_quantity') String get minQuantity;@JsonKey(name: 'unit_price') String get unitPrice;
/// Create a copy of NewPriceTier
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewPriceTierCopyWith<NewPriceTier> get copyWith => _$NewPriceTierCopyWithImpl<NewPriceTier>(this as NewPriceTier, _$identity);

  /// Serializes this NewPriceTier to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NewPriceTier;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewPriceTier&&(identical(other.minQuantity, _this.minQuantity) || other.minQuantity == _this.minQuantity)&&(identical(other.unitPrice, _this.unitPrice) || other.unitPrice == _this.unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NewPriceTier;
  return Object.hash(runtimeType,_this.minQuantity,_this.unitPrice);
}

@override
String toString() {
  final _this = this as NewPriceTier;
  return 'NewPriceTier(minQuantity: ${_this.minQuantity}, unitPrice: ${_this.unitPrice})';
}


}

/// @nodoc
abstract mixin class $NewPriceTierCopyWith<$Res>  {
  factory $NewPriceTierCopyWith(NewPriceTier value, $Res Function(NewPriceTier) _then) = _$NewPriceTierCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'min_quantity') String minQuantity,@JsonKey(name: 'unit_price') String unitPrice
});




}
/// @nodoc
class _$NewPriceTierCopyWithImpl<$Res>
    implements $NewPriceTierCopyWith<$Res> {
  _$NewPriceTierCopyWithImpl(this._self, this._then);

  final NewPriceTier _self;
  final $Res Function(NewPriceTier) _then;

/// Create a copy of NewPriceTier
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? minQuantity = null,Object? unitPrice = null,}) {
  return _then(NewPriceTier(
minQuantity: null == minQuantity ? _self.minQuantity : minQuantity // ignore: cast_nullable_to_non_nullable
as String,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [NewPriceTier].
extension NewPriceTierPatterns on NewPriceTier {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewPriceTier value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewPriceTier() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewPriceTier value)  $default,){
final _that = this;
switch (_that) {
case _NewPriceTier():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewPriceTier value)?  $default,){
final _that = this;
switch (_that) {
case _NewPriceTier() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'min_quantity')  String minQuantity, @JsonKey(name: 'unit_price')  String unitPrice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewPriceTier() when $default != null:
return $default(_that.minQuantity,_that.unitPrice);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'min_quantity')  String minQuantity, @JsonKey(name: 'unit_price')  String unitPrice)  $default,) {final _that = this;
switch (_that) {
case _NewPriceTier():
return $default(_that.minQuantity,_that.unitPrice);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'min_quantity')  String minQuantity, @JsonKey(name: 'unit_price')  String unitPrice)?  $default,) {final _that = this;
switch (_that) {
case _NewPriceTier() when $default != null:
return $default(_that.minQuantity,_that.unitPrice);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NewPriceTier implements NewPriceTier {
  const _NewPriceTier({@JsonKey(name: 'min_quantity') required this.minQuantity, @JsonKey(name: 'unit_price') required this.unitPrice});
  factory _NewPriceTier.fromJson(Map<String, dynamic> json) => _$NewPriceTierFromJson(json);

@override@JsonKey(name: 'min_quantity') final  String minQuantity;
@override@JsonKey(name: 'unit_price') final  String unitPrice;

/// Create a copy of NewPriceTier
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewPriceTierCopyWith<_NewPriceTier> get copyWith => __$NewPriceTierCopyWithImpl<_NewPriceTier>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NewPriceTierToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewPriceTier&&(identical(other.minQuantity, minQuantity) || other.minQuantity == minQuantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,minQuantity,unitPrice);
}

@override
String toString() {
    return 'NewPriceTier(minQuantity: $minQuantity, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class _$NewPriceTierCopyWith<$Res> implements $NewPriceTierCopyWith<$Res> {
  factory _$NewPriceTierCopyWith(_NewPriceTier value, $Res Function(_NewPriceTier) _then) = __$NewPriceTierCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'min_quantity') String minQuantity,@JsonKey(name: 'unit_price') String unitPrice
});




}
/// @nodoc
class __$NewPriceTierCopyWithImpl<$Res>
    implements _$NewPriceTierCopyWith<$Res> {
  __$NewPriceTierCopyWithImpl(this._self, this._then);

  final _NewPriceTier _self;
  final $Res Function(_NewPriceTier) _then;

/// Create a copy of NewPriceTier
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? minQuantity = null,Object? unitPrice = null,}) {
  return _then(_NewPriceTier(
minQuantity: null == minQuantity ? _self.minQuantity : minQuantity // ignore: cast_nullable_to_non_nullable
as String,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
