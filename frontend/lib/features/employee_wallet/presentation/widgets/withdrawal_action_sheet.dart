import 'package:dartz/dartz.dart';
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/withdrawal_action_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// How a sheet that writes on a request ended: the request and the wallet after it, or a failure.
///
/// **After any failure the page reads itself again**: the request may no longer be what it drew,
/// and an answer that was lost may have been a yes. The failure is null when the sheet has already
/// said it, so the page does not say it twice.
typedef WithdrawalAnswer = Either<Failure?, WithdrawalRequestWrite>;

/// Opens [sheet] over one [WithdrawalActionCubit], and answers once its write is known.
///
/// The sheet stays open on a refusal the person can act on: under its field when it is one of
/// [fields], as a message otherwise. It closes when the request was already answered, and hands
/// that refusal over. Null means nothing was sent.
///
/// **A sheet left while its write is on its way still answers**: the money may have moved, so the
/// page is told whichever way it ends.
Future<WithdrawalAnswer?> showWithdrawalActionSheet({
  required BuildContext context,
  required Set<String> fields,
  required Widget sheet,
}) async {
  final action = sl<WithdrawalActionCubit>();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider.value(
      value: action,
      child: _ActionListener(fields: fields, child: sheet),
    ),
  );

  final wasLeft = action.state is WithdrawalActionWorking;
  final ended = wasLeft
      ? await action.stream.firstWhere((state) => state is! WithdrawalActionWorking)
      : action.state;

  await action.close();

  return switch (ended) {
    WithdrawalActionDone(:final write) => Right(write),
    WithdrawalActionFailed(:final failure) when wasLeft || failure.isAlreadyDecided => Left(
      failure,
    ),
    WithdrawalActionFailed() => const Left(null),
    _ => null,
  };
}

class _ActionListener extends StatelessWidget {
  const _ActionListener({required this.fields, required this.child});

  final Set<String> fields;
  final Widget child;

  void _listen(BuildContext context, WithdrawalActionState state) {
    final route = ModalRoute.of(context);
    // On its way out already: closing again would close the page under it.
    if (route == null || !route.isActive) return;

    // Whatever was opened over the sheet goes with it.
    void close() => Navigator.of(context)
      ..popUntil((above) => above == route)
      ..pop();

    switch (state) {
      case WithdrawalActionDone():
        close();
      case WithdrawalActionFailed(:final failure) when failure.isAlreadyDecided:
        close();
      case WithdrawalActionFailed(:final failure) when failure.hasErrorsBeyond(fields):
        context.showFailure(failure);
      case _:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WithdrawalActionCubit, WithdrawalActionState>(
      listener: _listen,
      child: child,
    );
  }
}
