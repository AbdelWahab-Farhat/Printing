import 'dart:async';

// `show Either` rather than `hide Order`: dartz also exports a `State`, and in a widget file
// that one collides with Flutter's. Only the one type this file names is taken.
import 'package:dartz/dartz.dart' show Either;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/amount_sheet.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:dayaa/core/widgets/app_speed_dial.dart';
import 'package:dayaa/features/audit/models/audit_subject.dart';
import 'package:dayaa/features/carrier/models/nawris_parcel.dart';
import 'package:dayaa/features/carrier/usecases/lodge_order.dart';
import 'package:dayaa/features/carrier/usecases/release_shipment.dart';
import 'package:dayaa/features/carrier/usecases/sync_carrier_money.dart';
import 'package:dayaa/features/investors/presentation/widgets/order_investors_section.dart';
import 'package:dayaa/features/order_bundles/models/bundle_hand_back.dart';
import 'package:dayaa/features/order_bundles/models/bundle_sync.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_chip.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_resend_confirmation.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/pick_bundle_sheet.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_flow.dart';
import 'package:dayaa/features/orders/models/order_payment.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/order_detail_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/order_tickets_cubit.dart';
import 'package:dayaa/features/orders/presentation/widgets/compensation_widgets.dart';
import 'package:dayaa/features/orders/presentation/widgets/delivery_payer_widgets.dart';
import 'package:dayaa/features/orders/presentation/widgets/edit_shortages_sheet.dart';
import 'package:dayaa/features/orders/presentation/widgets/open_ticket_on_order.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_customer_card.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_deposit_card.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_designs_section.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_detail_header.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_invoice_actions.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_items_section.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_money_row.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_ready_message_switch.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_tickets_section.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_timeline.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_totals.dart';
import 'package:dayaa/features/orders/presentation/widgets/record_scrap_sheet.dart';
import 'package:dayaa/features/orders/presentation/widgets/record_vendor_cost_sheet.dart';
import 'package:dayaa/features/orders/presentation/widgets/stock_effect_dialog.dart';
import 'package:dayaa/features/orders/presentation/widgets/undo_status_dialog.dart';
import 'package:dayaa/features/orders/usecases/record_scrap_loss.dart';
import 'package:dayaa/features/orders/usecases/record_vendor_cost.dart';
import 'package:dayaa/features/orders/usecases/set_order_shortages.dart';
import 'package:dayaa/features/shortages/models/shortages_filter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// One order, everything about it, and the moves staff make on it.
///
/// **The moves are drawn from `available_transitions` and from nothing else.** The server sends
/// that list already narrowed to what the signed-in user may do, so this screen holds no copy of
/// the state machine — no "if ready show dispatch", no permission checks of its own. Add a status
/// on the backend and it appears here without an app release; take a permission away and it
/// disappears. A second copy of those rules in Dart is the one that drifts, and it drifts on the
/// side that guards the button.
///
/// **The screen begins with its header rather than with a stack of cards.** Which order this
/// is, whose it is, what state it is in and where it goes are the four facts every visit starts
/// with; they are pinned to the bar — see [OrderDetailHeader] — and the list underneath opens on
/// the invoice instead of scrolling past them.
///
/// **The route is drawn once, at the bottom.** «سجل الحالات» already says where the order has
/// been and where it is; a rail across the top said the same thing a second time in a different
/// shape, and two answers to one question is one answer too many.
///
/// Pops with the updated [Order] when a move succeeded, so the list behind replaces its row
/// instead of re-fetching a page.
class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({required this.orderId, super.key});

  final int orderId;

  @override
  Widget build(BuildContext context) {
    // No ledger Cubit here: the entries live on their own screen, behind their own permission,
    // and this one never reads them. What it shows of the money — the three numbers in the
    // header — travels on the order's own payload.
    return MultiBlocProvider(
      providers: [
        BlocProvider<OrderDetailCubit>(
          create: (_) => sl<OrderDetailCubit>(param1: orderId)..load(),
        ),
        // «التذاكر المرتبطة» is provided here, not in its section, so a ticket opened from the
        // dial's «فتح تذكرة» shows in that list on the way back. Only where it is registered,
        // the same condition that draws the section.
        if (sl.isRegistered<OrderTicketsCubit>())
          BlocProvider<OrderTicketsCubit>(
            create: (_) => sl<OrderTicketsCubit>()..load(orderId),
          ),
      ],
      child: const _OrderDetailView(),
    );
  }
}

class _OrderDetailView extends StatefulWidget {
  const _OrderDetailView();

  @override
  State<_OrderDetailView> createState() => _OrderDetailViewState();
}

/// Stateful for one reason: the moves it makes are all asynchronous, and each one has to know
/// afterwards whether this screen is still on the tree. What moved goes straight to the list
/// behind through `handBack`, so nothing about the order is kept here — the Cubit owns that.
class _OrderDetailViewState extends State<_OrderDetailView> {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderDetailCubit>();

    return Scaffold(
      // The dial pins to the edge that leaves room for its labels in Arabic — see
      // AppSpeedDial's own notes on why the three parts of that only work together.
      floatingActionButtonLocation: AppSpeedDial.location,
      floatingActionButton: BlocBuilder<OrderDetailCubit, OrderDetailState>(
        builder: (context, state) {
          final order = state.order;
          if (order == null) return const SizedBox.shrink();

          return _Actions(
            order: order,
            onChangeStatus: _changeStatus,
            onEdit: _edit,
            onEditShortages: _editShortages,
            onOpenPayments: _openPayments,
            onArchive: _archive,
            onRestore: _restore,
            // The server's answer (grant and timeline); الأرشيف is read off the order. See
            // [Order.canUndoStatus].
            onUndoStatus: order.canUndoStatus ? _undoStatus : null,
          );
        },
      ),
      // No `appBar`: the order's own header *is* the bar — see [OrderDetailHeader] — and it
      // needs the order to draw itself. The two states that have no order yet put a plain one
      // of their own on top, so «رجوع» is never missing.
      body: BlocConsumer<OrderDetailCubit, OrderDetailState>(
        listener: (context, state) {
          // Only when there is still a page underneath: with nothing to fall back to, the
          // body already shows the failure and a snackbar would say it twice.
          if (state case OrderDetailFailure(:final failure)) {
            if (state.order != null) context.showFailure(failure);
          }
        },
        builder: (context, state) => switch (state) {
          OrderDetailLoading() => const _BeforeTheOrder(
            child: Center(child: CircularProgressIndicator()),
          ),
          OrderDetailFailure(:final failure) when state.order == null => _BeforeTheOrder(
            child: _FailureView(message: failure.message, onRetry: cubit.load),
          ),
          _ => RefreshIndicator(
            onRefresh: cubit.load,
            child: _Body(
              order: state.order!,
              // A courtesy, never a boundary: the customer screen refuses on its own. Without
              // the grant the card still shows the three facts the order carries — it simply
              // stops advertising a door that opens onto a 403.
              onOpenCustomer: sl<Session>().can(AppPermission.viewCustomers)
                  ? _openCustomer
                  : null,
              // The same courtesy the customer card is given, and the same grant logic: the
              // product screen refuses on its own, so this only decides whether a door is
              // advertised. Without `products.view` the line still names what was sold.
              onOpenProduct: sl<Session>().can(AppPermission.viewProducts) ? _openProduct : null,
              // **`reports.pnl.view`, and there is no closer grant.** The API publishes the
              // cost side to anybody who may read the order, so this is the app choosing a
              // line rather than enforcing one — and the line it chooses is the one the
              // permission was written for: «هذه هي الشاشة التي تضع الإيراد والتكلفة جنباً
              // إلى جنب», which is a different sensitivity from being allowed to see either
              // alone. A clerk taking orders reads the invoice; what the bags cost us is not
              // part of that job.
              showCosts: sl<Session>().can(AppPermission.viewProfitAndLossReport),
              // **`products.view_cost`, and this one *is* enforced by the API**: the vendor's
              // figures on a وسيط line are omitted from the payload without it, so the grant
              // is checked rather than the null — a null here also means «not a وسيط line».
              // The same grant that guards the catalogue number the line's cost was copied
              // from, because hiding a figure on one screen and sending it on another is a
              // lock on one door of two.
              showOutsourcingCosts: sl<Session>().can(AppPermission.viewProductCost),
              // `inventory.manage`, because scrapping draws stock and posts its FIFO cost —
              // it is a movement on the ledger, exactly like booking a shipment in, and the
              // route is guarded by that same grant rather than by any `orders.*` one.
              onScrap: sl<Session>().can(AppPermission.manageInventory) ? _recordScrap : null,
              // Both grants the route asks for. Which lines it is offered on is the server's
              // answer — `linesAwaitingVendorCost` — and empty for anybody without the second.
              onVendorCost:
                  sl<Session>().can(AppPermission.manageOrders) &&
                      sl<Session>().can(AppPermission.viewProductCost)
                  ? _recordVendorCost
                  : null,
              // Always offered, unlike a sheet that could only ever show the order's own
              // note: the page gathers what was written at every status too, and «لا توجد
              // ملاحظات» is an answer worth reaching rather than a button that vanished.
              onOpenNotes: _openNotes,
              // `logs.view`, not `orders.view`, and that is the server's own line: a history
              // shows what everyone has done, including prices the reader may have no other
              // way to see.
              onOpenLog: sl<Session>().can(AppPermission.viewActivityLogs) ? _openLog : null,
              // "Manage order lines". No grant is asked here: the server describes the screen
              // only to a holder of `orders.edit_fully`, and whether it is open is read in [_Body].
              onManage: _manage,
              // `inventory.view`, the ledger's own grant. Whether this order has drawn anything
              // to show is the order's own condition and is read in [_Body].
              onOpenStock: sl<Session>().can(AppPermission.viewInventory) ? _openStock : null,
              // «إرسال للنورس». `carrier.manage` is the grant — a different one from
              // `orders.manage`, because handing goods to a courier is not editing paperwork.
              // The other two conditions are the order's own and are read in [_Body].
              onSendToCarrier: sl<Session>().can(AppPermission.manageCarrierParcels)
                  ? _sendToCarrier
                  : null,
              onResendShipment: sl<Session>().can(AppPermission.manageCarrierParcels)
                  ? _resendShipment
                  : null,
              onDeleteShipment: sl<Session>().can(AppPermission.manageCarrierParcels)
                  ? _deleteShipment
                  : null,
              onUnlinkShipment: sl<Session>().can(AppPermission.manageCarrierParcels)
                  ? _unlinkShipment
                  : null,
              // «إعادة إبلاغ نورس» on the red line — the same grant as every other carrier act.
              onSyncCarrierMoney: sl<Session>().can(AppPermission.manageCarrierParcels)
                  ? _syncCarrierMoney
                  : null,
              // **مرسومٌ للجميع، ومقفلٌ لمن لا يملك المنح** — قاعدة «مستعجلة» نفسها: «أُرسلت
              // الرسالة أمس» واقعةٌ تُقرأ، ومن يقرأ الطلبية يقرؤها. والقفل ثلاثة أسباب في سطر:
              // لا صلاحية، أو طلبيةٌ في الأرشيف (كل كتابةٍ عليها ٤٠٤)، أو كتابةٌ في الطريق.
              onConfirmReadyMessage:
                  sl<Session>().can(AppPermission.confirmReadyMessage) &&
                      !state.order!.isArchived &&
                      !state.isWorking
                  ? _confirmReadyMessage
                  : null,
              // The return-side twin, on the same grant and the same three locks.
              onConfirmReturnMessage:
                  sl<Session>().can(AppPermission.confirmReadyMessage) &&
                      !state.order!.isArchived &&
                      !state.isWorking
                  ? _confirmReturnMessage
                  : null,
              // The vendor-side twin, on the grant that moves the order to «قيد التصنيع»:
              // whoever hands the job to the vendor tells them. Same three locks.
              onConfirmVendorMessage:
                  sl<Session>().can(AppPermission.moveOrderToManufacturing) &&
                      !state.order!.isArchived &&
                      !state.isWorking
                  ? _confirmVendorMessage
                  : null,
              // **والعربون يُقفل على جواب الخادم لا على المنحة.** `can_confirm_deposit` تحمل
              // المنحة *وقاعدة* أنّ من ادّعى الدفع لا يؤكّده — والثانية لا يملك التطبيق جوابها،
              // فلا يُسأل عنها هنا. ويبقى الأرشيف والكتابة الجارية شرطَي هذه الشاشة كما في كل
              // مفتاحٍ عليها.
              onConfirmDeposit:
                  state.order!.canConfirmDeposit &&
                      !state.order!.isArchived &&
                      !state.isWorking
                  ? _confirmDeposit
                  : null,
              // «من يدفع التوصيل» — the server folds the status and the grant into one answer;
              // the archive and a write in flight are this screen's own two conditions.
              onChangeDeliveryPayer:
                  state.order!.canChangeDeliveryPayer &&
                      !state.order!.isArchived &&
                      !state.isWorking
                  ? _changeDeliveryPayer
                  : null,
              // «طلبية تعويض» — the server folds the lines' status and both grants into one
              // answer; the archive and a write in flight are this screen's own.
              onChangeCompensation:
                  state.order!.canChangeCompensation &&
                      !state.order!.isArchived &&
                      !state.isWorking
                  ? _changeCompensation
                  : null,
              // «أجرة التصميم» — the server folds the status and the grant into one answer.
              onSetDesignFee:
                  state.order!.canSetDesignFee &&
                      !state.order!.isArchived &&
                      !state.isWorking
                  ? _setDesignFee
                  : null,
              // «إضافة إلى مجموعة» / «إزالة من المجموعة» — see [_mayChangeBundle].
              onJoinBundle: _mayChangeBundle(state) && state.order!.bundle == null
                  ? _joinBundle
                  : null,
              onLeaveBundle: _mayChangeBundle(state) && state.order!.bundle != null
                  ? _leaveBundle
                  : null,
              bundleBusy: state.isWorking,
              onOpenBundle: _openBundle,
              onOpenOrder: (id) => context.push(Routes.order(id)).ignore(),
              // لا تقرّر شيئاً — تختار الجملة تحت مفتاحٍ مقفل وحدها. انظر [OrderDepositCard].
              depositClaimedByMe: switch (state.order!.depositClaimedBy) {
                final claimer? => sl<Session>().isSelf(claimer.id),
                null => false,
              },
            ),
          ),
        },
      ),
    );
  }

  /// Hands the order to Nawris.
  ///
  /// **Asked first, because this one leaves the building.** Every other button on this screen
  /// writes to our own database; this creates a parcel in the carrier's system, and an accidental
  /// tap is undone by phoning them. The dialog names the destination, which is the fact worth
  /// checking before a courier is sent to it.
  ///
  /// **The order's status is deliberately left alone.** It stays «جاهزة» until Nawris reports a
  /// courier is holding the parcel, and their webhook moves it then — see `NawrisStatusCode`
  /// case 4. Advancing it here would be this screen claiming a journey had begun on the strength
  /// of an API call.
  Future<void> _sendToCarrier() async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    final destination = [order.cityName, ?order.regionName].join(' — ');

    final confirmed = await showCustomDialog(
      context: context,
      title: 'إرسال الطلبية للنورس؟',
      description: destination.isEmpty
          ? 'ستُنشأ شحنة لدى النورس لهذه الطلبية.'
          : 'ستُنشأ شحنة لدى النورس إلى $destination.',
      confirmLabel: 'إرسال',
    );

    if (!(confirmed ?? false) || !mounted) return;

    final result = await sl<LodgeOrder>()(order.id);

    if (!mounted) return;

    result.fold(
      // The server's own Arabic. This endpoint's refusals are written to be read by the person
      // who pressed the button — «الطلبية ١٢٣ استلام مكتب»، «مدينة ... غير مربوطة بنورس» — so a
      // sentence of ours on top of one of theirs would only bury it.
      (failure) => context.showFailure(failure),
      // Their code, because it is the one fact in the exchange nobody here can reconstruct: it
      // is what a colleague reads down the phone to Nawris.
      (parcel) => context.showSuccess(
        'أُرسلت للنورس — رقم الشحنة ${parcel.code}',
        details: 'الحالة تبقى «جاهزة» حتى يستلمها المندوب',
      ),
    );
  }

  /// Asks the carrier to deliver the same parcel again.
  ///
  /// **Not destructive, and not undoable either** — it puts goods back on a van. Asked plainly,
  /// and the answer names the new parcel's code, because a re-send makes a new one.
  Future<void> _resendShipment() => _releaseShipment(
    title: 'إعادة إرسال الشحنة؟',
    description: 'سيُطلب من النورس توصيلها مرة أخرى بنفس البيانات، وتُفتح شحنة جديدة برقم جديد.',
    confirmLabel: 'إعادة الإرسال',
    destructive: false,
    send: (id) => sl<ResendCarrierShipment>()(id),
    done: 'أُعيد إرسال الشحنة',
    nothing: 'لا توجد شحنة مفتوحة لهذه الطلبية',
  );

  /// Deletes the parcel at Nawris, freeing the order to be sent again.
  ///
  /// **Destructive at their end, so it is asked destructively.** Everything else this screen does
  /// is undone by doing it again; this one reaches into the carrier's system and removes a record
  /// only they can restore.
  Future<void> _deleteShipment() => _releaseShipment(
    title: 'حذف الشحنة من النورس؟',
    description: 'ستُحذف الشحنة لديهم وتتحرّر الطلبية لإرسالها من جديد.',
    confirmLabel: 'حذف',
    destructive: true,
    send: (id) => sl<DeleteCarrierShipment>()(id),
    done: 'حُذفت الشحنة من النورس',
    nothing: 'لا توجد شحنة مفتوحة لهذه الطلبية',
  );

  /// Drops our claim on a parcel without telling Nawris anything.
  Future<void> _unlinkShipment() => _releaseShipment(
    title: 'فكّ ربط الشحنة؟',
    description:
        'لن يُبلَّغ النورس بشيء — هذا للشحنة التي حُذفت من بوابتهم. تتحرّر الطلبية لإرسالها من جديد.',
    confirmLabel: 'فكّ الربط',
    destructive: false,
    send: (id) => sl<UnlinkCarrierShipment>()(id),
    done: 'فُكّ الربط — يمكن إرسالها من جديد',
    nothing: 'لا توجد شحنة مرتبطة بهذه الطلبية',
  );

  /// «إعادة إبلاغ نورس» — the order's money to Nawris again, after they refused a change.
  ///
  /// **Not asked first**: it sends what the order already says, and sending it twice is
  /// harmless. A second refusal is an answer, said in a dialog somebody has to dismiss — the
  /// courier is still collecting the old amount, and the screen re-reads either way so the red
  /// line goes or stays with the truth.
  Future<void> _syncCarrierMoney() async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    final result = await sl<SyncCarrierMoney>()(order.id);

    if (!mounted) return;

    await result.fold(
      (failure) async => context.showFailure(failure),
      (sync) async {
        if (sync == null) {
          context.showSuccess('لا توجد شحنة مفتوحة لهذه الطلبية');
        } else if (sync.told) {
          context.showSuccess('أُبلغت نورس بالمبلغ — ${sync.shouldAsk.grouped}');
        } else {
          await showCustomDialog(
            context: context,
            title: 'لم تقبل نورس التعديل',
            description: sync.warning ?? 'ما زال المندوب يحصّل المبلغ القديم.',
            confirmLabel: 'حسناً',
            cancelLabel: null,
            severity: DialogSeverity.warning,
          );
        }
      },
    );

    if (!mounted) return;

    await cubit.load();
  }

  /// The shape both releases share: ask, send, say which of the two things happened.
  ///
  /// **A null parcel is an answer, not a failure.** The server says «لا توجد شحنة» rather than
  /// refusing, because pressing either of these twice is a person checking — so the success arm
  /// has two sentences and neither of them is red.
  Future<void> _releaseShipment({
    required String title,
    required String description,
    required String confirmLabel,
    required bool destructive,
    required Future<Either<Failure, NawrisParcel?>> Function(int orderId) send,
    required String done,
    required String nothing,
  }) async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    // **Said before the tap, because it cannot be taken back after.** Nawris delivers, returns
    // and deletes a parcel as a whole, so every one of these acts on the other orders in it too —
    // and a person pressing it on one order has no other way to learn that.
    final siblings = order.nawrisParcel?.sharedWith ?? const <SharedParcelOrder>[];
    final shared = siblings.isEmpty
        ? ''
        : '\n\nالشحنة مشتركة، فيشمل هذا أيضاً: ${siblings.map((o) => o.code).join('، ')}.';

    final ask = destructive ? showDestructiveDialog : showCustomDialog;
    final confirmed = await ask(
      context: context,
      title: title,
      description: '$description$shared',
      confirmLabel: confirmLabel,
    );

    if (!(confirmed ?? false) || !mounted) return;

    final result = await send(order.id);

    if (!mounted) return;

    result.fold(
      (failure) => context.showFailure(failure),
      (parcel) => parcel == null
          ? context.showSuccess(nothing)
          : context.showSuccess('$done — رقم الشحنة ${parcel.code}'),
    );
  }

  /// Hands the editing to its own screen, and re-reads whatever it changed.
  ///
  /// Re-read rather than trusting what came back: the totals are the server's arithmetic, an
  /// approved version changes what the order may do next, and this screen is the one that has
  /// to be right about both.
  Future<void> _edit(BuildContext context) async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    // An instant order is edited on its own screen: its branch, customer and road never change
    // (INSTANT-ORDERS-PLAN.md §9).
    final changed = order.isInstant
        ? await context.pushForResult<bool>(Routes.editInstantOrder(order.id), extra: order)
        : await context.pushForResult<bool>(Routes.editOrder(order.id));
    if (changed != true || !context.mounted) return;

    await cubit.load();

    if (!context.mounted) return;

    final updated = cubit.state.order;
    if (updated != null) context.handBack(updated);
  }

  /// "Manage order lines", on a screen of its own; re-read afterwards like every edit here.
  Future<void> _manage() async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    final changed = await context.pushForResult<bool>(Routes.manageOrder(order.id));
    if (changed != true || !mounted) return;

    await cubit.load();
  }

  /// Corrects what is missing, which corrects what the order costs.
  ///
  /// **A sheet rather than a screen**, because it is one number per line and no navigation: the
  /// store is standing over the delivery with the phone in one hand. The send happens here and
  /// not in the sheet, for the same reason every other form on this screen works that way — a
  /// form's answer is what was typed, and what to do about a refusal belongs to the screen that
  /// has somewhere to show it.
  ///
  /// Re-read afterwards rather than trusting what came back: the totals are the server's
  /// arithmetic, and this screen is the one that has to be right about them.
  Future<void> _editShortages(BuildContext context) async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    final lines = order?.items ?? const <OrderItem>[];
    if (order == null || lines.isEmpty) return;

    final shortages = await showEditShortagesSheet(context: context, items: lines);
    if (shortages == null || !context.mounted) return;

    final result = await sl<SetOrderShortages>()(order.id, shortages: shortages);
    if (!context.mounted) return;

    await result.fold(
      (failure) async => context.showFailure(failure),
      (_) async {
        await cubit.load();
        if (!context.mounted) return;

        final updated = cubit.state.order;
        if (updated != null) context.handBack(updated);
      },
    );
  }

  /// Puts an order back after a cancellation made by mistake.
  ///
  /// **The only status this screen writes**, and the exception to the rule at the top of the
  /// file that every move goes through «تغيير الحالة». That screen draws
  /// `available_transitions`, and «إلغاء تام» has none — nothing follows it on the server's map,
  /// which is exactly why the note above the button says so. This is not a move on the map; it
  /// is the undo of one recorded move, it offers no destination to choose and no fields to fill,
  /// so a whole screen for it would be a screen with one button on it.
  ///
  /// The confirmation lives in the dialog because there are two things to say before the tap and
  /// neither fits on a button: where the order lands, and that the stock does **not** come back
  /// off the shelf with it. The send happens here rather than in the dialog, for the reason
  /// every other form on this screen works that way — a form's answer is what was typed, and
  /// what to do about a refusal belongs to the screen that has somewhere to show it.
  ///
  /// Nothing is re-read afterwards: the response *is* the order, with its status, its timeline
  /// and — the one this screen cannot guess — a real `available_transitions` again.
  /// Records — or un-records — that the customer was told their order is ready.
  ///
  /// **No dialog, in either direction.** The tick is a switch on a row somebody is already
  /// reading, and asking «هل أنت متأكد؟» of a mark whose own undo is the same switch is a step
  /// that buys nothing. The untick is that undo.
  ///
  /// The order comes back stamped with who and when, so the row redraws from the answer and the
  /// list behind is handed it — the queue on the home screen drops the row it has just been
  /// marked out of, with no request. See [FilteredOrdersCubit.belongs].
  /// Records that the عربون actually arrived — or takes that back.
  ///
  /// The same shape as [_confirmReadyMessage] below, and the list behind is handed the updated
  /// order for the same reason: «عربون أُعلن ولم يُؤكَّد» is a queue, and a row that has just
  /// been marked out of it should leave without a request.
  Future<void> _confirmDeposit(bool received) async {
    final cubit = context.read<OrderDetailCubit>();

    final failure = await cubit.confirmDepositReceipt(received: received);
    if (!mounted) return;

    if (failure != null) {
      // The server's own Arabic — «لا يمكن لمن نقل الطلبية إلى «عربون مدفوع» أن يؤكّد استلام
      // العربون — يلزم شخص آخر».
      context.showFailure(failure);

      return;
    }

    final updated = cubit.state.order;
    if (updated != null) context.handBack(updated);
  }

  /// «من يدفع التوصيل؟» — the sheet shows what switching does (the server's own warnings), and
  /// nothing is sent until its button is pressed.
  ///
  /// **A refusal at Nawris is said in a dialog somebody has to dismiss**, as a payment's is: the
  /// order says what was decided, but the courier will still charge as before until Nawris is
  /// told again. Orders that changed with it in a shared parcel are named in the confirmation.
  Future<void> _changeDeliveryPayer() async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    final paidBy = await showDeliveryPayerSheet(context: context, order: order);
    if (paidBy == null || !mounted) return;

    final failure = await cubit.changeDeliveryPayer(paidBy: paidBy);
    if (!mounted) return;

    if (failure != null) {
      // The server's own Arabic — «لا يمكن تغيير من يدفع التوصيل وحالة الطلبية «تم الاستلام»».
      context.showFailure(failure);

      return;
    }

    final change = cubit.takeDeliveryPayerChange();

    if (change?.carrier?.warning case final warning?) {
      await showCustomDialog(
        context: context,
        title: 'لم تُبلَّغ نورس',
        description: warning,
        confirmLabel: 'حسناً',
        cancelLabel: null,
        severity: DialogSeverity.warning,
      );

      if (!mounted) return;
    }

    final also = change?.alsoChanged ?? const <String>[];
    final sync = change?.bundleSync;
    context.showSuccess(
      '${paidBy == 'us' ? 'صار التوصيل علينا' : 'صار التوصيل على المستلم'}'
      '${also.isEmpty ? '' : ' — ومعها في الطرد نفسه: ${also.join('، ')}'}'
      '${sync?.summary == null ? '' : ' — ${sync!.summary}'}',
      details: sync?.skippedDetails,
    );

    final updated = cubit.state.order;
    if (updated != null) context.handBack(updated);
  }

  /// «طلبية تعويض» on or off, through its sheet — nothing is sent until its button is pressed.
  /// A refusal is the server's own Arabic (the lines have closed, or a discount is in the way).
  Future<void> _changeCompensation() async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    final choice = await showCompensationSheet(context: context, order: order);
    if (choice == null || !mounted) return;

    final failure = await cubit.changeCompensation(
      isCompensation: choice.isOn,
      reason: choice.reason,
      note: choice.note,
      originalId: choice.originalId,
    );
    if (!mounted) return;

    if (failure != null) {
      context.showFailure(failure);

      return;
    }

    context.showSuccess(choice.isOn ? 'صارت الطلبية طلبية تعويض' : 'صارت الطلبية طلبية عادية');

    final updated = cubit.state.order;
    if (updated != null) context.handBack(updated);
  }

  /// Whether this person may move the order into or out of a bundle.
  ///
  /// The server has the last word (a refusal comes back as its own sentence); these are the
  /// cases where offering the button would be a promise the server never keeps: a closed
  /// order, one whose parcel is already open at the carrier, an instant sale (it is handed
  /// over on the spot), an archived order, or a reader without `orders.manage`. A write in flight does not hide
  /// the buttons (the content would jump); it disables them.
  bool _mayChangeBundle(OrderDetailState state) {
    final order = state.order;
    if (order == null) return false;

    return !order.isClosed &&
        !order.isArchived &&
        !order.isInstant &&
        order.nawrisParcel?.isOpen != true &&
        sl<Session>().can(AppPermission.manageOrders);
  }

  /// Opens the bundle, then re-reads the order: the bundle page can take this order out or
  /// delete the bundle, and the chip here must not outlive that. The list behind takes the new
  /// reading too, for its own tags.
  ///
  /// **What the bundle page held is handed back at once**, before the re-read: the user may go
  /// back again without waiting for it, and the list must not miss what was done over there.
  Future<void> _openBundle(int bundleId) async {
    final cubit = context.read<OrderDetailCubit>();

    final back = await context.pushForResult<BundleHandBack>(Routes.orderBundle(bundleId));
    if (!mounted) return;

    final before = cubit.state.order;
    if (back != null && before != null) context.handBack(_afterBundle(back, before));

    await cubit.load();
    if (!mounted) return;

    if (cubit.state case OrderDetailLoaded(:final order)) context.handBack(order);
  }

  /// The order as [back] leaves it. Without its bundle when it was taken out or the bundle was
  /// deleted, and when the page itself did not know: a row whose bundle is gone is what makes the
  /// list read again (see `BundleTagSync.takeBack`).
  Order _afterBundle(BundleHandBack back, Order before) {
    if (!back.stale) {
      for (final order in back.bundle?.orders ?? const <Order>[]) {
        if (order.id == before.id) return order;
      }
    }

    return before.copyWith(bundle: null);
  }

  /// «إضافة إلى مجموعة»: the customer's open bundles, or a new one.
  Future<void> _joinBundle() async {
    final cubit = context.read<OrderDetailCubit>();

    final picked = await showPickBundleSheet(context: context, loadBundles: cubit.openBundles);
    if (picked == null || !mounted) return;

    var failure = switch (picked.bundleId) {
      final id? => await cubit.joinBundle(id),
      null => await cubit.joinNewBundle(),
    };
    if (!mounted) return;

    // Joining would move the order from «استلام مكتب» to «إعادة إرسال» with the bundle's
    // address: nothing was written, and the server asks first (ORDER-BUNDLES-DESIGN.md §11).
    if ((failure, picked.bundleId) case (final refusal?, final id?)) {
      if (bundleResendCodesOf(refusal) case final codes?) {
        if (!await confirmBundleResend(context, codes) || !mounted) return;

        failure = await cubit.joinBundle(id, confirmBundleResend: true);
        if (!mounted) return;
      }
    }

    if (failure != null) {
      context.showFailure(failure);

      return;
    }

    context.showSuccess('أُضيفت الطلبية إلى المجموعة');

    final updated = cubit.state.order;
    if (updated != null) context.handBack(updated);
  }

  /// «إزالة من المجموعة», asked first: the order leaves the shared parcel plan with it.
  Future<void> _leaveBundle() async {
    final cubit = context.read<OrderDetailCubit>();

    final confirmed = await showCustomDialog(
      context: context,
      title: 'إزالة الطلبية من المجموعة؟',
      description: 'ستبقى الطلبية كما هي، لكنها لن تُحسب ضمن هذه المجموعة.',
      confirmLabel: 'إزالة',
    );
    if (confirmed != true || !mounted) return;

    final failure = await cubit.leaveBundle();
    if (!mounted) return;

    if (failure != null) {
      context.showFailure(failure);

      return;
    }

    context.showSuccess('أُزيلت الطلبية من المجموعة');

    final updated = cubit.state.order;
    if (updated != null) context.handBack(updated);
  }

  /// «أجرة التصميم» through the amount sheet — nothing is sent until «حفظ». An emptied box
  /// clears it. A refusal is the server's own Arabic (the order has closed, or a fraction).
  Future<void> _setDesignFee() async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    final choice = await showAmountSheet(
      context: context,
      title: 'أجرة التصميم',
      label: 'المبلغ',
      confirmLabel: 'حفظ',
      initial: order.hasDesignFee ? order.designFee : null,
    );
    if (choice == null || !mounted) return;

    final failure = await cubit.setDesignFee(choice.amount);
    if (!mounted) return;

    if (failure != null) {
      context.showFailure(failure);

      return;
    }

    context.showSuccess('تم تحديث أجرة التصميم');

    final updated = cubit.state.order;
    if (updated != null) context.handBack(updated);
  }

  Future<void> _confirmReadyMessage(bool sent) async {
    final cubit = context.read<OrderDetailCubit>();

    final failure = await cubit.confirmReadyMessage(sent: sent);
    if (!mounted) return;

    if (failure != null) {
      // The server's own Arabic — «لا تُؤكَّد رسالة الجاهزية قبل أن تبلغ الطلبية حالة «جاهزة»».
      context.showFailure(failure);

      return;
    }

    final updated = cubit.state.order;
    if (updated != null) context.handBack(updated);
  }

  /// The return-side twin of [_confirmReadyMessage]. The list behind is handed the updated order
  /// so a row marked out of «طلبيات راجعة بانتظار التواصل» leaves without a request.
  Future<void> _confirmReturnMessage(bool sent) async {
    final cubit = context.read<OrderDetailCubit>();

    final failure = await cubit.confirmReturnMessage(sent: sent);
    if (!mounted) return;

    if (failure != null) {
      context.showFailure(failure);

      return;
    }

    final updated = cubit.state.order;
    if (updated != null) context.handBack(updated);
  }

  /// The vendor-side twin of [_confirmReadyMessage].
  Future<void> _confirmVendorMessage(bool sent) async {
    final cubit = context.read<OrderDetailCubit>();

    final failure = await cubit.confirmVendorMessage(sent: sent);
    if (!mounted) return;

    if (failure != null) {
      context.showFailure(failure);

      return;
    }

    final updated = cubit.state.order;
    if (updated != null) context.handBack(updated);
  }

  /// «تراجع إلى «X»» — asks the server what the undo would do, shows it, and runs it.
  ///
  /// The plan is read on every tap (see [OrderDetailCubit.previewUndo]); the dialog sends the
  /// request itself so it can hang an unanswered question's error under that question. What it
  /// hands back is a refusal with no box in the dialog — said here, in the server's own Arabic.
  Future<void> _undoStatus(BuildContext context) async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    final preview = await cubit.previewUndo();
    if (preview == null || !context.mounted) return;

    final plan = preview.fold((failure) {
      context.showFailure(failure);

      return null;
    }, (plan) => plan);
    if (plan == null) return;

    final outcome = await showUndoStatusDialog(
      context: context,
      plan: plan,
      send: ({required reason, required answers}) =>
          cubit.undoStatus(fromStatus: plan.from, reason: reason, answers: answers),
    );
    if (outcome == null || !context.mounted) return;

    if (outcome.failure case final failure?) {
      context.showFailure(failure);

      return;
    }

    final updated = cubit.state.order;
    if (updated == null) return;

    // The server's sentence, not one composed here: undoing «جاري التوصيل» deletes the Nawris
    // parcel too, and only the server saw whether the carrier agreed.
    final done = cubit.lastUndo;
    if (done == null) {
      context.showSuccess('رجعت الطلبية إلى «${updated.statusLabel}»');
    } else if (done.parcelLeftAtCarrier) {
      context.showWarning(done.message);
    } else {
      context.showSuccess(done.message);
    }
    context.handBack(updated);
  }

  /// Archives the order — «حذف».
  ///
  /// **Asked with the server's own preview of what it does to the warehouse**, never with a
  /// sentence composed here. `stock_effect` arrives on the order and says whether goods come
  /// back and which ones; §٧ gives the two reasons that has to be the server's: it reaches
  /// every installed build without a release, and it is built from the same accessor the action
  /// reads, so the promise and the act cannot drift.
  ///
  /// **The screen stays open on the archived order.** The response *is* the order, trashed, so
  /// the dial redraws with «استعادة» where «حذف» stood and a mistake is undone from where it was
  /// made. What is handed back is that same row: الطلبيات drops it, and الأرشيف — if this was
  /// opened from there — keeps it.
  Future<void> _archive(BuildContext context) => _moveArchive(
    context,
    title: 'حذف الطلبية؟',
    confirmLabel: 'حذف',
    destructive: true,
    send: (cubit) => cubit.archive(),
    done: 'نُقلت الطلبية إلى الأرشيف',
  );

  /// Brings it back — «استعادة».
  ///
  /// **Not destructive, and not free either**, which is why it asks at all: the goods are drawn
  /// off the shelf a second time, at today's cost. The dialog says both, in the server's words.
  Future<void> _restore(BuildContext context) => _moveArchive(
    context,
    title: 'استعادة الطلبية؟',
    confirmLabel: 'استعادة',
    destructive: false,
    send: (cubit) => cubit.restore(),
    done: 'رجعت الطلبية من الأرشيف',
  );

  /// The shape both share: show the preview, send, and say which way it went.
  ///
  /// The send happens here rather than in the dialog, for the reason every other form on this
  /// screen works that way — a dialog's answer is «yes», and what to do about a refusal belongs
  /// to the screen that has somewhere to show it. And there is a lot to show: «عليها مبلغ
  /// مدفوع»، «لها طرد مفتوح لدى نورس»، «الرصيد لا يكفي»، «المخزن لم يعد موجوداً» are all the
  /// server's, all name what to do next, and not one of them could be written here without this
  /// app holding a copy of a ledger, of a parcel's state at the carrier, and of a shelf.
  Future<void> _moveArchive(
    BuildContext context, {
    required String title,
    required String confirmLabel,
    required bool destructive,
    required Future<Failure?> Function(OrderDetailCubit cubit) send,
    required String done,
  }) async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    // **No preview, no dialog — but never no answer either.** Asking «هل أنت متأكد؟» with
    // nothing underneath it is the one thing §٧ exists to prevent, and a tap that draws nothing
    // and says nothing is the other: this arm used to return here in silence, so «حذف الطلبية»
    // simply did nothing on any order the screen had taken back from «تغيير الحالة» — that
    // response carries no `stock_effect`, and [OrderDetailCubit.replace] keeps it as it is.
    //
    // So it is fetched. The one request this screen makes for something it was not handed, and
    // «lists patch, they do not refresh» allows exactly that: the preview is read off the
    // movement ledger and no amount of arithmetic here reconstructs it. See
    // [OrderDetailCubit.refreshStockEffect], which also says why the last known preview is not
    // kept across a move instead.
    var effect = order.stockEffect;

    if (effect == null) {
      final failure = await cubit.refreshStockEffect();
      if (!context.mounted) return;

      if (failure != null) {
        // The server's own sentence, and it is not parked in the state — so this is the only
        // place it is said. See [OrderDetailCubit.refreshStockEffect].
        context.showFailure(failure);

        return;
      }

      effect = cubit.state.order?.stockEffect;
    }

    if (effect == null) {
      // **The one sentence in this feature written in Dart, and it is written because there is
      // no server sentence to show**: the payload came back without the block — an older build
      // behind the app, or a response trimmed on the way. Loud rather than silent, because a
      // button that does nothing is pressed again, harder.
      context.showError('تعذّر معرفة ما ستفعله هذه العملية بالمخزون — أعد المحاولة');

      return;
    }

    final confirmed = await showStockEffectDialog(
      context: context,
      title: title,
      confirmLabel: confirmLabel,
      effect: effect,
      destructive: destructive,
    );

    if (!(confirmed ?? false) || !context.mounted) return;

    final failure = await send(cubit);

    if (!context.mounted) return;

    if (failure != null) {
      context.showFailure(failure);

      return;
    }

    final updated = cubit.state.order;
    if (updated == null) return;

    context.showSuccess(done);
    context.handBack(updated);
  }

  /// Writes off bags that were ruined making this line.
  ///
  /// **Nothing is re-read afterwards, and that is not an oversight.** A scrap loss is a separate
  /// loss: it never touches the line's own `material_cost`, its `cogs`, or the order's
  /// `total_cogs`, so every number on this screen reads the same one moment later. What moved is
  /// the warehouse balance, and that is a different screen's business. Re-fetching here would
  /// teach the next reader that the totals shift, and one day somebody would build on it.
  ///
  /// The send happens here rather than in the sheet, for the same reason every other form on this
  /// screen works that way — a form's answer is what was typed, and what to do about a refusal
  /// belongs to the screen that has somewhere to show it. And there is a lot to show: «لا يمكن
  /// تسجيل تلف لطلبية لم تدخل مرحلة الطباعة بعد» and «الكمية المتوفرة في المخزن (٥٠) لا تكفي
  /// للكمية المطلوبة (٦٠)» are both the server's, both name what to do next, and neither could be
  /// written here without guessing at the shelf.
  Future<void> _recordScrap(BuildContext context, OrderItem item) async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    final draft = await showRecordScrapSheet(context: context, item: item);
    if (draft == null || !mounted) return;

    final result = await sl<RecordScrapLoss>()(
      order.id,
      item.id,
      quantity: draft.quantity,
      notes: draft.notes,
    );

    if (!mounted) return;

    result.fold(
      // The server's own Arabic, with its field errors underneath it — «الكمية» carries both the
      // number asked for and the number available, which is the whole reason it is worth
      // rendering instead of a sentence of ours.
      (failure) => context.showFailure(failure),
      // The cost is the server's answer, not an echo of anything typed: the storekeeper counted
      // bags, and this is what those particular bags cost according to the batches they came out
      // of. It is the one number in the exchange nobody in the shop knew.
      (entry) => context.showSuccess(
        'سُجّل تلف بتكلفة ${entry.amount.grouped}',
        details: 'خُصمت الكمية من مخزن الطلبية — تكلفة البند وسعر الطلبية لم يتغيّرا',
      ),
    );
  }

  /// Records the vendor's cost for a line that went past «جاهزة» without one.
  ///
  /// **Unlike a scrap, this does move the totals** — the line's cost, the order's `total_cogs`
  /// and the profit beside it — so the order that comes back replaces the one on screen and is
  /// handed to the list behind.
  Future<void> _recordVendorCost(BuildContext context, OrderItem item) async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    final cost = await showRecordVendorCostSheet(context: context, item: item);
    if (cost == null || !context.mounted) return;

    final result = await sl<RecordVendorCost>()(order.id, item.id, unitCost: cost);

    if (!context.mounted) return;

    result.fold(
      (failure) => context.showFailure(failure),
      (updated) {
        cubit.replace(updated);
        context
          ..handBack(updated)
          ..showSuccess('سُجّلت تكلفة المورد');
      },
    );
  }

  /// Hands the money to its own screen, and re-reads whatever it changed.
  ///
  /// Re-read rather than trusting a result: `paid_amount`, `remaining_amount` and
  /// `payment_status` live on the **order's** payload — they are what the three numbers at the
  /// top of this screen draw — and the ledger's page has no way to hand those back. Handed on
  /// to the list behind too, so its row's total is current the moment this screen closes.
  Future<void> _openPayments(BuildContext context) async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    final changed = await context.pushForResult<bool>(
      Routes.orderPayments(order.id),
      extra: order.code,
    );

    if (changed != true || !context.mounted) return;

    await cubit.load();

    if (!context.mounted) return;

    final updated = cubit.state.order;
    if (updated != null) context.handBack(updated);
  }

  /// Opens the customer's own screen.
  ///
  /// The order carries the id whether or not the customer object came with it, so this works on
  /// a cold deep link too. Re-reads on the way back: an edit made over there — a corrected phone
  /// number, a deactivation — is exactly the sort of thing somebody does *because* of the order
  /// they were looking at.
  Future<void> _openCustomer() async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    await context.push(Routes.customer(order.customerId));
    if (!mounted) return;

    await cubit.load();
  }

  /// Opens the catalogue entry a line was sold from.
  ///
  /// Nothing is re-read on the way back: the order's lines are a snapshot taken when it was
  /// placed, and editing the product over there does not — must not — change what this invoice
  /// says. The picture and the code beside them are read fresh on the next load.
  void _openProduct(OrderItem item) {
    context.push(Routes.product(item.productId)).ignore();
  }

  /// Opens everything written on the order, each note beside the status it was written at.
  ///
  /// The order goes with it rather than its id alone: this screen already has it, and the page
  /// would otherwise fetch what is in hand. Nothing comes back — it only reads.
  void _openNotes() {
    final order = context.read<OrderDetailCubit>().state.order;
    if (order == null) return;

    context.push(Routes.orderNotes(order.id), extra: order).ignore();
  }

  /// Opens what has been done to this order — every field anybody changed, and when.
  ///
  /// **A record rather than an action**, which is why it sits in the header beside the notes and
  /// is no longer an arm of the dial: the dial moves the order, edits it and takes money, and
  /// this only ever opens something to read.
  void _openLog() {
    final order = context.read<OrderDetailCubit>().state.order;
    if (order == null) return;

    // Nothing comes back from a log and nothing is re-read afterwards: it is a screen that only
    // reads, so there is no result to wait for.
    context.push(Routes.activityLog(AuditSubject.order, order.id)).ignore();
  }

  /// Opens what this order moved in the warehouse: its draws, what came back, what was scrapped.
  ///
  /// Read-only like the log beside it, so nothing is awaited. The code goes along for the title.
  void _openStock() {
    final order = context.read<OrderDetailCubit>().state.order;
    if (order == null) return;

    context.push(Routes.orderStockMovements(order.id), extra: order.code).ignore();
  }

  /// Hands the move to its own screen, and takes back whatever it did.
  ///
  /// **Nothing about the move is decided here.** The destinations, the fields each of them asks
  /// for and the request itself all belong to [OrderStatusPage]; this screen only learns the
  /// result — which it keeps, so backing out of it hands the updated order to the list behind.
  ///
  /// «التذاكر المرتبطة» is read again too: the server opens a design ticket by itself when the
  /// order enters «قيد التصميم», and cancels untouched automatic ones when it leaves, so a move
  /// can change that list without the page knowing which.
  Future<void> _changeStatus(BuildContext context) async {
    final cubit = context.read<OrderDetailCubit>();
    final order = cubit.state.order;
    if (order == null) return;

    // Null where the page shows no «التذاكر المرتبطة».
    final tickets = context.read<OrderTicketsCubit?>();

    final moved = await context.push<Order>(Routes.orderStatus(order.id));
    if (moved == null || !context.mounted) return;

    cubit.replace(moved);
    unawaited(tickets?.reload());
    context.handBack(moved);
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.order,
    required this.onOpenCustomer,
    required this.onOpenProduct,
    required this.showCosts,
    required this.showOutsourcingCosts,
    required this.onScrap,
    required this.onVendorCost,
    required this.onOpenNotes,
    required this.onOpenLog,
    required this.onManage,
    required this.onOpenStock,
    required this.onSendToCarrier,
    required this.onResendShipment,
    required this.onDeleteShipment,
    required this.onUnlinkShipment,
    required this.onSyncCarrierMoney,
    required this.onConfirmReadyMessage,
    required this.onConfirmReturnMessage,
    required this.onConfirmVendorMessage,
    required this.onConfirmDeposit,
    this.onChangeDeliveryPayer,
    this.onChangeCompensation,
    this.onSetDesignFee,
    this.onJoinBundle,
    this.onLeaveBundle,
    this.bundleBusy = false,
    this.onOpenBundle,
    this.onOpenOrder,
    required this.depositClaimedByMe,
  });

  final Order order;

  /// Null for anybody without `customers.view` — see [OrderCustomerCard].
  final Future<void> Function()? onOpenCustomer;

  /// Null for anybody without `products.view` — see [OrderItemsSection].
  final void Function(OrderItem item)? onOpenProduct;

  /// Whether what the job cost us is drawn at all — see the call site for which grant answers
  /// this and why it is that one.
  final bool showCosts;

  /// Whether a وسيط line says what the vendor charges — `products.view_cost`.
  final bool showOutsourcingCosts;

  /// Null for anybody without `inventory.manage`.
  final Future<void> Function(BuildContext context, OrderItem item)? onScrap;

  /// Null without both `orders.manage` and `products.view_cost`.
  final Future<void> Function(BuildContext context, OrderItem item)? onVendorCost;

  /// Null on an order nobody wrote a note on.
  final VoidCallback? onOpenNotes;

  /// Null without `carrier.manage`. **The grant is only one of three conditions** — see
  /// [_maySendToCarrier] for the two the order itself answers.
  final Future<void> Function()? onSendToCarrier;

  /// Null without `carrier.manage` — and offered on a *returned* order, not on «جاهزة».
  final Future<void> Function()? onResendShipment;

  /// The two ways of taking a hand-over back. Same grant, same three conditions.
  final Future<void> Function()? onDeleteShipment;
  final Future<void> Function()? onUnlinkShipment;

  /// Null without `carrier.manage`. Offered only on the red line — see [_CarrierOutOfSync].
  final Future<void> Function()? onSyncCarrierMoney;

  /// Null without `logs.view`.
  final VoidCallback? onOpenLog;

  /// "Manage order lines". Drawn only where the server described the screen as open — see the
  /// call site.
  final Future<void> Function() onManage;

  /// Null without `inventory.view`. Offered only once the order has drawn — see [_hasDrawn].
  final VoidCallback? onOpenStock;

  /// Null for a reader without `orders.ready_message`, for an archived order, and while a write
  /// is already in flight — see the call site for why those three are one line.
  final Future<void> Function(bool sent)? onConfirmReadyMessage;

  /// The same three locks as [onConfirmReadyMessage], for «تم التواصل مع الزبون».
  final Future<void> Function(bool sent)? onConfirmReturnMessage;

  /// Null for a reader without `orders.status.manufacturing`, for an archived order, and while
  /// a write is in flight — for «تم إرسال الطلبية للمورد».
  final Future<void> Function(bool sent)? onConfirmVendorMessage;

  /// Null when the deposit tick may not be moved — see the note at the call site.
  final Future<void> Function(bool received)? onConfirmDeposit;

  /// «تغيير من يدفع التوصيل» under the delivery line — null when the order no longer allows it,
  /// the reader may not, or a write is already on its way.
  final VoidCallback? onChangeDeliveryPayer;

  /// «طلبية تعويض» on or off — null when the lines have closed, the reader lacks the grant, or
  /// a write is on its way. See `Order.canChangeCompensation`.
  final VoidCallback? onChangeCompensation;

  /// The pencil on «أجرة التصميم» — null when the order has closed, the reader lacks
  /// `orders.design_fee`, or a write is on its way. See `Order.canSetDesignFee`.
  final VoidCallback? onSetDesignFee;

  /// «إضافة إلى مجموعة» — null unless the order may join one. See `_mayChangeBundle`.
  final VoidCallback? onJoinBundle;

  /// «إزالة من المجموعة» — null unless the order is in one and may leave it.
  final VoidCallback? onLeaveBundle;

  /// A write is in flight: the bundle buttons stay, disabled.
  final bool bundleBusy;

  /// The chip's tap — opens the bundle and re-reads the order on return.
  final ValueChanged<int>? onOpenBundle;

  /// Opens another order — the original a compensation names, or the replacement made for it.
  final ValueChanged<int>? onOpenOrder;

  /// Whether the reader is the one who claimed the deposit was paid; chooses the sentence under
  /// a locked switch and nothing else.
  final bool depositClaimedByMe;

  /// Whether spoiling a bag is even possible yet.
  ///
  /// **The warehouse is the condition, not the status.** An order whose stock has not left a
  /// shelf has nothing to draw a spoiled bag from, and the server refuses with «لم يُخصَم مخزونها
  /// بعد» — a refusal worth never reaching, because the action would be offered on every order in
  /// the shop to no purpose. Reading the warehouse rather than the status is also what let the
  /// deduction move from «قيد الطباعة» to «جاهزة» without touching this line.
  bool get _mayScrap => onScrap != null && order.fulfillmentWarehouseId != null;

  /// Whether this order can be handed to Nawris at all.
  ///
  /// **«جاهزة» and a delivery, and both for the same reason: the bags exist and they are
  /// going somewhere.** An order still in production has nothing for a courier to carry, and an
  /// «استلام مكتب» never leaves the building — the server refuses both by name, and this only
  /// decides whether to offer a button that would earn one of those refusals.
  ///
  /// **«إعادة إرسال» only for an order Nawris has never had** — one that left the counter for
  /// delivery (ORDERS-DESIGN «من استلام مكتب إلى توصيل»). There is no parcel to re-send, so this
  /// is its first. A returned order that does have one still goes out through
  /// [_mayResendToCarrier] or the status screen, as before.
  bool get _maySendToCarrier =>
      onSendToCarrier != null &&
      !order.isOfficePickup &&
      (order.status == OrderStatus.ready ||
          (order.status == OrderStatus.resend && order.nawrisParcel == null));

  /// Either moment: goods about to go, or goods that came back.
  bool get _mayTouchTheCarrier => _maySendToCarrier || _mayResendToCarrier;

  /// Whether stock has ever left a shelf for this order. `fulfillmentWarehouseId` is set at that
  /// moment and never cleared, so a cancelled order that drew — and put it back — still has its
  /// history to show; one that never drew would open onto an empty screen.
  bool get _hasDrawn => order.fulfillmentWarehouseId != null;

  /// Whether this order is one the carrier could be asked to deliver again.
  ///
  /// **The mirror of [_maySendToCarrier], and never true at the same time.** Sending is for goods
  /// that have not left; re-sending is for goods that came back and are going out once more. The
  /// four return statuses are exactly the window in which that request means anything — before
  /// them nothing has come back, and «تم الاستلام» is the end.
  ///
  /// Whether the parcel is *still open* at their end is the server's question, not this one's: it
  /// answers «لا توجد شحنة مفتوحة» when the return chain has already closed it. **At «إعادة
  /// إرسال» with no parcel at all there is nothing to re-send** — the order left the counter for
  /// delivery — so it gets [_maySendToCarrier] instead, and the two stay exclusive.
  bool get _mayResendToCarrier =>
      onResendShipment != null &&
      !order.isOfficePickup &&
      (order.status != OrderStatus.resend || order.nawrisParcel != null) &&
      const {
        OrderStatus.returnedCourier,
        OrderStatus.returnedCarrier,
        OrderStatus.returnedOffice,
        OrderStatus.resend,
      }.contains(order.status);

  /// Whether the delivery section has anything left to say.
  ///
  /// **The city and the region are the header's now**, and the note has a button of its own, so
  /// an office pickup with nothing else recorded would draw an empty card with a title on it.
  bool get _hasDestinationDetails =>
      order.customerShopName != null ||
      order.addressDetails != null ||
      order.recipientName != null ||
      order.recipientPhone != null ||
      order.trackingNumber != null ||
      order.nawrisParcel != null ||
      order.courierPhone != null ||
      order.shippingCompany != null;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      // Scrollable even when short, so pull-to-refresh works on every state.
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        OrderDetailHeader(
          order: order,
          onOpenNotes: onOpenNotes,
          onOpenLog: onOpenLog,
          // The server's own answer, `manage_lines.available` — absent for a reader without the
          // grant, false where the order is shut to it, and never on an archived order.
          onManage: !order.isArchived && (order.manageLines?.available ?? false) ? onManage : null,
          onOpenStock: _hasDrawn ? onOpenStock : null,
          onSendToCarrier: _maySendToCarrier ? onSendToCarrier : null,
          onResendShipment: _mayResendToCarrier ? onResendShipment : null,
          // Offered wherever either of the two above is: whichever moment the order is in, a
          // hand-over may need taking back.
          onDeleteShipment: _mayTouchTheCarrier ? onDeleteShipment : null,
          onUnlinkShipment: _mayTouchTheCarrier ? onUnlinkShipment : null,
        ),
        SliverPadding(
          // Deep bottom padding: the floating dial hangs over this list, and a total it covers
          // is a number somebody has to move the screen to read.
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 96.h),
          sliver: SliverList.list(
            children: [
              // First under the header, and that is the sequence rather than a spare slot:
              // somebody who has just read what state the order is in is one step from telling
              // the customer so. Buried on the dial it was a feature people forgot the app had.
              //
              // **والعلامة معه في البطاقة نفسها، لأنّهما فعلٌ واحد لا فعلان.** الموظف ينسخ
              // الفاتورة، ويلصقها في محادثة الزبون، ثم يعلّم أنّه أرسلها — ثلاث خطواتٍ لعملٍ
              // واحد، وفصلُها في بطاقتين يجعل الخطوة الأخيرة شيئاً يُبحَث عنه. ولا عنوان فوق
              // البطاقة: الكلمة على المفتاح تقول ما يفعله، وعنوانٌ يعيدها سطرٌ ثانٍ لمعنى واحد.
              //
              // **The card is drawn only when it holds two things.** Before dispatch — «استلام
              // مكتب» for a pickup, «جاري التوصيل» for a delivery (owner's request, 2026-11-10)
              // — there is no switch at all. The server says so with `readyMessageApplies`
              // rather than a status compared here, so the button stands alone as it did, not
              // a box around a single button.
              //
              // **«نسخ الرسالة» sits beside it, on the same rule** (owner's request, 2026-10-28):
              // the message is born with the switch, so it is not offered before dispatch and
              // does not disappear after it.
              //
              // **While the order stands in a return, the return message comes first**: it is
              // the job waiting on this order now — ask the customer what went wrong — and the
              // invoice card under it is the ready message from an earlier day.
              // **On an outsourced order still on its way to the vendor, the vendor message comes
              // first**: telling the vendor what to make is the job waiting on it now. The server
              // answers with `vendorMessageApplies` — outsourced, in «جديدة», «قيد التصميم» or
              // «قيد التصنيع» — so no status list is written here.
              if (order.vendorMessageApplies) ...[
                _Section(
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: CopyVendorMessageButton(order: order),
                      ),
                      SizedBox(height: 4.h),
                      OrderVendorMessageSwitch(order: order, onChanged: onConfirmVendorMessage),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),
              ],
              if (order.returnMessageApplies) ...[
                _Section(
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: CopyReturnMessageButton(order: order),
                      ),
                      SizedBox(height: 4.h),
                      OrderReturnMessageSwitch(order: order, onChanged: onConfirmReturnMessage),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),
              ],
              // «رسالة المندوب» — the courier's phone and the parcel code for the customer. The
              // server sends the text only while a courier is known and the order is open, so
              // its presence is the whole rule. Copy only: no switch under it.
              if (order.courierMessageText?.isNotEmpty ?? false) ...[
                _Section(
                  child: SizedBox(
                    width: double.infinity,
                    child: CopyCourierMessageButton(order: order),
                  ),
                ),
                SizedBox(height: 12.h),
              ],
              if (order.readyMessageApplies)
                _Section(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: CopyInvoiceButton(order: order)),
                          SizedBox(width: 12.w),
                          Expanded(child: CopyReadyMessageButton(order: order)),
                        ],
                      ),
                      // فاصلٌ صغير: `contentPadding` صفرٌ على المفتاح عمداً حتى يحاذي حافة
                      // البطاقة، فبغير هذا السطر يلتصق بالزرّ فوقه.
                      SizedBox(height: 4.h),
                      OrderReadyMessageSwitch(order: order, onChanged: onConfirmReadyMessage),
                    ],
                  ),
                )
              else
                CopyInvoiceButton(order: order),
              SizedBox(height: 16.h),
              _Header(order: order),
              SizedBox(height: 16.h),
              if (order.bundle != null || onJoinBundle != null) ...[
                _BundleRow(
                  order: order,
                  onJoin: onJoinBundle,
                  onLeave: onLeaveBundle,
                  busy: bundleBusy,
                  onOpenBundle: onOpenBundle,
                ),
                SizedBox(height: 16.h),
              ],
              // **تحت الرأس مباشرةً، وعلى وجود العربون لا على الحالة.** من فتح الطلبية وقرأ
              // حالتها، سؤاله التالي «وهل وصل عربونها؟» — والجواب يُقرأ بعد شحنها أيضاً، فلا
              // يربط الرسمَ بحالةٍ بعينها. وتغيب البطاقة كلّها عن طلبيةٍ لم يُطلب عليها عربون،
              // وهي الأغلب: صندوقٌ يقول «لا عربون» أسفل كل طلبية في المحل سطرٌ يُقرأ ولا يفيد.
              // وتغيب كذلك عن طلبيةٍ عربونها صفر — مرّت على الطريق ولم يُطلب عليها مال — انظر
              // [Order.asksForADeposit].
              if (order.asksForADeposit) ...[
                _Section(
                  child: OrderDepositCard(
                    order: order,
                    onChanged: onConfirmDeposit,
                    claimedByMe: depositClaimedByMe,
                  ),
                ),
                SizedBox(height: 16.h),
              ],
              // Who it is for, and the way to them. The header names them; this is where the
              // number is rung and the door into their file is.
              OrderCustomerCard(order: order, onTap: onOpenCustomer),
              // **تحت بطاقة العميل لا ملاحظة.** كانت هنا جملةٌ تشرح لماذا لا تتحرك الطلبية
              // («في الأرشيف»، «لا مزيد من الإجراءات»، «التسوية وحدها ما يمكن التراجع عنه»)،
              // وأزالها المستخدم: شارة الأرشيف في الرأس تقول الأولى، والباقي يقوله الزر العائم
              // بما عليه وبما ليس عليه.
              //
              // «تراجع إلى «X»» is on the floating dial for every status, «إلغاء تام» included
              // — see [_Actions].
              if (_hasDestinationDetails) ...[
                SizedBox(height: 16.h),
                _Destination(order: order, onSyncCarrierMoney: onSyncCarrierMoney),
              ],
              // **The other half of the deep link.** A shortage names its order and taps
              // through to it; this is the way back — the النواقص list, already narrowed to
              // this order. Drawn on the order having come up short at all rather than on its
              // status, because the chase outlives «نواقص»: an order moves on while somebody is
              // still out buying the sacks.
              if (order.hasShortages && sl<Session>().can(AppPermission.viewShortages)) ...[
                SizedBox(height: 16.h),
                _Section(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(AppIcons.error, color: context.colorScheme.onSurfaceVariant),
                    title: const Text('نواقص هذه الطلبية'),
                    trailing: Icon(AppIcons.forward, size: 18.sp),
                    onTap: () => context.push(
                      Routes.shortagesFiltered,
                      extra: ShortagesFilter(
                        title: 'نواقص الطلبية #${order.code}',
                        orderId: order.id,
                      ),
                    ),
                  ),
                ),
              ],
              if (order.items != null && order.items!.isNotEmpty) ...[
                SizedBox(height: 16.h),
                _Section(
                  title: 'البنود',
                  child: OrderItemsSection(
                    items: order.items!,
                    // ما يُطبع، فوق البنود — انظر [Order.artworks]. فارغةٌ على كيسٍ سادة، فتُرسم
                    // صورة المنتج كما كانت.
                    artworkUrls: [for (final design in order.artworks) design.fileUrl!],
                    // مجموع البنود نفسها، تحتها — انظر [OrderItemsSection].
                    weight: order.weightLabel,
                    showCosts: showCosts,
                    showOutsourcingCosts: showOutsourcingCosts,
                    onScrap: _mayScrap ? onScrap : null,
                    onVendorCost: onVendorCost,
                    linesAwaitingVendorCost: order.linesAwaitingVendorCost,
                    onOpenProduct: onOpenProduct,
                  ),
                ),
              ],
              SizedBox(height: 16.h),
              // **Read here, changed on «تعديل الطلبية».** Every figure in this column is one
              // the edit screen writes — the lines, the discount, the added charge — and a
              // second door onto any of them would be a second place to keep right.
              // **The added charge is one of its lines and is named there.** It had a section of
              // its own under this one, which printed the same figure a card away from the
              // column it belongs to — one charge, answered twice. What that section carried and
              // the account did not is *what for*, and that sentence now sits under the line
              // itself; «تعديل الطلبية» is still where it is argued with.
              // **والتكلفة والربح داخلها، لا في بطاقةٍ تحتها.** «مجمل الربح = الإجمالي −
              // تكلفة الإنتاج»، وكان الرقمان يقعان في لوحتين بينهما عنوانٌ وحافّتان فتُقرأ
              // الطرحة كجدولين. البطاقة تحملها الآن بعلامتيها، وتنتهي عند «الإجمالي» لمن لا
              // يملك `orders.view_cost` — فالفصل الذي كان فصل *جمهور* بقي، والفصل الذي كان
              // فصل *معنى* ذهب.
              // «طلبية تعويض» — why, which order it makes good, and the switch while it may move.
              // Also on an ordinary order that has been compensated, to name the replacement.
              if (order.isCompensation || order.compensatedBy.isNotEmpty || onChangeCompensation != null) ...[
                _Section(
                  title: 'التعويض',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CompensationSummary(order: order, onOpenOrder: onOpenOrder),
                      if (onChangeCompensation case final change?)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            onPressed: change,
                            icon: Icon(AppIcons.compensation, size: 16.sp),
                            label: Text(
                              order.isCompensation ? 'إرجاعها طلبية عادية' : 'تحويلها إلى طلبية تعويض',
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
              ],
              _Section(
                title: 'الحساب',
                child: OrderTotals(
                  order: order,
                  showCosts: showCosts,
                  onChangeDeliveryPayer: onChangeDeliveryPayer,
                  onSetDesignFee: onSetDesignFee,
                ),
              ),
              if (showCosts) ...[
                // **Under the cost column, never inside it.** A `plain_sale` row is money this
                // order *paid* an investor for its material — it is inside «تكلفة الإنتاج»
                // above, not a share of «مجمل الربح» — while an `order_profit` row genuinely is
                // carved out of that profit. One column cannot state both without lying about
                // one of them, so they are a section apart and each row says which it is.
                //
                // Behind the same grant the cost column is: both answer «كم كسبنا», and the
                // section removes itself entirely when the order drew on nobody's stock but
                // ours, which is most orders.
                SizedBox(height: 16.h),
                _Section(
                  title: 'المستثمرون',
                  child: OrderInvestorsSection(orderId: order.id),
                ),
              ],
              // Shown even when no version exists yet, because that is exactly the order somebody
              // opens this screen to add one to. Any order may carry artwork — `design_source`
              // says whose work it was, which is a question about money, not about whether there
              // is a file.
              if (order.designs != null) ...[
                SizedBox(height: 16.h),
                _Section(
                  title: 'التصاميم',
                  // Read here, changed on «تعديل الطلبية». Adding a version and judging one are
                  // both edits, and this screen having its own copies of them would be a second
                  // door onto the same room.
                  child: OrderDesignsSection(
                    designs: order.designs!,
                    // Said only while it can still be fixed: once the artwork locks, the press
                    // has already been reached with colours (PRINT-COLORS.md §9).
                    colorsRequired:
                        order.productionFlow == OrderFlow.standard && order.designsAreEditable,
                  ),
                ),
              ],
              // «التذاكر المرتبطة» — طلبُها وحده، ورأسُها منها: بلا عنوانٍ هنا، لأن «إضافة تذكرة» في
              // ذلك الرأس. ويُرسم حيث رُبط مكعّبُه فقط، كـ`PurchaseOrderPaymentsSection`.
              if (sl.isRegistered<OrderTicketsCubit>()) ...[
                SizedBox(height: 16.h),
                _Section(child: OrderTicketsSection(order: order)),
              ],
              if (order.transitions != null && order.transitions!.isNotEmpty) ...[
                SizedBox(height: 16.h),
                _Section(title: 'سجل الحالات', child: OrderTimeline(records: order.transitions!)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The two states that have no order yet, under a bar of their own.
///
/// [OrderDetailHeader] draws the order — its number, its customer, its state — so there is
/// nothing for it to draw while the request is still out or after it failed. A plain bar keeps
/// «رجوع» where the thumb expects it in the meantime.
class _BeforeTheOrder extends StatelessWidget {
  const _BeforeTheOrder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      // `always`, so pull-to-refresh reaches a failure that fills the screen.
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        const SliverAppBar(title: Text('تفاصيل الطلبية')),
        SliverFillRemaining(hasScrollBody: false, child: child),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // **Three numbers where «الإجمالي» used to stand alone.** The total on its own
          // answered one question; what it cost, what has been paid and what is left answer
          // the same one completely — and printing the total here *as well* would put the
          // order's value on this screen twice.
          //
          // Built from the order rather than from the ledger's Cubit: these three travel with
          // the order itself, so they are right for a reader who is not allowed to see the
          // entries behind them.
          OrderMoneyRow(
            summary: PaymentSummary(
              grandTotal: order.grandTotal,
              paidAmount: order.paidAmount,
              excessAmount: order.excessAmount,
              excessRevenueAmount: order.excessRevenueAmount,
              remainingAmount: order.remainingAmount,
              paymentStatus: order.paymentStatus,
              paymentStatusLabel: order.paymentStatusLabel,
              hasUnrecordedMoney: order.hasUnrecordedMoney,
            ),
          ),
          // The delivery fee the customer handed the courier at the door.
          //
          // **A sentence rather than a fourth figure**, for the reason the write-off line is
          // one: three money cells already share a narrow row. And **deliberately not added to
          // «المدفوع»** — that number means cash we hold, and this never reached the drawer.
          // Without the line, though, the row above is arithmetic that does not add up: an
          // order of 120 showing 100 paid and nothing outstanding reads as a bug.
          if (order.carrierSettledAmount != '0.00') ...[
            SizedBox(height: 10.h),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                'سُدِّدت لدى الناقل ${order.carrierSettledAmount.grouped} — لم تصل الصندوق',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
          // Only ever present when it disagrees with the total above — that is the whole reason
          // the server records it — so it is drawn as a discrepancy rather than as a second
          // number in a list. Somebody reading this screen needs to see the gap, not hunt for it.
          if (order.collectedAmount case final collected?) ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                Text(
                  'المستلم فعلياً',
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.error,
                  ),
                ),
                const Spacer(),
                Text(
                  collected.grouped,
                  textDirection: TextDirection.ltr,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.error,
                  ),
                ),
              ],
            ),
          ],
          // The customer used to be repeated here. They have their own card now, with the code
          // and a way into their file — three facts and a door, where this had two facts and
          // nowhere to go.
          if (order.cancellationReason case final reason?) ...[
            SizedBox(height: 12.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                'سبب الإلغاء: $reason',
                style: context.textTheme.bodyMedium?.copyWith(color: scheme.onErrorContainer),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The order's bundle: the chip that opens it, and the one move that fits — join or leave.
class _BundleRow extends StatelessWidget {
  const _BundleRow({
    required this.order,
    required this.onJoin,
    required this.onLeave,
    required this.busy,
    required this.onOpenBundle,
  });

  final Order order;
  final VoidCallback? onJoin;
  final VoidCallback? onLeave;
  final bool busy;
  final ValueChanged<int>? onOpenBundle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (order.bundle case final bundle?)
          Align(alignment: AlignmentDirectional.centerStart, child: BundleChip(
              ref: bundle,
              onTap: onOpenBundle == null ? null : () => onOpenBundle!(bundle.id),
            ),
          ),
        if (onJoin != null)
          AppButton.tonal(
            label: 'إضافة إلى مجموعة',
            icon: AppIcons.bundle,
            onPressed: busy ? null : onJoin,
          ),
        if (onLeave != null) ...[
          SizedBox(height: 8.h),
          AppButton.outlined(
            label: 'إزالة من المجموعة',
            icon: AppIcons.unlink,
            onPressed: busy ? null : onLeave,
          ),
        ],
      ],
    );
  }
}

/// What the floating button offers on this screen.
///
/// **One arm for the status, not one per status.** An order in «جاهزة» offers five moves, and a
/// dial with five arms covers the screen it is acting on. The arm opens the move on its own
/// screen, where the fields a destination asks for have room to be asked for.
///
/// The dial collapses to a plain button when only one entry survives, which is the common case
/// for a printer with one grant, and renders nothing at all when none does.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.order,
    required this.onChangeStatus,
    required this.onEdit,
    required this.onEditShortages,
    required this.onOpenPayments,
    required this.onArchive,
    required this.onRestore,
    required this.onUndoStatus,
  });

  final Order order;
  final Future<void> Function(BuildContext context) onChangeStatus;
  final Future<void> Function(BuildContext context) onEdit;
  final Future<void> Function(BuildContext context) onEditShortages;
  final Future<void> Function(BuildContext context) onOpenPayments;

  /// The two halves of الأرشيف. Never both on the dial at once — an order is either in the shop
  /// or in the archive, and [Order.isArchived] is which.
  final Future<void> Function(BuildContext context) onArchive;
  final Future<void> Function(BuildContext context) onRestore;

  /// «تراجع إلى «X»» — null unless the server offered it ([Order.canUndoStatus]).
  final Future<void> Function(BuildContext context)? onUndoStatus;

  /// Whether «تعديل الطلبية» is offered to this person.
  ///
  /// **In every status for whoever may edit orders** (owner's decision, 2026-11-11). The button
  /// used to follow the sections — shown while the lines, the address or the artwork was open —
  /// and so it vanished at «جاري التوصيل» and after, taking the discount with it although the
  /// server would have accepted one. Now the screen always opens, and each section inside says
  /// for itself whether it is locked and why.
  ///
  /// The other two grants open it only where they have something to do: the discount wherever
  /// the server says it is open, the artwork while it is.
  ///
  /// Never on an archived order — every write there answers 404.
  bool get _mayEditSomething {
    if (order.isArchived) return false;

    final session = sl<Session>();

    // An instant order is edited on its own screen, while «جديدة», by its own grant (§9).
    if (order.isInstant) {
      return order.status == OrderStatus.taken && session.can(AppPermission.updateInstantOrders);
    }

    return session.can(AppPermission.manageOrders) ||
        (order.discountIsEditable && session.can(AppPermission.discountOrders)) ||
        (order.designsAreEditable && session.can(AppPermission.manageOrderDesigns));
  }

  @override
  Widget build(BuildContext context) {
    return AppSpeedDial(
      actions: [
        // No `permission` of its own: `available_transitions` arrives already narrowed to what
        // this user may do, and a second check in Dart could only disagree with the one that
        // matters.
        if (order.hasActions)
          AppAction(
            label: 'تغيير الحالة',
            icon: AppIcons.statusChange,
            tone: AppActionTone.primary,
            onTap: onChangeStatus,
          ),

        // Checked here rather than declared as the action's `permission`, because it is an
        // *either*: a clerk holds `orders.manage`, a designer `orders.designs.manage`, and the
        // discount has its own grant — each has something to do there the others have not.
        // See [_mayEditSomething].
        if (_mayEditSomething)
          AppAction(label: 'تعديل الطلبية', icon: AppIcons.edit, onTap: onEdit),

        // **Its own arm rather than a section of «تعديل الطلبية»**, because it is a different
        // act by a different person: the store counts what turned up, and the number they write
        // comes off the invoice. It costs the grant that declares a shortage in the first place.
        //
        // **Offered in «نواقص» and nowhere else.** That is the status the sheet is for — the job
        // is parked because the stock is not there — and the two moves either side of it already
        // ask the same question in the place it belongs: entering asks what is short, leaving
        // asks what arrived.
        if (order.shortagesAreEditable)
          AppAction(
            label: 'تعديل النواقص',
            icon: AppIcons.error,
            permission: AppPermission.moveOrderToShortage,
            onTap: onEditShortages,
          ),

        // «التكلفة الإضافية» used to stand here. It is a button inside «الحساب» now, beside
        // the line it changes — the dial acts on the *order*, and this argues with one figure
        // on its invoice. Same reasoning as «تسجيل تلف» living on the line it spoils.

        // The other half of «نسخ الفاتورة» — the same message, handed to the phone's own sheet
        // instead of to the clipboard. On the dial rather than beside the button, because the
        // clipboard is the one people reach for a dozen times a day and this is the one for
        // sending it straight on.
        //
        // No `permission`: it says nothing the reader is not already looking at, so a grant of
        // its own could only refuse somebody the screen has already shown everything to.
        // على الويب تُنزَّل ولا تُشارَك — انظر `shareFiles` — فالاسم يقول ما يحدث.
        AppAction(
          label: kIsWeb ? 'تنزيل الفاتورة' : 'مشاركة الفاتورة',
          icon: kIsWeb ? AppIcons.download : AppIcons.share,
          onTap: (context) => shareOrderInvoice(context, order),
        ),

        // Its own screen, because a ledger gets long — see [OrderPaymentsPage]. The three
        // numbers stay at the top of *this* screen, so somebody checking «كم بقي» never has to
        // open it; the arm is for the people who write to the ledger and read its history.
        AppAction(
          label: 'الدفعات',
          icon: AppIcons.payment,
          permission: AppPermission.viewOrderPayments,
          onTap: onOpenPayments,
        ),

        // «فتح تذكرة» on the order itself, like Primula's (owner's request, 2026-10-25). It asks
        // which ticket: a design ticket or an internal one, with the order and its customer
        // filled in (owner's request, 2026-11-13). The design ticket is disabled, with its
        // reason, where it cannot be opened; see [openTicketOnOrder]. No `permission`: every
        // member of staff may open an internal ticket.
        AppAction(
          label: 'فتح تذكرة',
          icon: AppIcons.newInternalTicket,
          onTap: (context) => openTicketOnOrder(context, order),
        ),

        // «سجل التعديلات» used to stand here. It reads and never writes, which is what the two
        // buttons in the header are for — see [OrderDetailHeader] — and an action on the dial
        // that only opens a page to look at was the odd one out among five that change things.

        // **One undo for every status** (decision ١١), replacing «تراجع عن الإلغاء / التسوية /
        // التسليم». Named with its destination, because the undo offers no choice of one; what
        // it reverses is said by the dialog before anything is sent. Before «حذف», so the delete
        // stays the arm furthest from the thumb.
        if (onUndoStatus case final undo?)
          AppAction(
            label: switch (order.undoStatusToLabel) {
              final to? when to.isNotEmpty => 'تراجع إلى «$to»',
              _ => 'تراجع عن الحالة',
            },
            icon: AppIcons.undo,
            onTap: undo,
          ),

        // الأرشيف, from whichever side the order is standing on. **Last on the dial**, so the
        // reversed order [AppSpeedDial] draws puts it furthest from the thumb: it is the one
        // arm here that takes the order out of every list, and the one that is worth an extra
        // centimetre of reach.
        //
        // **Not «إلغاء تام», and the labels are chosen so nobody has to be told.** «إلغاء» is a
        // status on the map, reached through «تغيير الحالة» like every other; «حذف» says the
        // order should not have been written at all. The pair sits behind two grants rather than
        // one, because taking a wrong row out of the shop and putting one back are different
        // decisions — and the second draws stock again.
        //
        // The `permission` slot rather than a check here: [AppSpeedDial] filters the list, so
        // an account without the grant sees the dial without the arm and never the arm greyed.
        if (order.isArchived)
          AppAction(
            label: 'استعادة الطلبية',
            icon: AppIcons.restore,
            permission: AppPermission.restoreOrders,
            onTap: onRestore,
          )
        else
          AppAction(
            label: 'حذف الطلبية',
            icon: AppIcons.delete,
            tone: AppActionTone.warning,
            permission: AppPermission.deleteOrders,
            onTap: onArchive,
          ),
      ],
    );
  }
}

/// The rest of where it goes — everything the header's one line does not carry.
///
/// **The city and the region are not repeated here.** «عنوان توصيل: طرابلس — الحشان» is at the
/// top of the screen; this section is the branch, the street, who signs for it and which carrier
/// has it. Nor is the note, which has its own button up there — a paragraph between the address
/// and the tracking number was read by nobody and scrolled past by everybody.
class _Destination extends StatelessWidget {
  const _Destination({required this.order, this.onSyncCarrierMoney});

  final Order order;

  /// «إعادة إبلاغ نورس» — null without `carrier.manage`.
  final Future<void> Function()? onSyncCarrierMoney;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: order.isOfficePickup ? 'الاستلام' : 'التوصيل',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (order.customerShopName case final shop?)
            _Row(icon: AppIcons.warehouse, label: 'المحل', value: shop),
          if (order.addressDetails case final address?)
            _Row(icon: AppIcons.mapPin, label: 'العنوان', value: address),
          if (order.recipientName case final name?)
            _Row(icon: AppIcons.person, label: 'المستلم', value: name),
          if (order.recipientPhone case final phone?)
            _Row(icon: AppIcons.phone, label: 'هاتف المستلم', value: phone),
          if (order.trackingNumber case final tracking?)
            _Row(icon: AppIcons.tag, label: 'رقم التتبع', value: tracking),
          // Beside «رقم التتبع» and never merged with it: that one is typed by a person, this
          // one is what the carrier called the parcel. An order can carry both, and they differ.
          if (order.nawrisParcel case final parcel?) ...[
            _Row(icon: AppIcons.tag, label: 'كود النورس', value: parcel.code),
            if (parcel.sharedWith.isNotEmpty) _SharedParcel(orders: parcel.sharedWith),
            if (parcel.moneyOutOfSync)
              _CarrierOutOfSync(parcel: parcel, onRetry: onSyncCarrierMoney),
          ],
          // From Nawris once a courier takes the parcel, or typed at dispatch.
          if (order.courierPhone case final phone? when phone.trim().isNotEmpty)
            _Row(icon: AppIcons.phone, label: 'رقم المندوب', value: phone),
          if (order.shippingCompany case final company?)
            _Row(icon: AppIcons.warehouse, label: 'شركة الشحن', value: company),
        ],
      ),
    );
  }
}

/// «لم تُبلَّغ نورس» — the red line under the parcel's code.
///
/// **The courier is still collecting the old amount.** A change to this order's money after the
/// parcel left never reached Nawris, so the customer may be asked at the door for money they
/// already paid. The line stays until a retry they accept, or a correction at their end that their
/// webhook reports, puts it right — and it names the figure they hold, because that is what
/// somebody has to say to the courier.
class _CarrierOutOfSync extends StatelessWidget {
  const _CarrierOutOfSync({required this.parcel, this.onRetry});

  final NawrisParcelRef parcel;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final asks = parcel.nawrisAsks;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            asks == null
                ? 'لم تُبلَّغ نورس بآخر تغيير في مبلغ الطلبية — المندوب يحصّل المبلغ القديم'
                : 'لم تُبلَّغ نورس بآخر تغيير في مبلغ الطلبية — ما زالت تطلب ${asks.grouped} (دون أجرتها)',
            style: context.textTheme.bodyMedium?.copyWith(
              color: scheme.onErrorContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (parcel.syncError case final reason?) ...[
            SizedBox(height: 4.h),
            Text(
              'ردّ نورس: $reason',
              style: context.textTheme.bodySmall?.copyWith(color: scheme.onErrorContainer),
            ),
          ],
          if (onRetry case final retry?) ...[
            SizedBox(height: 8.h),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(onPressed: retry, child: const Text('إعادة إبلاغ نورس')),
            ),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.child, this.title});

  /// Null for a card whose contents name themselves — the invoice button and the mark beside it
  /// say what they do on their own face, and a heading over them would be one meaning printed
  /// twice.
  final String? title;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title case final title?) ...[
            Text(
              title,
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 12.h),
          ],
          child,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17.sp, color: scheme.onSurfaceVariant),
          SizedBox(width: 10.w),
          Text(
            '$label: ',
            style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          Expanded(child: Text(value, style: context.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// «طرد مشترك مع» — the other orders in this order's Nawris parcel, each one a way to it.
///
/// **Links, not a line of text.** The question it answers is «what else went in the box?», and
/// the next one is always «show me» — a courier ringing about one of them is ringing about all of
/// them. Laid out like [_Row] so it reads as one more fact in the same list.
class _SharedParcel extends StatelessWidget {
  const _SharedParcel({required this.orders});

  final List<SharedParcelOrder> orders;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.sharedParcel, size: 17.sp, color: scheme.onSurfaceVariant),
          SizedBox(width: 10.w),
          Text(
            'طرد مشترك مع: ',
            style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          Expanded(
            child: Wrap(
              spacing: 12.w,
              runSpacing: 4.h,
              children: [
                for (final order in orders)
                  InkWell(
                    onTap: () => context.push(Routes.order(order.id)).ignore(),
                    child: Text(
                      order.code,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: scheme.primary,
                        decoration: TextDecoration.underline,
                        decorationColor: scheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.error, size: 48.sp, color: scheme.error),
            SizedBox(height: 16.h),
            Text(
              // The server's own Arabic: it usually says what to do about it.
              message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
            ),
            SizedBox(height: 20.h),
            AppButton.tonal(label: 'إعادة المحاولة', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
