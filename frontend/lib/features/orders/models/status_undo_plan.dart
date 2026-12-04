import 'package:freezed_annotation/freezed_annotation.dart';

part 'status_undo_plan.freezed.dart';
part 'status_undo_plan.g.dart';

/// How one undo question is answered. See `UndoQuestion` on the server.
enum UndoQuestionKind {
  /// A quantity from 0 up to [UndoQuestion.max], in [UndoQuestion.unit] — «كم طُبع؟».
  @JsonValue('number')
  number,

  /// One of [UndoQuestion.options], nothing pre-selected.
  @JsonValue('choice')
  choice,

  /// نعم / لا.
  @JsonValue('yes_no')
  yesNo,

  /// A kind this build has never heard of. The dialog cannot answer it, so it refuses to send
  /// rather than sending something the server will reject.
  unknown,
}

/// One option of a [UndoQuestionKind.choice] question: the wire value and the server's Arabic.
@freezed
abstract class UndoQuestionOption with _$UndoQuestionOption {
  const factory UndoQuestionOption({required String value, required String label}) =
      _UndoQuestionOption;

  factory UndoQuestionOption.fromJson(Map<String, dynamic> json) =>
      _$UndoQuestionOptionFromJson(json);
}

/// A question the undo must have answered before it runs (owner, 2026-11-30): how many bags were
/// printed, whether a scrap was real, whether money taken with the move stays, whether printed
/// bags are still here. The answer goes back under [key] in `answers`.
@freezed
abstract class UndoQuestion with _$UndoQuestion {
  const factory UndoQuestion({
    required String key,
    @JsonKey(unknownEnumValue: UndoQuestionKind.unknown) required UndoQuestionKind kind,
    required String label,
    String? hint,
    @Default(<UndoQuestionOption>[]) List<UndoQuestionOption> options,

    /// The stock unit of a [UndoQuestionKind.number] question, already in Arabic.
    String? unit,

    /// The largest accepted number, as text — the server's decimal, not a parsed double.
    String? max,
  }) = _UndoQuestion;

  factory UndoQuestion.fromJson(Map<String, dynamic> json) => _$UndoQuestionFromJson(json);
}

/// What «تراجع عن الحالة» would do to one order, from `GET /orders/{id}/undo-status`.
///
/// **Every sentence is the server's.** The planner reads what the move being undone actually did
/// (its recorded effects), so this app could not compose [effects] or [warnings] without a copy
/// of the ledger. It only decides how to draw them.
@freezed
abstract class StatusUndoPlan with _$StatusUndoPlan {
  const factory StatusUndoPlan({
    /// The status the order is in now. Sent back as `from_status`, so an order that moved in the
    /// meantime is refused rather than undone one step further than anybody looked at.
    required String from,
    @JsonKey(name: 'from_label') required String fromLabel,

    /// Where the order would land, or null when the undo is refused.
    String? to,
    @JsonKey(name: 'to_label') String? toLabel,

    /// What will be reversed.
    @Default(<String>[]) List<String> effects,

    /// What to know before confirming.
    @Default(<String>[]) List<String> warnings,
    @Default(<UndoQuestion>[]) List<UndoQuestion> questions,

    /// Why the undo is not possible, or null when it is.
    String? refusal,
  }) = _StatusUndoPlan;

  const StatusUndoPlan._();

  factory StatusUndoPlan.fromJson(Map<String, dynamic> json) => _$StatusUndoPlanFromJson(json);

  bool get isRefused => refusal != null;
}
