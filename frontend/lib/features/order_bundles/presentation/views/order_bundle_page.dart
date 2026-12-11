import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/models/ship_together.dart';
import 'package:dayaa/features/order_bundles/presentation/viewmodel/order_bundle_cubit.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/attach_orders_sheet.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_resend_confirmation.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_totals_card.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// One bundle: whose it is, what it adds up to, and its orders — with the moves made on the
/// group (add, attach, remove, edit the note, delete) and «إرسال معاً للنورس».
class OrderBundlePage extends StatelessWidget {
  const OrderBundlePage({required this.bundleId, super.key});

  final int bundleId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrderBundleCubit>(
      create: (_) => sl<OrderBundleCubit>(param1: bundleId)..load(),
      child: const _OrderBundleView(),
    );
  }
}

class _OrderBundleView extends StatelessWidget {
  const _OrderBundleView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderBundleCubit>();

    return BlocConsumer<OrderBundleCubit, OrderBundleState>(
      listenWhen: (previous, current) =>
          current is OrderBundleDeleted ||
          (current is OrderBundleLoaded &&
              current.actionFailure != null &&
              (previous is! OrderBundleLoaded || previous.actionFailure != current.actionFailure)),
      listener: (context, state) {
        switch (state) {
          // The bundle is gone, so there is nothing for this page to show.
          case OrderBundleDeleted():
            context.showSuccess('تم حذف المجموعة');
            // A deep link leaves nothing to pop back to, so go to the orders tab.
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(Routes.orders);
            }
          // The server's own sentence — it names the order that does not fit.
          case OrderBundleLoaded(:final actionFailure?):
            context.showFailure(actionFailure);
          default:
            break;
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(switch (state) {
            OrderBundleLoaded(:final bundle) => 'مجموعة ${bundle.code}',
            _ => 'المجموعة',
          }),
          actions: [
            if (state is OrderBundleLoaded && sl<Session>().can(AppPermission.manageOrders))
              IconButton(
                tooltip: 'حذف المجموعة',
                icon: Icon(AppIcons.delete),
                onPressed: state.busy ? null : () => _delete(context, cubit),
              ),
          ],
        ),
        body: switch (state) {
          OrderBundleLoaded() => RefreshIndicator(
            onRefresh: cubit.load,
            child: _Body(state: state),
          ),
          OrderBundleFailure(:final failure) => Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(failure.message, textAlign: TextAlign.center),
                  SizedBox(height: 16.h),
                  AppButton.outlined(
                    label: 'إعادة المحاولة',
                    expands: false,
                    onPressed: cubit.load,
                  ),
                ],
              ),
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Future<void> _delete(BuildContext context, OrderBundleCubit cubit) async {
    final confirmed = await showDestructiveDialog(
      context: context,
      title: 'حذف المجموعة؟',
      description: 'تُحذف المجموعة فقط، وتبقى طلبياتها كما هي دون مجموعة.',
    );

    if (confirmed ?? false) await cubit.delete();
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final OrderBundleLoaded state;

  OrderBundle get bundle => state.bundle;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderBundleCubit>();
    final busy = state.busy;
    final plan = shipTogetherPlan(bundle.orders);
    final canManage = sl<Session>().can(AppPermission.manageOrders);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(16.w),
      children: [
        _Header(bundle: bundle, busy: busy, canEdit: canManage),
        SizedBox(height: 12.h),
        BundleTotalsCard(totals: bundle.totals),
        SizedBox(height: 12.h),
        if (canManage)
          Row(
            children: [
              Expanded(
                child: AppButton.tonal(
                  label: 'إضافة طلبية جديدة',
                  icon: AppIcons.add,
                  onPressed: busy ? null : () => _addNew(context, cubit),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: AppButton.tonal(
                  label: 'إضافة طلبيات موجودة',
                  icon: AppIcons.link,
                  onPressed: busy ? null : () => _attach(context, cubit),
                ),
              ),
            ],
          ),
        if (sl<Session>().can(AppPermission.manageCarrierParcels)) ...[
          SizedBox(height: 8.h),
          _ShipButton(plan: plan, bundleBusy: busy),
          for (final order in bundle.orders)
            if (plan.leftOut[order.id] case final reason?)
              Padding(
                padding: EdgeInsets.only(top: 6.h),
                child: Text(
                  'طلبية #${order.code}: $reason',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
        ],
        SizedBox(height: 16.h),
        Text('الطلبيات (${bundle.ordersCount.grouped})', style: context.textTheme.titleMedium),
        SizedBox(height: 8.h),
        for (final order in bundle.orders) ...[
          OrderCard(
            order: order,
            showBundle: false,
            onTap: () async {
              await context.push(Routes.order(order.id));
              if (context.mounted) await cubit.load();
            },
          ),
          // Not for an order in an open parcel: the carrier holds it with the others, so the
          // order screen hides the same move.
          if (canManage && !order.isClosed && order.nawrisParcel?.isOpen != true)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: busy ? null : () => _detach(context, cubit, order.id),
                icon: Icon(AppIcons.unlink, size: 18.sp),
                label: const Text('إزالة من المجموعة'),
              ),
            ),
          SizedBox(height: 8.h),
        ],
      ],
    );
  }

  /// Asked first, in the same words the order screen uses for the same move.
  Future<void> _detach(BuildContext context, OrderBundleCubit cubit, int orderId) async {
    final confirmed = await showCustomDialog(
      context: context,
      title: 'إزالة الطلبية من المجموعة؟',
      description: 'ستبقى الطلبية كما هي، لكنها لن تُحسب ضمن هذه المجموعة.',
      confirmLabel: 'إزالة',
    );

    if (confirmed ?? false) await cubit.detach(orderId);
  }

  Future<void> _addNew(BuildContext context, OrderBundleCubit cubit) async {
    // The new-order screen reads `bundle` and files what it saves into this bundle.
    await context.push('${Routes.newCustomerOrder(bundle.customerId)}?bundle=${bundle.id}');
    if (context.mounted) await cubit.load();
  }

  Future<void> _attach(BuildContext context, OrderBundleCubit cubit) async {
    final ids = await showAttachOrdersSheet(
      context: context,
      loadCandidates: cubit.attachCandidates,
    );

    if (ids == null || ids.isEmpty) return;

    final question = await cubit.attach(ids);
    if (question == null || !context.mounted) return;

    // Joining would move these from «استلام مكتب» to «إعادة إرسال» with the bundle's address:
    // nothing was written, and the server asks first (ORDER-BUNDLES-DESIGN.md §11).
    if (!await confirmBundleResend(context, question) || !context.mounted) return;

    await cubit.attach(ids, confirmBundleResend: true);
  }
}

/// «إرسال معاً للنورس». It spins only while its own send is under way; while another move on
/// the bundle is running it is merely unavailable, so it never claims to be shipping when it is
/// not.
class _ShipButton extends StatefulWidget {
  const _ShipButton({required this.plan, required this.bundleBusy});

  final ShipTogetherPlan plan;

  /// Whether any move on the bundle is under way, this one included.
  final bool bundleBusy;

  @override
  State<_ShipButton> createState() => _ShipButtonState();
}

class _ShipButtonState extends State<_ShipButton> {
  bool _shipping = false;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: 'إرسال معاً للنورس',
      icon: AppIcons.sharedParcel,
      isLoading: _shipping,
      onPressed: widget.plan.canShip && (_shipping || !widget.bundleBusy) ? _ship : null,
    );
  }

  Future<void> _ship() async {
    final cubit = context.read<OrderBundleCubit>();
    final plan = widget.plan;
    final first = plan.ready.first;
    final destination = [first.cityName, ?first.regionName].join(' — ');

    final confirmed = await showCustomDialog(
      context: context,
      title: 'إرسال ${plan.ready.length.grouped} طلبيات في طرد واحد؟',
      description:
          'ستُنشأ شحنة واحدة لدى النورس إلى $destination، تضم: '
          '${plan.ready.map((o) => o.code).join('، ')}.\n\n'
          'يُسلَّم الطرد أو يُرجَع كاملاً، ولا يمكن إخراج طلبية منه بعد الإرسال.',
      confirmLabel: 'إرسال',
    );
    if (!(confirmed ?? false) || !mounted) return;

    setState(() => _shipping = true);
    final parcel = await cubit.shipTogether();
    if (!mounted) return;
    setState(() => _shipping = false);

    if (parcel != null) {
      context.showSuccess(
        'أُرسلت ${plan.ready.length.grouped} طلبيات في طرد واحد — رقم الشحنة ${parcel.code}',
      );
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.bundle, required this.busy, required this.canEdit});

  final OrderBundle bundle;
  final bool busy;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final customer = bundle.customer;
    final notes = bundle.notes;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(bundle.code, style: context.textTheme.titleLarge),
          SizedBox(height: 4.h),
          Text(
            customer == null ? 'عميل #${bundle.customerId}' : '${customer.code} — ${customer.name}',
            style: context.textTheme.bodyMedium,
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  notes == null || notes.isEmpty ? 'لا ملاحظات' : notes,
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
              if (canEdit)
                IconButton(
                  tooltip: 'تعديل الملاحظات',
                  icon: Icon(AppIcons.edit),
                  onPressed: busy ? null : () => _editNotes(context),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _editNotes(BuildContext context) async {
    final cubit = context.read<OrderBundleCubit>();
    final notes = await showDialog<String>(
      context: context,
      builder: (_) => _NotesDialog(initial: bundle.notes),
    );

    // An empty box clears the note, which the server reads as null.
    if (notes != null) await cubit.updateNotes(notes.trim().isEmpty ? null : notes.trim());
  }
}

class _NotesDialog extends StatefulWidget {
  const _NotesDialog({this.initial});

  final String? initial;

  @override
  State<_NotesDialog> createState() => _NotesDialogState();
}

class _NotesDialogState extends State<_NotesDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('ملاحظات المجموعة'),
      content: AppTextField(
        controller: _controller,
        keyboardType: TextInputType.multiline,
        minLines: 3,
        maxLines: 6,
        autofocus: true,
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('إلغاء')),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
