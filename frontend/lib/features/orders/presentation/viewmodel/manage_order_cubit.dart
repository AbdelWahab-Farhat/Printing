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

/// "Manage order lines" for one order, opened on the `manage_lines` the server described.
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

  /// What every box opened holding, so a box typed back to its old figure sends nothing. Read
  /// again with the description after a refusal — see [_reload].
  Map<String, String> _opening;

  static Map<String, String> _openingValues(LineManagement? management) => {
    for (final field in management?.fields ?? const <TransitionField>[])
      if (field.value case final value?) field.key: trimDecimals(value),
  };

  /// Whatever was typed into [key]. Clears the refusal that was standing under it, and empties
  /// every box the server ties to it (`reset_with`) — see [_withResets].
  void set(String key, String value) {
    final errors = Map<String, String>.of(state.errors)..remove(key);

    emit(
      state.copyWith(
        values: _withResets({...state.values, key: value}),
        errors: errors,
        formError: null,
        failure: null,
      ),
    );
  }

  /// **A box whose answer belonged to another box's old value is emptied when that one moves**,
  /// and given its old figure back when that one returns. Which boxes are tied is the server's
  /// `reset_with`; this only applies it. A figure typed after the reset is left alone.
  Map<String, String> _withResets(Map<String, String> values) {
    final result = Map<String, String>.of(values);

    for (final field in state.management.fields) {
      final partner = field.resetWith;
      if (partner == null || field.locked) continue;

      final opening = _opening[field.key] ?? '';
      final current = result[field.key] ?? '';

      if (_movedIn(result, partner)) {
        if (_same(current, opening) && current.isNotEmpty) result[field.key] = '';
      } else if (current.isEmpty) {
        result[field.key] = opening;
      }
    }

    return result;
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
    final result = await _repository.previewLines(
      state.orderId,
      answers: changes,
      version: state.management.version,
    );
    if (isClosed) return null;

    return result.fold(
      (failure) async {
        await _refused(failure);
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
      version: state.management.version,
    );
    if (isClosed) return;

    await result.fold(
      _refused,
      (order) async => emit(state.copyWith(isWorking: false, saved: order)),
    );
  }

  /// Each refusal under the open box whose key it names; whatever names a locked box, or none on
  /// screen, once above the lines — a locked box draws no error, and a sentence nobody can see is
  /// a save nobody can make. After a refusal the description is read again, because the order
  /// may have moved under the screen: a press started, a parcel handed over, a weight corrected.
  Future<void> _refused(Failure failure) async {
    if (failure case ServerFailure(:final fieldErrors?) when fieldErrors.isNotEmpty) {
      final underBoxes = <String, String>{
        for (final MapEntry(:key, :value) in fieldErrors.entries)
          if (state.management.field(key) case final field?
              when !field.locked && value.isNotEmpty)
            key: value.first,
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

      await _reload();
      return;
    }

    emit(state.copyWith(isWorking: false, failure: failure));
  }

  /// Reads `manage_lines` again and redraws on it: boxes now locked drop what was typed in them,
  /// boxes still open keep it, and refusals stay only under boxes that are still open. A failed
  /// read leaves the screen as it was — the refusal above the lines already says what happened.
  Future<void> _reload() async {
    final result = await _repository.order(state.orderId);
    if (isClosed) return;

    result.fold((_) {}, (order) {
      final management = order.manageLines;
      if (management == null) return;

      final typed = changes;
      _opening = _openingValues(management);

      final values = <String, String>{..._opening};
      for (final MapEntry(:key, :value) in typed.entries) {
        if (management.field(key) case final field? when !field.locked) values[key] = value;
      }

      emit(
        state.copyWith(
          management: management,
          errors: {
            for (final MapEntry(:key, :value) in state.errors.entries)
              if (management.field(key) case final field? when !field.locked) key: value,
          },
        ),
      );
      emit(state.copyWith(values: _withResets(values)));
    });
  }

  bool _movedIn(Map<String, String> values, String key) {
    final now = _normalised(values[key] ?? '');

    return now.isNotEmpty && !_same(now, _opening[key] ?? '');
  }

  bool _same(String a, String b) => trimDecimals(_normalised(a)) == trimDecimals(_normalised(b));

  bool _moved(String key) {
    final now = _normalised(state.values[key] ?? '');
    final was = _normalised(_opening[key] ?? '');

    return now.isNotEmpty && trimDecimals(now) != trimDecimals(was);
  }

  /// Arabic-Indic digits and either decimal mark, as the keyboard sends them, to `12.5`.
  static String _normalised(String input) =>
      Validators.toWesternDigits(input.trim()).replaceAll('٫', '.').replaceAll(',', '.');
}
