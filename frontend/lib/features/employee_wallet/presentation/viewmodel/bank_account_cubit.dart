import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/usecases/withdrawal_request_usecases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'bank_account_cubit.freezed.dart';
part 'bank_account_state.dart';

/// Saving and removing the reader's own bank account. The account itself is read inside the
/// wallet, so each write answers with the wallet after it.
class BankAccountCubit extends Cubit<BankAccountState> {
  BankAccountCubit({required SaveMyBankAccount save, required RemoveMyBankAccount remove})
    : _save = save,
      _remove = remove,
      super(const BankAccountState.idle());

  final SaveMyBankAccount _save;
  final RemoveMyBankAccount _remove;

  Future<void> save(EmployeeBankAccount account) =>
      _run(() => _save(account), busy: const BankAccountState.saving());

  Future<void> remove() => _run(_remove.call, busy: const BankAccountState.removing());

  Future<void> _run(
    Future<Either<Failure, EmployeeWallet>> Function() write, {
    required BankAccountState busy,
  }) async {
    if (state.isBusy) return;

    emit(busy);

    final result = await write();

    if (isClosed) return;

    emit(
      result.fold(
        (failure) => BankAccountState.failed(failure),
        (wallet) => BankAccountState.done(wallet),
      ),
    );
  }
}
