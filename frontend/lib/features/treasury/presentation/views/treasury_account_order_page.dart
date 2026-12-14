import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/presentation/viewmodel/account_groups.dart';
import 'package:dayaa/features/treasury/presentation/viewmodel/account_order_cubit.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// «ترتيب الحسابات» — the order of the accounts inside each group, behind `treasury.manage`.
/// TREASURY-DESIGN §٢٦. Hands back `true` once an order was saved, so the accounts page reads
/// itself again.
class TreasuryAccountOrderPage extends StatelessWidget {
  const TreasuryAccountOrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AccountOrderCubit(getAccounts: sl(), reorderAccounts: sl())..load(),
      child: const _OrderView(),
    );
  }
}

class _OrderView extends StatelessWidget {
  const _OrderView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AccountOrderCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text('ترتيب الحسابات')),
      body: BlocBuilder<AccountOrderCubit, AccountOrderState>(
        builder: (context, state) => switch (state) {
          AccountOrderLoading() => const Center(child: CircularProgressIndicator()),
          AccountOrderFailed(:final failure) => Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(failure.message, textAlign: TextAlign.center),
                  SizedBox(height: 16.h),
                  AppButton.tonal(label: 'إعادة المحاولة', onPressed: cubit.load),
                ],
              ),
            ),
          ),
          AccountOrderLoaded() => _Loaded(state: state),
        },
      ),
    );
  }
}

class _Loaded extends StatefulWidget {
  const _Loaded({required this.state});

  final AccountOrderLoaded state;

  @override
  State<_Loaded> createState() => _LoadedState();
}

class _LoadedState extends State<_Loaded> {
  /// The first group opens with the screen; the rest wait to be asked for.
  late final Set<AccountKind> _open = {
    if (widget.state.groups.firstOrNull case final first?) first.kind,
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AccountOrderCubit>();
    final state = widget.state;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
            children: [
              Text(
                'ترتيب الحسابات داخل كل مجموعة. الحساب الافتراضي يبقى أولاً، والحساب الجديد يُضاف في آخر مجموعته.',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 12.h),
              for (final group in state.groups) ...[
                _GroupHeader(
                  group: group,
                  open: _open.contains(group.kind),
                  onTap: () => setState(() {
                    if (!_open.remove(group.kind)) _open.add(group.kind);
                  }),
                ),
                if (_open.contains(group.kind)) _GroupRows(group: group, cubit: cubit),
                SizedBox(height: 10.h),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
            child: SizedBox(
              width: double.infinity,
              child: AppButton(
                key: const ValueKey('save-account-order'),
                label: 'حفظ الترتيب',
                isLoading: state.saving,
                onPressed: state.changed ? () => unawaited(_save(context, cubit)) : null,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _save(BuildContext context, AccountOrderCubit cubit) async {
    final failure = await cubit.save();

    if (!context.mounted) return;

    if (failure != null) {
      context.showFailure(failure);

      return;
    }

    context
      ..handBack(true)
      ..showSuccess('تم حفظ الترتيب');
    context.pop();
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.group, required this.open, required this.onTap});

  final OrderGroup group;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Material(
      color: open ? scheme.secondaryContainer : scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        key: ValueKey('order-group-${group.kind.wire}'),
        borderRadius: BorderRadius.circular(14.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  accountGroupLabel(group.kind),
                  style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Icon(open ? AppIcons.collapse : AppIcons.expand),
            ],
          ),
        ),
      ),
    );
  }
}

/// The default pinned first, then a list dragged by its handle or stepped by its arrows.
class _GroupRows extends StatelessWidget {
  const _GroupRows({required this.group, required this.cubit});

  final OrderGroup group;
  final AccountOrderCubit cubit;

  @override
  Widget build(BuildContext context) {
    final last = group.movable.length - 1;

    return Column(
      children: [
        if (group.pinned case final pinned?)
          _Row(account: pinned, subtitle: 'الحساب الافتراضي'),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: group.movable.length,
          onReorderItem: (from, to) => cubit.reorder(group.kind, from, to),
          itemBuilder: (context, index) {
            final account = group.movable[index];

            return _Row(
              key: ValueKey('order-row-${account.id}'),
              account: account,
              index: index,
              onUp: index == 0 ? null : () => cubit.moveUp(group.kind, index),
              onDown: index == last ? null : () => cubit.moveDown(group.kind, index),
            );
          },
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.account,
    this.subtitle,
    this.index,
    this.onUp,
    this.onDown,
    super.key,
  });

  final TreasuryAccount account;
  final String? subtitle;

  /// Null for the pinned default, which has no handle and no arrows.
  final int? index;
  final VoidCallback? onUp;
  final VoidCallback? onDown;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final quiet = context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final position = index;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(account.name, style: context.textTheme.bodyLarge),
                if (subtitle ?? (account.isActive ? null : 'معطَّل') case final note?)
                  Text(note, style: quiet),
              ],
            ),
          ),
          if (position != null) ...[
            IconButton(
              tooltip: 'لأعلى',
              icon: Icon(AppIcons.collapse),
              onPressed: onUp,
            ),
            IconButton(
              tooltip: 'لأسفل',
              icon: Icon(AppIcons.expand),
              onPressed: onDown,
            ),
            ReorderableDragStartListener(
              index: position,
              child: Padding(
                padding: EdgeInsets.all(8.w),
                child: Icon(AppIcons.reorder, color: scheme.onSurfaceVariant),
              ),
            ),
          ] else
            Padding(
              padding: EdgeInsets.all(8.w),
              child: Icon(accountKindIcon(account.kind), color: scheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}
