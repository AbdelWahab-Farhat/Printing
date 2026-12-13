part of 'take_order_cubit.dart';

/// Everything the new-order screen can be, and nothing it cannot.
///
/// A Freezed union rather than a class with `isLoading`, `error` and `order` nullable at once:
/// that shape permits `isLoading: true` alongside an error, which is exactly how a spinner ends
/// up stuck on top of a failure message.
@freezed
sealed class TakeOrderState with _$TakeOrderState {
  const factory TakeOrderState.initial() = TakeOrderInitial;

  /// In flight. The form is locked and the button shows a spinner — and the lock is doing real
  /// work here, because a second POST is a second order.
  const factory TakeOrderState.submitting() = TakeOrderSubmitting;

  /// Taken. Carries the order the *server* stored — including the number it allocated, which is
  /// what staff will call this job from now on, and the totals it worked out.
  const factory TakeOrderState.success(Order order) = TakeOrderSuccess;

  /// Several orders taken at once. Carries the bundle the server stored them in.
  const factory TakeOrderState.bundleSuccess(OrderBundle bundle) = TakeOrderBundleSuccess;

  const factory TakeOrderState.failure(Failure failure) = TakeOrderFailure;
}

extension TakeOrderStateX on TakeOrderState {
  bool get isSubmitting => this is TakeOrderSubmitting;

  /// The server's complaint about the whole set of lines — `items` — rather than about one of
  /// them. «الطلبية يجب أن تحتوي على منتج واحد على الأقل» has no row to sit under.
  ///
  /// **[card] is the order's index in a bundle's `orders[]`**, whose complaints arrive keyed
  /// `orders.1.items`; null reads the plain keys of `POST /orders`. Every per-order getter
  /// below takes it the same way.
  String? itemsError({int? card}) => _fieldError(_inCard('items', card));

  /// A complaint about one line, addressed the way Laravel addresses it.
  String? quantityError(int index, {int? card}) =>
      _fieldError(_inCard('items.$index.quantity', card));

  String? unitPriceError(int index, {int? card}) =>
      _fieldError(_inCard('items.$index.unit_price', card));

  String? unitCostError(int index, {int? card}) =>
      _fieldError(_inCard('items.$index.unit_cost', card));

  /// A refusal of one order in a bundle as a whole — `orders.1`, with no field to sit under.
  String? cardError(int card) => _fieldError('orders.$card');

  /// Whether the server said anything about order [card] of a bundle, so the card is marked.
  bool cardHasErrors(int card) => switch (this) {
    TakeOrderFailure(:final failure) => switch (failure) {
      ServerFailure(:final fieldErrors) =>
        fieldErrors?.keys.any((key) => key == 'orders.$card' || key.startsWith('orders.$card.')) ??
            false,
      _ => false,
    },
    _ => false,
  };

  /// Said once for the whole screen, so read bare — or, when the domain refused one order of a
  /// bundle over it (`orders.0.region_id` from `RegionRequiredForCity`), under that order's key.
  String? get cityError => _sharedError('city_id');

  String? get regionError => _sharedError('region_id');

  String? discountError({int? card}) => _fieldError(_inCard('discount', card));

  /// «طلبية تعويض» refused — no grant, no reason, or an original that is not this customer's.
  String? get compensationReasonError =>
      _fieldError('compensation_reason') ?? _fieldError('compensation_note') ?? _fieldError('is_compensation');

  String? get compensatesOrderError => _fieldError('compensates_order_id');

  String? designFeeError({int? card}) => _fieldError(_inCard('design_fee', card));

  /// Why the artwork was refused, under the picker rather than in a snackbar.
  ///
  /// **Three keys, one place to read them.** The validator complains about the list
  /// (`design_ids`) or about one entry in it (`design_ids.0`), and the domain complains about
  /// `customer_design_id` — its own field name, because that refusal is written once and shared
  /// with the endpoint that attaches a single design to an existing order. All three are the
  /// same sentence to the clerk: this file cannot go on this order.
  ///
  /// The colours are refused under the same picker (PRINT-COLORS.md §9): `print_colors` from the
  /// domain («حدّد ألوان الطباعة لـ…») and `design_colors.*` from the validator.
  String? designsError({int? card}) =>
      _fieldError(_inCard('customer_design_id', card)) ??
      _fieldError(_inCard('design_ids', card)) ??
      _fieldError(_inCard('print_colors', card)) ??
      _firstErrorMatching(_designEntryKey, card) ??
      _firstErrorMatching(_designColorsKey, card);

  String? get recipientPhoneError => _sharedError('recipient_phone');

  /// Why the vendor was refused, under the picker. The validator's «المورد المحدد غير موجود» and
  /// the domain's «الطلبية الوسيطة تحتاج مورداً» both arrive on this key — the second is the
  /// one the form guards against, and the one it paints if a mixed-up product list ever lets
  /// it through.
  String? vendorError({int? card}) => _fieldError(_inCard('vendor_id', card));

  /// True when the server complained about something this form has nowhere to put.
  ///
  /// Those are the only cases that need a snackbar — anything rendered inline would otherwise
  /// be said twice. The ones that matter here are the domain refusals, which carry no `errors`
  /// map at all: a deactivated customer, a shop that belongs to somebody else, a discount from
  /// a clerk without the grant.
  bool get hasUnrenderedErrors => switch (this) {
    TakeOrderFailure(:final failure) => switch (failure) {
      ServerFailure(:final fieldErrors) when fieldErrors != null && fieldErrors.isNotEmpty =>
        fieldErrors.keys.any((key) => !_isRenderedKey(key)),
      // No field errors at all — a 422 from the domain, a 403, a dropped connection. Nothing is
      // inline, so it all has to be said out loud.
      _ => true,
    },
    _ => false,
  };

  /// [field] bare, else the first `orders.N.[field]` — a shared field drawn once on the screen.
  String? _sharedError(String field) =>
      _fieldError(field) ??
      _firstErrorMatching(RegExp(r'^orders\.\d+\.' + RegExp.escape(field) + r'$'), null);

  String? _fieldError(String field) => switch (this) {
    TakeOrderFailure(:final failure) => switch (failure) {
      ServerFailure(:final fieldErrors) => fieldErrors?[field]?.firstOrNull,
      _ => null,
    },
    _ => null,
  };

  /// The first complaint whose key matches, for the fields the server addresses by index.
  ///
  /// The picker shows one message for the whole list: which of five files the validator objected
  /// to is not a distinction the clerk can act on differently, and «التصميم غير موجود» said five
  /// times is not five pieces of information.
  String? _firstErrorMatching(RegExp pattern, int? card) => switch (this) {
    TakeOrderFailure(:final failure) => switch (failure) {
      ServerFailure(:final fieldErrors) => fieldErrors?.entries
          .where((entry) => _matchesInCard(pattern, entry.key, card))
          .map((entry) => entry.value.firstOrNull)
          .nonNulls
          .firstOrNull,
      _ => null,
    },
    _ => null,
  };
}

/// [field] as the server addresses it for order [card] of a bundle, or bare when [card] is null.
String _inCard(String field, int? card) => card == null ? field : 'orders.$card.$field';

/// Whether [key] is [pattern]'s field for order [card] — or the bare field when [card] is null.
bool _matchesInCard(RegExp pattern, String key, int? card) {
  if (card == null) return pattern.hasMatch(key);

  final prefix = 'orders.$card.';

  return key.startsWith(prefix) && pattern.hasMatch(key.substring(prefix.length));
}

/// One entry in the list the artwork was sent as — `design_ids.0`, `design_ids.1`, …
final RegExp _designEntryKey = RegExp(r'^design_ids\.\d+$');

/// Anything about the colours typed for a design — `design_colors.0.print_colors.1.hex`, …
final RegExp _designColorsKey = RegExp(r'^design_colors(\..+)?$');

/// The exact keys the form paints under an input. Everything else goes to a snackbar.
final RegExp _renderedKey = RegExp(
  r'^(items|city_id|region_id|discount|design_fee|recipient_phone|vendor_id'
  r'|customer_design_id|design_ids|print_colors|design_colors(\..+)?'
  r'|items\.\d+\.quantity'
  r'|items\.\d+\.unit_price'
  r'|items\.\d+\.unit_cost'
  r'|items\.\d+\.warehouse_quantity'
  r'|design_ids\.\d+)$',
);

/// A bundle's keys the form paints: `orders.N` on its card, and under `orders.N.` only the
/// fields a card or the shared header actually draws. Anything else — a shop, a delivery payer,
/// a design fee this screen has no box for — goes to the snackbar rather than vanish.
final RegExp _renderedBundleKey = RegExp(
  r'^orders\.\d+(\.(items|city_id|region_id|discount|recipient_phone|vendor_id'
  r'|customer_design_id|design_ids|print_colors|design_colors(\..+)?'
  r'|items\.\d+\.quantity'
  r'|items\.\d+\.unit_price'
  r'|items\.\d+\.unit_cost'
  r'|design_ids\.\d+))?$',
);

bool _isRenderedKey(String key) =>
    _renderedKey.hasMatch(key) || _renderedBundleKey.hasMatch(key);
