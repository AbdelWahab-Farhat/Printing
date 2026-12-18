import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// The schedule-by-id route. A closed schedule needs manage on the server, so a viewer's link
/// lands on the active schedule instead of a screen whose read is refused.
///
/// Arrange - Act - Assert throughout.
void main() {
  setUp(() async => Injector.reset());

  tearDown(Injector.reset);

  /// Asks the route itself where the holder of [permissions] goes, without building a screen.
  Future<String?> redirectFor(
    WidgetTester tester,
    String path, {
    List<String> permissions = const [],
    Map<String, String> parameters = const {},
  }) async {
    sl.registerSingleton<Session>(
      Session()
        ..adopt(
          AuthUser(id: 1, name: 'عبدالوهاب', phone: '0911234567', permissions: permissions),
        ),
    );
    await tester.pumpWidget(const SizedBox());

    final location = Uri.parse(path);
    final configuration = AppRouter.instance.configuration;
    final route = configuration.findMatch(location).matches.last.route as GoRoute;

    return route.redirect!(
      tester.element(find.byType(SizedBox)),
      GoRouterState(
        configuration,
        uri: location,
        matchedLocation: path,
        fullPath: route.path,
        pathParameters: parameters,
        pageKey: const ValueKey('print-schedule'),
      ),
    );
  }

  testWidgets('a manager opens a schedule by id', (tester) async {
    // Arrange
    final path = Routes.printScheduleDetail(24);

    // Act
    final target = await redirectFor(
      tester,
      path,
      permissions: const ['print_schedule.manage'],
      parameters: const {'id': '24'},
    );

    // Assert
    expect(target, isNull);
  });

  testWidgets('a viewer is sent to the active schedule', (tester) async {
    // Arrange
    final path = Routes.printScheduleDetail(24);

    // Act
    final target = await redirectFor(
      tester,
      path,
      permissions: const ['print_schedule.view'],
      parameters: const {'id': '24'},
    );

    // Assert
    expect(target, Routes.printSchedule);
  });

  testWidgets('without either permission it goes home', (tester) async {
    // Arrange
    final path = Routes.printScheduleDetail(24);

    // Act
    final target = await redirectFor(
      tester,
      path,
      permissions: const ['orders.view'],
      parameters: const {'id': '24'},
    );

    // Assert
    expect(target, Routes.home);
  });

  testWidgets('a word that is not an id falls back to the active schedule', (tester) async {
    // Arrange
    const path = '/print-schedule/tomorrow';

    // Act
    final target = await redirectFor(
      tester,
      path,
      permissions: const ['print_schedule.manage'],
      parameters: const {'id': 'tomorrow'},
    );

    // Assert
    expect(target, Routes.printSchedule);
  });
}
