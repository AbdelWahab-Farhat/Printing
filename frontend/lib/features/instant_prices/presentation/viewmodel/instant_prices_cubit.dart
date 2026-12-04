import 'dart:async';

import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/usecases/acknowledge_instant_prices.dart';
import 'package:dayaa/features/instant_prices/usecases/get_instant_prices.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'instant_prices_cubit.freezed.dart';
part 'instant_prices_state.dart';

/// The ViewModel behind «البيع الفوري» on the home screen (INSTANT-PRICES-HANDOVER.md §5).
///
/// Read when the home opens, when the app comes back to the front, on pull-to-refresh and when a
/// push arrives. When the server cannot be reached the last saved prices stay on screen, marked
/// as possibly out of date, and creating an instant order waits until they are confirmed again
/// (spec §8). Nothing is ever shown that the server did not send.
class InstantPricesCubit extends Cubit<InstantPricesState> {
  InstantPricesCubit({
    required GetInstantPrices getPrices,
    required AcknowledgeInstantPrices acknowledge,
    Stream<void>? pushes,
  }) : _getPrices = getPrices,
       _acknowledge = acknowledge,
       super(const InstantPricesState.loading()) {
    _pushes = pushes?.listen((_) => unawaited(refresh()));
  }

  final GetInstantPrices _getPrices;
  final AcknowledgeInstantPrices _acknowledge;
  StreamSubscription<void>? _pushes;

  /// Guards against an older answer landing on top of a newer one.
  int _requestId = 0;

  /// First load: a skeleton, never a made-up price.
  Future<void> load() async {
    emit(const InstantPricesState.loading());
    await _fetch();
  }

  /// Read again over what is on screen; what is shown survives a failure, marked stale.
  Future<void> refresh() async {
    if (state case final InstantPricesLoaded loaded) {
      emit(loaded.copyWith(isRefreshing: true));
      await _fetch(previous: loaded);

      return;
    }

    await load();
  }

  /// «تم الاطلاع على السعر الجديد». Answers the failure for the screen to show — the alert stays
  /// until the server has the confirmation (spec §6, test 21). When the prices changed again in
  /// the meantime the board is read again, so the new change is what waits to be confirmed.
  Future<Failure?> acknowledge(InstantPriceProduct product) async {
    final current = state;
    if (current is! InstantPricesLoaded || current.acknowledging.contains(product.id)) return null;

    emit(current.copyWith(acknowledging: {...current.acknowledging, product.id}));

    final result = await _acknowledge(product);
    if (isClosed) return null;

    return result.fold(
      (failure) {
        _settle(product.id);
        if (failure case ServerFailure(statusCode: 409)) unawaited(refresh());

        return failure;
      },
      (_) {
        _settle(product.id, read: product);

        return null;
      },
    );
  }

  Future<void> _fetch({InstantPricesLoaded? previous}) async {
    final requestId = ++_requestId;
    final result = await _getPrices();
    if (isClosed || requestId != _requestId) return;

    result.fold(
      (failure) {
        final shown = previous?.board ?? _getPrices.lastSaved();

        emit(
          shown == null
              ? InstantPricesState.failure(failure)
              : InstantPricesState.loaded(
                  board: shown,
                  isStale: true,
                  acknowledging: previous?.acknowledging ?? const {},
                ),
        );
      },
      (board) => emit(
        InstantPricesState.loaded(board: board, acknowledging: previous?.acknowledging ?? const {}),
      ),
    );
  }

  /// Takes [productId] out of the in-flight set and, when it was [read], draws it read.
  void _settle(int productId, {InstantPriceProduct? read}) {
    if (state case final InstantPricesLoaded loaded) {
      final shown = loaded.board.products.where((p) => p.id == productId).firstOrNull;

      emit(
        loaded.copyWith(
          acknowledging: {...loaded.acknowledging}..remove(productId),
          // Only the revision that was confirmed: a newer one that arrived meanwhile still waits.
          board: read != null && shown != null && shown.revisionId == read.revisionId
              ? loaded.board.withProduct(shown.acknowledged())
              : loaded.board,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _pushes?.cancel();

    return super.close();
  }
}
