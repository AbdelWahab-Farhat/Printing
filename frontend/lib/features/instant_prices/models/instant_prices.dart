import 'package:freezed_annotation/freezed_annotation.dart';

part 'instant_prices.freezed.dart';
part 'instant_prices.g.dart';

/// «البيع الفوري» on the home screen: every product the counter may sell, its prices now, and
/// what changed since this employee last looked (INSTANT-PRICES-HANDOVER.md §4.5).
///
/// The prices are the ones an instant order is priced from — the app holds no list of its own
/// and never invents a figure (spec §8).
@freezed
abstract class InstantPriceBoard with _$InstantPriceBoard {
  const factory InstantPriceBoard({
    @Default(<InstantPriceProduct>[]) List<InstantPriceProduct> products,

    /// The branch whose stock «متوفر» was read from — null when the employee has none.
    NamedRef? branch,
    NamedRef? warehouse,
  }) = _InstantPriceBoard;

  const InstantPriceBoard._();

  factory InstantPriceBoard.fromJson(Map<String, dynamic> json) =>
      _$InstantPriceBoardFromJson(json);

  /// The board with one product replaced — after it was acknowledged, say.
  InstantPriceBoard withProduct(InstantPriceProduct product) =>
      copyWith(products: [for (final p in products) p.id == product.id ? product : p]);
}

/// A branch, a warehouse or a person, by id and name.
@freezed
abstract class NamedRef with _$NamedRef {
  const factory NamedRef({required int id, String? name}) = _NamedRef;

  factory NamedRef.fromJson(Map<String, dynamic> json) => _$NamedRefFromJson(json);
}

/// A lowest and a highest price — one price when they are equal.
@freezed
abstract class PriceRange with _$PriceRange {
  const factory PriceRange({required String min, required String max}) = _PriceRange;

  const PriceRange._();

  factory PriceRange.fromJson(Map<String, dynamic> json) => _$PriceRangeFromJson(json);

  /// Whether every size costs the same — compared as text, which is how the server sends both.
  bool get isSingle => min == max;
}

/// One product card.
@freezed
abstract class InstantPriceProduct with _$InstantPriceProduct {
  const factory InstantPriceProduct({
    required int id,
    required String name,

    /// `kilogram` or `piece`.
    required String unit,

    /// «سعر الكيلو» / «سعر القطعة» — printed under the price.
    @JsonKey(name: 'unit_label') required String unitLabel,

    /// Sent back with «تم الاطلاع على السعر الجديد».
    @JsonKey(name: 'revision_id') required int revisionId,

    /// «صنف جديد».
    @JsonKey(name: 'is_new') @Default(false) bool isNew,
    required PriceRange price,

    /// The prices this employee last saw, struck through — only when one changed.
    PriceRange? previous,

    /// The yellow line above the card: «تم تحديث السعر» and its kin.
    String? alert,
    @JsonKey(name: 'needs_acknowledgement') @Default(false) bool needsAcknowledgement,
    @Default(<InstantPriceSize>[]) List<InstantPriceSize> sizes,
  }) = _InstantPriceProduct;

  const InstantPriceProduct._();

  factory InstantPriceProduct.fromJson(Map<String, dynamic> json) =>
      _$InstantPriceProductFromJson(json);

  /// Whether the card should open on its own: something to read, or prices that differ by size
  /// and so cannot be told from the header (spec §4.2–§4.3).
  bool get opensByItself => needsAcknowledgement || !price.isSingle;

  /// The card as it reads once the employee confirmed reading it: nothing struck, nothing new.
  InstantPriceProduct acknowledged() => copyWith(
    isNew: false,
    previous: null,
    alert: null,
    needsAcknowledgement: false,
    sizes: [for (final size in sizes) size.copyWith(previousPrice: null, isNew: false)],
  );
}

/// One size inside a card.
@freezed
abstract class InstantPriceSize with _$InstantPriceSize {
  const factory InstantPriceSize({
    required int id,
    required String label,
    @JsonKey(name: 'width_cm') int? widthCm,
    @JsonKey(name: 'height_cm') int? heightCm,

    /// The first quantity tier's price.
    required String price,

    /// More than one tier: the price is written «يبدأ من».
    @Default(false) bool tiered,

    /// The price this employee last saw, when it differs.
    @JsonKey(name: 'previous_price') String? previousPrice,

    /// «مقاس جديد».
    @JsonKey(name: 'is_new') @Default(false) bool isNew,

    /// What the branch's warehouse holds — null when there is no branch to ask.
    @JsonKey(name: 'available_quantity') String? availableQuantity,
    @JsonKey(name: 'is_available') bool? isAvailable,
  }) = _InstantPriceSize;

  const InstantPriceSize._();

  factory InstantPriceSize.fromJson(Map<String, dynamic> json) => _$InstantPriceSizeFromJson(json);

  /// Width × height in centimetres, written in that order — `25 × 35` — or null without both.
  String? get dimensions => widthCm == null || heightCm == null ? null : '$widthCm × $heightCm';

  /// «غير متوفر»: the branch's shelf is empty. Unknown availability is not «unavailable».
  bool get isOutOfStock => isAvailable == false;
}

/// «تم الاطلاع على السعر الجديد», as the server recorded it.
@freezed
abstract class InstantPriceAcknowledgement with _$InstantPriceAcknowledgement {
  const factory InstantPriceAcknowledgement({
    @JsonKey(name: 'product_id') required int productId,
    @JsonKey(name: 'revision_id') required int revisionId,
    @JsonKey(name: 'acknowledged_at') String? acknowledgedAt,
  }) = _InstantPriceAcknowledgement;

  factory InstantPriceAcknowledgement.fromJson(Map<String, dynamic> json) =>
      _$InstantPriceAcknowledgementFromJson(json);
}

/// «الاطلاع على الأسعار» on the product page: the product's latest instant-sale price change and,
/// for each employee who takes instant orders, whether they have read it
/// (INSTANT-PRICES-HANDOVER.md §4.9).
@freezed
abstract class InstantPriceReadership with _$InstantPriceReadership {
  const factory InstantPriceReadership({
    /// Null when the product has never been on instant sale.
    InstantPriceChangeInfo? revision,
    @Default(ReadershipCounts()) ReadershipCounts counts,
    @Default(<InstantPriceReader>[]) List<InstantPriceReader> employees,
  }) = _InstantPriceReadership;

  factory InstantPriceReadership.fromJson(Map<String, dynamic> json) =>
      _$InstantPriceReadershipFromJson(json);
}

/// The latest change: when, by whom, and what it was.
@freezed
abstract class InstantPriceChangeInfo with _$InstantPriceChangeInfo {
  const factory InstantPriceChangeInfo({
    required int id,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'changed_by') NamedRef? changedBy,
    required PriceRange price,
    PriceRange? previous,

    /// «تم تحديث السعر», «صنف جديد» … — null for the first price on record.
    String? summary,
  }) = _InstantPriceChangeInfo;

  factory InstantPriceChangeInfo.fromJson(Map<String, dynamic> json) =>
      _$InstantPriceChangeInfoFromJson(json);
}

@freezed
abstract class ReadershipCounts with _$ReadershipCounts {
  const factory ReadershipCounts({
    @Default(0) int seen,
    @JsonKey(name: 'not_seen') @Default(0) int notSeen,
    @JsonKey(name: 'not_required') @Default(0) int notRequired,
  }) = _ReadershipCounts;

  factory ReadershipCounts.fromJson(Map<String, dynamic> json) => _$ReadershipCountsFromJson(json);
}

/// One employee against the latest change.
@freezed
abstract class InstantPriceReader with _$InstantPriceReader {
  const factory InstantPriceReader({
    required int id,
    required String name,

    /// `seen`, `not_seen` or `not_required`.
    required String status,
    @JsonKey(name: 'seen_at') DateTime? seenAt,
  }) = _InstantPriceReader;

  const InstantPriceReader._();

  factory InstantPriceReader.fromJson(Map<String, dynamic> json) =>
      _$InstantPriceReaderFromJson(json);

  bool get hasSeen => status == 'seen';

  bool get isWaiting => status == 'not_seen';
}
