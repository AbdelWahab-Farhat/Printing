import 'package:dayaa/features/employee_wallet/presentation/viewmodel/balance_visibility_cubit.dart';
import 'package:dayaa/features/employee_wallet/repositories/balance_visibility_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The eye on the home card. Staff share phones, so the choice belongs to the employee.
///
/// Arrange - Act - Assert throughout.
void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  BalanceVisibilityCubit cubitOf(int? userId) {
    final cubit = BalanceVisibilityCubit(
      repository: BalanceVisibilityRepositoryImpl(prefs, () => userId),
    );
    addTearDown(cubit.close);

    return cubit;
  }

  test('hidden until somebody asks to see it', () {
    expect(cubitOf(1).state.isShown, isFalse);
  });

  test('the choice survives a restart, both ways', () async {
    // Act
    await cubitOf(1).toggle();

    // Assert
    expect(cubitOf(1).state.isShown, isTrue);

    // Act
    await cubitOf(1).toggle();

    // Assert
    expect(cubitOf(1).state.isShown, isFalse);
  });

  test("one employee's choice does not open the next one's balance", () async {
    // Act
    await cubitOf(1).toggle();

    // Assert
    expect(cubitOf(2).state.isShown, isFalse);
  });

  test('with nobody signed in nothing is shown and nothing is kept', () async {
    // Arrange
    final cubit = cubitOf(null);

    // Act
    await cubit.toggle();

    // Assert
    expect(cubit.state.isShown, isFalse);
    expect(prefs.getKeys(), isEmpty);
  });
}
