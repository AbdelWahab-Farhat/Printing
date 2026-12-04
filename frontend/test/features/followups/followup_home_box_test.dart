import 'package:bloc_test/bloc_test.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_today_cubit.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_home_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// «متابعة العملاء» on the home screen: the count left, the late and done figures, the next three
/// customers, and a tap that opens the list.
///
/// Arrange - Act - Assert throughout.
class _FixedCubit extends MockCubit<FollowupTodayState>
    implements FollowupTodayCubit {}

FollowupTask _task(int id, String name, {int daysLate = 0}) =>
    FollowupTask.fromJson({
      'id': id,
      'reason': {'key': 'lapsed', 'label': 'عميل منقطع'},
      'due_on': '2026-11-28',
      'days_late': daysLate,
      'customer': {
        'id': id,
        'name': name,
        'phone': '0912345678',
        'social_links': <Object>[],
      },
      'message': '',
    });

void main() {
  Widget host(FollowupTodayState state, VoidCallback onOpen) {
    final cubit = _FixedCubit();
    whenListen(
      cubit,
      const Stream<FollowupTodayState>.empty(),
      initialState: state,
    );

    return ScreenUtilInit(
      designSize: const Size(430, 932),
      builder: (context, _) => MaterialApp(
        home: Scaffold(
          body: BlocProvider<FollowupTodayCubit>.value(
            value: cubit,
            child: FollowupHomeBox(onOpen: onOpen),
          ),
        ),
      ),
    );
  }

  testWidgets('it counts what is left and names the next three customers', (
    tester,
  ) async {
    // Arrange
    var opened = false;
    final today = FollowupToday(
      date: '2026-11-28',
      tasks: [
        _task(1, 'أحمد', daysLate: 2),
        _task(2, 'سارة'),
        _task(3, 'علي'),
        _task(4, 'منى'),
      ],
      lateCount: 1,
      doneToday: 3,
    );

    // Act
    await tester.pumpWidget(
      host(FollowupTodayLoaded(today), () => opened = true),
    );
    await tester.tap(find.text('متابعة العملاء اليوم'));

    // Assert
    expect(find.text('4'), findsOneWidget);
    expect(find.text('متأخرة: 1 · المنجز اليوم: 3'), findsOneWidget);
    expect(find.text('أحمد'), findsOneWidget);
    expect(find.text('عميل منقطع — متأخرة'), findsOneWidget);
    expect(find.text('علي'), findsOneWidget);
    expect(find.text('منى'), findsNothing);
    expect(opened, isTrue);
  });

  testWidgets('an empty day says so', (tester) async {
    // Arrange
    const today = FollowupToday(
      date: '2026-11-28',
      tasks: [],
      lateCount: 0,
      doneToday: 5,
    );

    // Act
    await tester.pumpWidget(host(const FollowupTodayLoaded(today), () {}));

    // Assert
    expect(find.text('0'), findsOneWidget);
    expect(find.text('المنجز اليوم: 5 · لا مهام متبقية'), findsOneWidget);
  });
}
