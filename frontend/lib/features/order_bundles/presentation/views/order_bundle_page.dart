import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/order_bundles/models/bundle_hand_back.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/models/ship_together.dart';
import 'package:dayaa/features/order_bundles/presentation/viewmodel/order_bundle_cubit.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/attach_orders_sheet.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_header.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_order_tile.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_resend_confirmation.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/ship_blocks_view.dart';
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
      // Outside the view on purpose: on a delete it has to speak before the view pops the page.
      child: BlocListener<OrderBundleCubit, OrderBundleState>(
        listenWhen: (_, current) => current is OrderBundleLoaded || current is OrderBundleDeleted,
        listener: (context, state) => context.handBack(
          state is OrderBundleLoaded
              ? BundleHandBack(state.bundle, stale: state.busy || state.outdated)
              : const BundleHandBack(null),
        ),
        child: const _OrderBundleView(),
      ),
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
              PopupMenuButton<VoidCallback>(
                tooltip: 'خيارات المجموعة',
                icon: Icon(AppIcons.more),
                enabled: !state.busy,
                onSelected: (run) => run(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: () => _delete(context, cubit).ignore(),
                    child: Text('حذف المجموعة', style: TextStyle(color: context.colorScheme.error)),
                  ),
                ],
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
        BundleHeader(
          bundle: bundle,
          canEditNotes: canManage,
          onEditNotes: busy ? null : () => _editNotes(context, cubit),
        ),
        SizedBox(height: 12.h),
        if (canManage)
          Row(
            children: [
              Expanded(
                child: AppButton.tonal(
                  label: 'طلب جديد',
                  icon: AppIcons.add,
                  onPressed: busy ? null : () => _addNew(context, cubit),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: AppButton.tonal(
                  label: 'ربط طلبات',
                  icon: AppIcons.link,
                  onPressed: busy ? null : () => _attach(context, cubit),
                ),
              ),
            ],
          ),
        if (sl<Session>().can(AppPermission.manageCarrierParcels)) ...[
          SizedBox(height: 8.h),
          _ShipButton(plan: plan, bundleBusy: busy),
          SizedBox(height: 4.h),
          ShipBlocksView(blocks: shipBlocks(plan, bundle.orders)),
        ],
        SizedBox(height: 16.h),
        Text('الطلبيات (${bundle.ordersCount.grouped})', style: context.textTheme.titleMedium),
        SizedBox(height: 8.h),
        if (bundle.orders.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: Text(
              'لا توجد طلبيات في هذه المجموعة',
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final order in bundle.orders) ...[
          BundleOrderTile(
            key: ValueKey(order.id),
            order: order,
            unfolded: state.unfolded.contains(order.id),
            onToggle: () => cubit.toggleOrder(order.id),
            onOpenOrder: () async {
              await context.push(Routes.order(order.id));
              if (context.mounted) await cubit.load();
            },
            // Not for an order in an open parcel: the carrier holds it with the others, so the
            // order screen hides the same move.
            canRemove: canManage && !order.isClosed && order.nawrisParcel?.isOpen != true,
            onRemove: busy ? null : () => _detach(context, cubit, order.id),
          ),
          SizedBox(height: 8.h),
        ],
      ],
    );
  }

  Future<void> _editNotes(BuildContext context, OrderBundleCubit cubit) async {
    final notes = await showDialog<String>(
      context: context,
      builder: (_) => _NotesDialog(initial: bundle.notes),
    );

    // An empty box clears the note, which the server reads as null.
    if (notes != null) await cubit.updateNotes(notes.trim().isEmpty ? null : notes.trim());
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
