import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:dayaa/features/carrier/models/nawris_geography.dart';
import 'package:dayaa/features/carrier/presentation/viewmodel/nawris_geography_cubit.dart';
import 'package:dayaa/features/carrier/presentation/widgets/nawris_geography_change_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' as intl;

/// «مناطق نورس» — when the sync last ran, what it found that needs a decision, and what it
/// applied by itself. Reading needs `carrier.view`; syncing and deciding need `cities.manage`.
class NawrisGeographyPage extends StatelessWidget {
  const NawrisGeographyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NawrisGeographyCubit>(
      create: (_) => sl<NawrisGeographyCubit>()..load(),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final canManage = sl<Session>().can(AppPermission.manageDeliveryLocations);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: const Text('مناطق نورس')),
        body: BlocConsumer<NawrisGeographyCubit, NawrisGeographyState>(
          listenWhen: (before, after) => after.error != null && before.error != after.error,
          listener: (context, state) {
            if (state.error != null) context.showError(state.error!);
          },
          builder: (context, state) {
            final cubit = context.read<NawrisGeographyCubit>();

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    children: [
                      _LastRunCard(run: state.latestRun),
                      if (canManage) ...[
                        SizedBox(height: 8.h),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton.outlined(
                                key: const ValueKey('geo-preview'),
                                label: 'معاينة',
                                isLoading: state.syncing,
                                onPressed: state.syncing
                                    ? null
                                    : () async {
                                        await cubit.sync(dryRun: true);

                                        final preview = cubit.state.preview;

                                        if (context.mounted && preview != null) {
                                          await _showPreview(context, preview);
                                        }
                                      },
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: AppButton(
                                key: const ValueKey('geo-sync'),
                                label: 'مزامنة الآن',
                                isLoading: state.syncing,
                                onPressed: state.syncing ? null : () => cubit.sync(dryRun: false),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                TabBar(
                  tabs: [
                    Tab(text: 'بانتظار المراجعة (${state.pendingTotal ?? state.pending.length})'),
                    const Tab(text: 'ما طُبّق'),
                  ],
                ),
                Expanded(
                  child: state.loading && state.latestRun == null && state.pending.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : TabBarView(
                          children: [
                            _PendingTab(changes: state.pending, canManage: canManage),
                            _HistoryTab(changes: state.history),
                          ],
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

String _stamp(DateTime? value) =>
    value == null ? '' : intl.DateFormat('yyyy-MM-dd HH:mm').format(value.toLocal());

class _LastRunCard extends StatelessWidget {
  const _LastRunCard({required this.run});

  final NawrisGeographyRun? run;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final run = this.run;

    final String line;
    Color? tone;

    if (run == null) {
      line = 'لم تجرِ مزامنة بعد';
    } else if (run.status == 'failed') {
      line = 'آخر مزامنة: ${_stamp(run.finishedAt ?? run.startedAt)} — فشلت: ${run.error ?? ''}';
      tone = scheme.error;
    } else if (run.isRunning) {
      line = 'آخر مزامنة: ${_stamp(run.startedAt)} — جارية';
    } else {
      line = 'آخر مزامنة: ${_stamp(run.finishedAt ?? run.startedAt)} — نجحت';
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(AppIcons.history, size: 20.sp, color: tone),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(line, style: context.textTheme.bodyMedium?.copyWith(color: tone)),
          ),
        ],
      ),
    );
  }
}

class _PendingTab extends StatelessWidget {
  const _PendingTab({required this.changes, required this.canManage});

  final List<NawrisGeographyChange> changes;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    if (changes.isEmpty) {
      return const Center(child: Text('لا شيء بانتظار المراجعة'));
    }

    final cubit = context.read<NawrisGeographyCubit>();

    final singles = [
      for (final change in changes)
        if (change.kind != 'area_new') change,
    ];

    // New areas are grouped by city: one section, one «ignore all» button.
    final byCity = <int, List<NawrisGeographyChange>>{};

    for (final change in changes) {
      if (change.kind == 'area_new' && change.city != null) {
        byCity.putIfAbsent(change.city!.id, () => []).add(change);
      }
    }

    return RefreshIndicator(
      onRefresh: cubit.load,
      child: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          for (final change in singles)
            NawrisGeographyChangeTile(
              change: change,
              onApprove: canManage ? () => _approve(context, cubit, change) : null,
              onReject: canManage ? () => cubit.reject(change.id) : null,
            ),
          for (final entry in byCity.entries) ...[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Text(
                entry.value.first.city?.name ?? '',
                style: context.textTheme.titleMedium,
              ),
            ),
            if (canManage)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: AppButton.tonal(
                  key: ValueKey('geo-reject-new-areas-${entry.key}'),
                  label: 'تجاهل كل المناطق الجديدة لهذه المدينة',
                  onPressed: () => _confirmIgnoreAll(context, cubit, entry.key),
                ),
              ),
            for (final change in entry.value)
              NawrisGeographyChangeTile(
                change: change,
                showCity: false,
                onApprove: canManage ? () => _approveNewArea(context, cubit, change) : null,
                onReject: canManage ? () => cubit.reject(change.id) : null,
              ),
          ],
        ],
      ),
    );
  }

  /// Approves a change. For a missing city or region approving removes the link, so it asks
  /// first and says what that does to the orders.
  Future<void> _approve(
    BuildContext context,
    NawrisGeographyCubit cubit,
    NawrisGeographyChange change,
  ) async {
    final (String, String)? unlink = switch (change.kind) {
      'city_missing' => (
        'إزالة ربط المدينة',
        'سيُزال ربط المدينة بنورس، ولن تُرسل طلبياتها إلى نورس حتى تُربط من جديد.',
      ),
      'region_missing' => (
        'إزالة ربط المنطقة',
        'سيُزال ربط المنطقة بنورس، وستُرسل طلبياتها بالمدينة فقط.',
      ),
      _ => null,
    };

    if (unlink != null) {
      final confirmed = await showCustomDialog(
        context: context,
        title: unlink.$1,
        description: unlink.$2,
        confirmLabel: 'إزالة الربط',
        severity: DialogSeverity.danger,
      );

      if (!(confirmed ?? false)) return;
    }

    await cubit.approve(change.id);
  }

  Future<void> _confirmIgnoreAll(BuildContext context, NawrisGeographyCubit cubit, int cityId) async {
    final confirmed = await showCustomDialog(
      context: context,
      title: 'تجاهل المناطق الجديدة',
      description: 'ستُرفض كل المناطق الجديدة المقترحة لهذه المدينة.',
      confirmLabel: 'تجاهل الكل',
    );

    if (confirmed ?? false) await cubit.rejectNewAreas(cityId);
  }

  Future<void> _approveNewArea(
    BuildContext context,
    NawrisGeographyCubit cubit,
    NawrisGeographyChange change,
  ) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NewAreaNameDialog(initial: stripRoutingSuffix(change.newName ?? '')),
    );

    if (name != null) await cubit.approve(change.id, name: name);
  }
}

/// Asks what the new region should be called, starting from Nawris's name without its routing
/// suffix.
class _NewAreaNameDialog extends StatefulWidget {
  const _NewAreaNameDialog({required this.initial});

  final String initial;

  @override
  State<_NewAreaNameDialog> createState() => _NewAreaNameDialogState();
}

class _NewAreaNameDialogState extends State<_NewAreaNameDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('اسم المنطقة الجديدة'),
      content: TextField(
        key: const ValueKey('geo-area-name'),
        controller: _controller,
        decoration: const InputDecoration(labelText: 'الاسم'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('إلغاء')),
        FilledButton(
          key: const ValueKey('geo-approve-confirm'),
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('موافقة'),
        ),
      ],
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({required this.changes});

  final List<NawrisGeographyChange> changes;

  @override
  Widget build(BuildContext context) {
    if (changes.isEmpty) {
      return const Center(child: Text('لا شيء بعد'));
    }

    return ListView(
      padding: EdgeInsets.all(16.w),
      children: [for (final change in changes) NawrisGeographyChangeTile(change: change)],
    );
  }
}

/// What a dry run found, without having changed anything.
Future<void> _showPreview(BuildContext context, NawrisGeographyRun run) {
  final report = run.report ?? const NawrisGeographyReport();

  Widget section(String title, List<String> lines) => lines.isEmpty
      ? const SizedBox.shrink()
      : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 12.h, bottom: 4.h),
              child: Text(title, style: context.textTheme.titleSmall),
            ),
            for (final line in lines) Text(line),
          ],
        );

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => ListView(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
      children: [
        Text('نتيجة المعاينة', style: context.textTheme.titleMedium),
        if (report.findings.isEmpty) const Text('لا فروق'),
        section('الفروق', [
          for (final f in report.findings)
            [
              nawrisGeographyKindLabel(f.kind),
              [f.cityName, f.regionName].whereType<String>().join(' — '),
              [f.oldName, f.newName].whereType<String>().join(' ← '),
            ].where((part) => part.isNotEmpty).join(': '),
        ]),
        section('مدن بلا مقابل لدى نورس', report.unmatchedCities),
        section('مناطق بلا مقابل لدى نورس', report.unmatchedRegions),
        section('مدن تخطّيناها لأن قائمة مناطقها فارغة', report.skippedCities),
      ],
    ),
  );
}
