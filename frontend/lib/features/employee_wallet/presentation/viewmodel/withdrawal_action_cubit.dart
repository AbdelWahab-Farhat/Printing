import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/uuid.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/usecases/withdrawal_request_usecases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'withdrawal_action_cubit.freezed.dart';
part 'withdrawal_action_state.dart';

/// One write on a withdrawal request: asking, cancelling, paying or refusing.
///
/// **One per sheet**, and in it one token for each thing sent. The same content again, after a lost
/// connection, carries the same token: the server recognises it and neither asks nor pays twice.
/// **Content that changed gets a token of its own**, because the server answers a known one with
/// what it did the first time, and "sent" would then be said of an amount nobody asked for.
///
/// A tap while a write is on its way does nothing.
class WithdrawalActionCubit extends Cubit<WithdrawalActionState> {
  WithdrawalActionCubit({
    required SubmitWithdrawalRequest submit,
    required CancelWithdrawalRequest cancel,
    required ApproveWithdrawalRequest approve,
    required RejectWithdrawalRequest reject,
  }) : _submit = submit,
       _cancel = cancel,
       _approve = approve,
       _reject = reject,
       super(const WithdrawalActionState.idle());

  final SubmitWithdrawalRequest _submit;
  final CancelWithdrawalRequest _cancel;
  final ApproveWithdrawalRequest _approve;
  final RejectWithdrawalRequest _reject;

  final Map<Object, String> _tokens = {};

  String _tokenOf(Object draft) => _tokens.putIfAbsent(draft, uuidV4);

  Future<void> submit(WithdrawalRequestDraft draft) =>
      _run(() => _submit(draft, clientToken: _tokenOf(draft)));

  Future<void> cancel(int requestId) => _run(() => _cancel(requestId));

  Future<void> approve(int requestId, WithdrawalApprovalDraft draft) =>
      _run(() => _approve(requestId, draft, clientToken: _tokenOf((requestId, draft))));

  Future<void> reject(int requestId, {required String reason}) =>
      _run(() => _reject(requestId, reason: reason));

  Future<void> _run(Future<Either<Failure, WithdrawalRequestWrite>> Function() write) async {
    if (state is WithdrawalActionWorking) return;

    emit(const WithdrawalActionState.working());

    final result = await write();

    if (isClosed) return;

    emit(
      result.fold(
        (failure) => WithdrawalActionState.failed(failure),
        (written) => WithdrawalActionState.done(written),
      ),
    );
  }
}
