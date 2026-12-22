import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/widgets/amount_sheet.dart';
import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:dayaa/features/design_tickets/models/design_ticket.dart';
import 'package:flutter/material.dart';

/// جواب [confirmTicketAcceptance]. و`null` مكانه تراجع.
@immutable
class TicketAcceptance {
  const TicketAcceptance({this.pay});

  /// «أجرة المصمم» written by whoever takes it, if they may set it. `null` leaves the ticket's.
  final String? pay;
}

/// السؤال قبل «قبول الطلب»، في القائمة وعلى التذكرة بالكلمات نفسها.
///
/// **A ticket with no pay asks for one, but only of whoever may set it** (`canSetPay`, which the
/// server grants with `design_tickets.set_pay`). Their suggested price is written in the box.
/// Everybody else, and any ticket that already has a pay, gets the plain question: the approver
/// is warned later if the pay was never set.
Future<TicketAcceptance?> confirmTicketAcceptance(
  BuildContext context,
  DesignTicket ticket,
) async {
  const title = 'قبول الطلب؟';
  const confirmLabel = 'قبول الطلب';
  final description = 'ستصبح أنت المصمم المسؤول عن «${ticket.title}»، ولن يستطيع مصمم آخر أخذها.';

  if (ticket.designerPay != null || !ticket.canSetPay) {
    final confirmed = await showCustomDialog(
      context: context,
      title: title,
      description: description,
      confirmLabel: confirmLabel,
    );

    return (confirmed ?? false) ? const TicketAcceptance() : null;
  }

  final choice = await showAmountSheet(
    context: context,
    title: title,
    description: description,
    label: 'أجرة المصمم',
    confirmLabel: confirmLabel,
    initial: ticket.suggestedPay ?? sl<Session>().user?.designService?.suggestedPrice,
  );

  return choice == null ? null : TicketAcceptance(pay: choice.amount);
}
