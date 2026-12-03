import 'dart:async';

import 'package:dayaa/features/followups/presentation/viewmodel/followup_today_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Reads «مهام اليوم» again when the app comes back on a later day than the list it shows.
///
/// A phone keeps the app in memory overnight, so without this the home box and the list would
/// open the next morning on yesterday's tasks — and the first read of a day is also the one that
/// hands out that day's tasks if the morning run was missed (CUSTOMER-FOLLOWUP-API.md §7, rule 4).
class FollowupDayWatch extends StatefulWidget {
  const FollowupDayWatch({required this.child, super.key});

  final Widget child;

  @override
  State<FollowupDayWatch> createState() => _FollowupDayWatchState();
}

class _FollowupDayWatchState extends State<FollowupDayWatch> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(
        context.read<FollowupTodayCubit>().reloadIfStale(DateTime.now()),
      ),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
