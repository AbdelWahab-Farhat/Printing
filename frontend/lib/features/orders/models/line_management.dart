import 'package:dayaa/features/orders/models/transition_field.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'line_management.freezed.dart';
part 'line_management.g.dart';

/// "Manage order lines" as the server described it for one order — `manage_lines`.
///
/// **This app holds none of its rules.** Which box is open, which is locked and why, its label,
/// its unit, its bounds: all of it arrives here, built by `ManageLineFields` on the server, and
/// the endpoint validates against the same description. Opening or locking a box is a change
/// on the server alone.
@freezed
abstract class LineManagement with _$LineManagement {
  const factory LineManagement({
    /// Whether the screen opens at all. When false, [reason] says why and every box is locked.
    @Default(false) bool available,
    String? reason,

    /// A fingerprint of this description, sent back with a save so the server can refuse one
    /// built on a screen that is no longer the order.
    @Default('') String version,
    @Default(<ManagedLine>[]) List<ManagedLine> lines,

    /// Sentences for the whole screen — "the price follows the quantity", "the order is with the carrier…". Read,
    /// never answered.
    @Default(<TransitionField>[]) List<TransitionField> notices,
  }) = _LineManagement;

  const LineManagement._();

  factory LineManagement.fromJson(Map<String, dynamic> json) => _$LineManagementFromJson(json);

  /// Every box of every line, in screen order.
  List<TransitionField> get fields => [for (final line in lines) ...line.fields];

  TransitionField? field(String key) {
    for (final field in fields) {
      if (field.key == key) return field;
    }

    return null;
  }
}

/// One line on the screen: what it is, what it costs now, and its boxes.
@freezed
abstract class ManagedLine with _$ManagedLine {
  const factory ManagedLine({
    required int id,
    required String title,

    /// Shown, never sent — the price follows the quantity on the server.
    @JsonKey(name: 'unit_price') String? unitPrice,
    @JsonKey(name: 'line_total') String? lineTotal,
    @Default(<TransitionField>[]) List<TransitionField> fields,
  }) = _ManagedLine;

  factory ManagedLine.fromJson(Map<String, dynamic> json) => _$ManagedLineFromJson(json);
}

/// One line changed through "Manage order lines" — `line_edits` on the order. Read-only: the
/// server never rewrites one.
@freezed
abstract class OrderLineEdit with _$OrderLineEdit {
  const factory OrderLineEdit({
    required int id,
    @JsonKey(name: 'order_item_id') required int orderItemId,
    String? title,
    @JsonKey(name: 'user_name') String? userName,
    @JsonKey(name: 'order_status_label') String? orderStatusLabel,
    @JsonKey(name: 'quantity_before') required String quantityBefore,
    @JsonKey(name: 'quantity_after') required String quantityAfter,
    @JsonKey(name: 'stock_quantity_before') String? stockQuantityBefore,
    @JsonKey(name: 'stock_quantity_after') String? stockQuantityAfter,
    @JsonKey(name: 'unit_price_before') String? unitPriceBefore,
    @JsonKey(name: 'unit_price_after') String? unitPriceAfter,
    @JsonKey(name: 'line_total_before') String? lineTotalBefore,
    @JsonKey(name: 'line_total_after') String? lineTotalAfter,
    @JsonKey(name: 'grand_total_before') required String grandTotalBefore,
    @JsonKey(name: 'grand_total_after') required String grandTotalAfter,
    @JsonKey(name: 'created_at') String? createdAt,
  }) = _OrderLineEdit;

  factory OrderLineEdit.fromJson(Map<String, dynamic> json) => _$OrderLineEditFromJson(json);
}

/// What a save would do, before it is made — the server's own arithmetic, from
/// `POST /orders/{id}/lines/preview`. The confirmation reads it; nothing is worked out here.
@freezed
abstract class LineEditPreview with _$LineEditPreview {
  const factory LineEditPreview({
    @JsonKey(name: 'grand_total_before') required String grandTotalBefore,
    @JsonKey(name: 'grand_total_after') required String grandTotalAfter,
    @Default(<LineEditPreviewLine>[]) List<LineEditPreviewLine> lines,
  }) = _LineEditPreview;

  factory LineEditPreview.fromJson(Map<String, dynamic> json) => _$LineEditPreviewFromJson(json);
}

@freezed
abstract class LineEditPreviewLine with _$LineEditPreviewLine {
  const factory LineEditPreviewLine({
    required int id,
    required String title,
    String? unit,
    @JsonKey(name: 'stock_unit') String? stockUnit,
    @JsonKey(name: 'quantity_before') required String quantityBefore,
    @JsonKey(name: 'quantity_after') required String quantityAfter,
    @JsonKey(name: 'stock_quantity_before') String? stockQuantityBefore,
    @JsonKey(name: 'stock_quantity_after') String? stockQuantityAfter,
    @JsonKey(name: 'line_total_before') String? lineTotalBefore,
    @JsonKey(name: 'line_total_after') String? lineTotalAfter,
  }) = _LineEditPreviewLine;

  factory LineEditPreviewLine.fromJson(Map<String, dynamic> json) =>
      _$LineEditPreviewLineFromJson(json);
}
