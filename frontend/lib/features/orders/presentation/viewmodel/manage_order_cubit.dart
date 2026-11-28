// `show Either` rather than `hide Order`: dartz also exports a `State`, and only the one type
// this file names is worth taking.
import 'package:dartz/dartz.dart' show Either;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/utils/validators.dart';
import 'package:dayaa/features/orders/models/line_management.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/transition_field.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'manage_order_cubit.freezed.dart';

/// «إدارة بنود الطلبية» for one order, opened on the `manage_lines` the server described.
@freezed
abstract class ManageOrderState with _$ManageOrderState {
  const factory ManageOrderState({
    required int orderId,
    required LineManagement management,

    /// What each box holds now, keyed by its field key — `lines.12.quantity`.
    @Default(<String, String>{}) Map<String, String> values,

    /// What the server said about a box, under the key it said it about.
    @Default(<String, String>{}) Map<String, String> errors,

    /// A refusal that names no box on this screen — the whole form, or `lines`.
    String? formError,
    @Default(false) bool isWorking,

    /// The order as the server left it, once a save went through.
    Order? saved,

    /// A failure that is not a refusal: no connection, no grant. Shown, not drawn under a box.
    Failure? failure,
  }) = _ManageOrderState;
}

/// The screen's memory and nothing more.
///
/// **It holds no rule about orders.** Which box is open, which follows which, which one becomes
/// mandatory beside another, what a box may hold: all of it is on the fields the server sent.
/// What this does is remember what was typed, work out which boxes moved, and put each refusal
/// under the key the server named.
class ManageOrderCubit extends Cubit<ManageOrderState> {
  ManageOrderCubit({required Order order, required OrderRepository repository})
    : _repository = repository,
      _opening = _openingValues(order.manageLines),
      super(
        ManageOrderState(
          orderId: order.id,
          management: order.manageLines ?? const LineManagement(),
          values: _openingValues(order.manageLines),
        ),
      );

  final OrderRepository _repository;

  /// What every box opened holding, so a box typed back to its old figure sends nothing.
  final Map<String, String> _opening;

  static Map<String, String> _openingValues(LineManagement? management) => {
    for (final field in management?.fields ?? const <TransitionField>[])
      if (field.value case final value?) field.key: trimDecimals(value),
  };

  /// Whatever was typed into [key]. Clears the refusal that was standing under it.
  void set(String key, String value) {
    final errors = Map<String, String>.of(state.errors)..remove(key);

    emit(
      state.copyWith(
        values: {...state.values, key: value},
        errors: errors,
        formError: null,
        failure: null,
      ),
    );
  }

  /// What the box shows: its own answer, or — for a box that follows another — that one's.
  String? valueOf(TransitionField field) =>
      state.values[field.follows ?? field.key] ?? field.value;

  /// The boxes to send: every open one whose figure moved, and every open one the server made
  /// mandatory beside a box that moved (`required_with`) — sent as it stands, even unchanged.
  Map<String, String> get changes {
    final open = [
      for (final field in state.management.fields)
        if (!field.locked && field.type == TransitionFieldType.number) field,
    ];

    final changed = <String, String>{
      for (final field in open)
        if (_moved(field.key)) field.key: _normalised(state.values[field.key] ?? ''),
    };

    for (final field in open) {
      final partner = field.requiredWith;
      if (partner == null || !changed.containsKey(partner) || changed.containsKey(field.key)) {
        continue;
      }

      final answer = _normalised(state.values[field.key] ?? '');
      if (answer.isNotEmpty) changed[field.key] = answer;
    }

    return changed;
  }

  /// Whether every box the server made mandatory beside a moved one has an answer.
  bool get isComplete {
    final sending = changes;

    return state.management.fields.every(
      (field) =>
          field.locked ||
          field.requiredWith == null ||
          !sending.containsKey(field.requiredWith) ||
          sending.containsKey(field.key),
    );
  }

  bool get canSave =>
      state.management.available && !state.isWorking && changes.isNotEmpty && isComplete;

  /// The server's own figures for this save — every changed line and the order's total, before
  /// and after — for the confirmation. Null when the server refused, which is then drawn.
  Future<LineEditPreview?> preview() async {
    if (!canSave) return null;

    emit(state.copyWith(isWorking: true, formError: null, failure: null));
    final result = await _repository.previewLines(state.orderId, answers: changes);
    if (isClosed) return null;

    return result.fold(
      (failure) {
        _refused(failure);
        return null;
      },
      (preview) {
        emit(state.copyWith(isWorking: false));
        return preview;
      },
    );
  }

  Future<void> save() async {
    if (!canSave) return;

    emit(state.copyWith(isWorking: true, formError: null, failure: null));
    final Either<Failure, Order> result = await _repository.manageLines(
      state.orderId,
      answers: changes,
    );
    if (isClosed) return;

    result.fold(_refused, (order) => emit(state.copyWith(isWorking: false, saved: order)));
  }

  /// Each refusal under the box whose key it names; whatever names no box on screen, once, above
  /// the lines.
  void _refused(Failure failure) {
    if (failure case ServerFailure(:final fieldErrors?) when fieldErrors.isNotEmpty) {
      final underBoxes = <String, String>{
        for (final MapEntry(:key, :value) in fieldErrors.entries)
          if (state.management.field(key) != null && value.isNotEmpty) key: value.first,
      };
      final elsewhere = [
        for (final MapEntry(:key, :value) in fieldErrors.entries)
          if (!underBoxes.containsKey(key)) ...value,
      ];

      emit(
        state.copyWith(
          isWorking: false,
          errors: underBoxes,
          formError: elsewhere.isNotEmpty
              ? elsewhere.first
              : (underBoxes.isEmpty ? failure.message : null),
        ),
      );
      return;
    }

    emit(state.copyWith(isWorking: false, failure: failure));
  }

  bool _moved(String key) {
    final now = _normalised(state.values[key] ?? '');
    final was = _normalised(_opening[key] ?? '');

    return now.isNotEmpty && trimDecimals(now) != trimDecimals(was);
  }

  /// «١٢٫٥» → `12.5`: Arabic-Indic digits and either decimal mark, as the keyboard sends them.
  static String _normalised(String input) =>
      Validators.toWesternDigits(input.trim()).replaceAll('٫', '.').replaceAll(',', '.');
}
