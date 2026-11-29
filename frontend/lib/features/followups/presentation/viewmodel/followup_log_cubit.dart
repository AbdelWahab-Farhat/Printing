import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One customer's «سجل المتابعة»: read it, add to it, and switch «لا يرغب بالتواصل».
class FollowupLogCubit extends Cubit<FollowupLogState> {
  FollowupLogCubit({
    required FollowupRepository repository,
    required this.customerId,
  }) : _repository = repository,
       super(const FollowupLogLoading());

  final FollowupRepository _repository;
  final int customerId;

  Future<void> load() async {
    if (state is! FollowupLogLoaded) emit(const FollowupLogLoading());

    final result = await _repository.log(customerId);

    if (isClosed) return;

    emit(result.fold(FollowupLogFailure.new, FollowupLogLoaded.new));
  }

  /// Records from the customer page — the server puts it on the open task when there is one.
  Future<Failure?> record(
    FollowupOutcome outcome, {
    String? note,
    DateTime? callbackOn,
    int? orderId,
  }) async {
    final result = await _repository.record(
      customerId: customerId,
      outcome: outcome,
      note: note,
      callbackOn: callbackOn,
      orderId: orderId,
    );

    return _thenReload(
      result.fold<Failure?>((failure) => failure, (_) => null),
    );
  }

  /// The orders «تم إنشاء طلب» may name for this customer.
  Future<Either<Failure, List<FollowupLinkableOrder>>> linkableOrders() =>
      _repository.linkableOrders(customerId);

  Future<Failure?> setOptOut({required bool optOut}) async {
    final result = await _repository.setOptOut(customerId, optOut: optOut);

    return _thenReload(
      result.fold<Failure?>((failure) => failure, (_) => null),
    );
  }

  Future<Failure?> _thenReload(Failure? failure) async {
    if (failure != null || isClosed) return failure;

    await load();

    return null;
  }
}

sealed class FollowupLogState {
  const FollowupLogState();
}

final class FollowupLogLoading extends FollowupLogState {
  const FollowupLogLoading();
}

final class FollowupLogLoaded extends FollowupLogState {
  const FollowupLogLoaded(this.log);

  final FollowupLog log;
}

final class FollowupLogFailure extends FollowupLogState {
  const FollowupLogFailure(this.failure);

  final Failure failure;
}
