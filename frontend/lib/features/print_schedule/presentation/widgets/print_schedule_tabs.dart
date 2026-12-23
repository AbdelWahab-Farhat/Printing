import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/core/widgets/app_tab_bar.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "In progress" and "Done", each with its count, and the bags of the one selected.
///
/// The counts are the lengths of the two lists themselves, so a count can never disagree with
/// what is under it. In a closed schedule nothing is in progress any more, so the first tab says
/// "Not done" there.
class PrintScheduleTabs extends StatefulWidget {
  const PrintScheduleTabs({
    required this.schedule,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final PrintSchedule schedule;
  final PrintScheduleTab selected;
  final ValueChanged<PrintScheduleTab> onSelected;

  @override
  State<PrintScheduleTabs> createState() => _PrintScheduleTabsState();
}

class _PrintScheduleTabsState extends State<PrintScheduleTabs> with SingleTickerProviderStateMixin {
  late final TabController _controller = TabController(
    length: PrintScheduleTab.values.length,
    vsync: this,
    initialIndex: widget.selected.index,
  )..addListener(_onChanged);

  void _onChanged() {
    final tab = PrintScheduleTab.values[_controller.index];
    if (tab != widget.selected) widget.onSelected(tab);
  }

  /// The selection is kept by the cubit, which also moves it: managing starts on in progress.
  @override
  void didUpdateWidget(covariant PrintScheduleTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.index != widget.selected.index) _controller.index = widget.selected.index;
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final schedule = widget.schedule;
    final figures = schedule.figures;
    final done = widget.selected == PrintScheduleTab.done;
    final kilos = done ? figures.kilosPrinted : figures.kilosRemaining;

    final first = schedule.isActive ? 'جاري التنفيذ' : 'غير منفذة';
    final left = schedule.entriesOf(PrintScheduleTab.inProgress).length;
    final finished = schedule.entriesOf(PrintScheduleTab.done).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTabBar(
          controller: _controller,
          labels: ['$first (${left.grouped})', 'تم التنفيذ (${finished.grouped})'],
        ),
        SizedBox(height: 10.h),
        Text(
          [
            if (done)
              '${figures.bagsPrinted.grouped} كيس مطبوع'
            else
              '${figures.bagsRemaining.grouped} كيس متبقٍ',
            if (thousandths(kilos) > BigInt.zero) '${kilos.grouped} كغ',
          ].join(' · '),
          style: context.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
