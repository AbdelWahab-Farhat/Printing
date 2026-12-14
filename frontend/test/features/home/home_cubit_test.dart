import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/widgets/profile_photo_sheet.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/auth/repositories/auth_repository.dart';
import 'package:dayaa/features/auth/usecases/change_my_photo.dart';
import 'package:dayaa/features/auth/usecases/get_current_user.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/viewmodel/home_cubit.dart';
import 'package:dayaa/features/home/repositories/home_repository.dart';
import 'package:dayaa/features/home/usecases/get_home_summary.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// Both contracts are faked, so nothing here touches Dio, the Keychain or a placeholder
/// implementation that will be deleted the day the endpoint lands.
///
/// Arrange - Act - Assert throughout.
class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockHomeRepository extends Mock implements HomeRepository {}

void main() {
  late _MockAuthRepository authRepository;
  late _MockHomeRepository homeRepository;
  late HomeCubit cubit;

  const user = AuthUser(id: 2, name: 'موظف', phone: '0911000001', employeeCode: '1002');

  const summary = HomeSummary(
    totalOrders: 9651,
    customersCount: 8041,
    dailyOrders: 5,
    monthlyOrders: 34,
    statuses: [OrderStatusCount(status: 'new', label: 'الجديدة', count: 72)],
  );

  setUp(() {
    authRepository = _MockAuthRepository();
    homeRepository = _MockHomeRepository();
    cubit = HomeCubit(
      getCurrentUser: GetCurrentUser(authRepository),
      getHomeSummary: GetHomeSummary(homeRepository),
      changeMyPhoto: ChangeMyPhoto(authRepository),
    );
  });

  tearDown(() => cubit.close());

  void arrangeUser(Either<Failure, AuthUser> result) {
    when(() => authRepository.currentUser()).thenAnswer((_) async => result);
  }

  void arrangeSummary(Either<Failure, HomeSummary> result) {
    when(() => homeRepository.summary()).thenAnswer((_) async => result);
  }

  group('load', () {
    blocTest<HomeCubit, HomeState>(
      'goes loading then loaded with the employee and the numbers',
      setUp: () {
        // Arrange
        arrangeUser(right(user));
        arrangeSummary(right(summary));
      },
      build: () => cubit,
      // Act
      act: (cubit) => cubit.load(),
      // Assert
      expect: () => const [HomeState.loading(), HomeState.loaded(user: user, summary: summary)],
    );

    blocTest<HomeCubit, HomeState>(
      'fails when nobody can be named, even though the numbers arrived',
      setUp: () {
        // Arrange
        arrangeUser(left(const Failure.unauthorized(message: 'انتهت الجلسة')));
        arrangeSummary(right(summary));
      },
      build: () => cubit,
      // Act
      act: (cubit) => cubit.load(),
      // Assert
      expect: () => const [
        HomeState.loading(),
        HomeState.failure(Failure.unauthorized(message: 'انتهت الجلسة')),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      "shows the server's own message rather than a generic one",
      setUp: () {
        // Arrange
        arrangeUser(right(user));
        arrangeSummary(left(const Failure.server(message: 'تعذر جلب الإحصائيات')));
      },
      build: () => cubit,
      // Act
      act: (cubit) => cubit.load(),
      // Assert
      expect: () => const [
        HomeState.loading(),
        HomeState.failure(Failure.server(message: 'تعذر جلب الإحصائيات')),
      ],
    );
  });

  group('refresh', () {
    blocTest<HomeCubit, HomeState>(
      'keeps the numbers on screen while it runs',
      setUp: () {
        // Arrange
        arrangeUser(right(user));
        arrangeSummary(right(summary));
      },
      build: () => cubit,
      // Act
      act: (cubit) async {
        await cubit.load();
        await cubit.refresh();
      },
      // Assert — nothing between the two loads blanks the screen.
      expect: () => const [
        HomeState.loading(),
        HomeState.loaded(user: user, summary: summary),
        HomeState.loaded(user: user, summary: summary, isRefreshing: true),
        HomeState.loaded(user: user, summary: summary),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'a failed refresh leaves the last good screen up',
      setUp: () {
        // Arrange
        arrangeUser(right(user));
        arrangeSummary(right(summary));
      },
      build: () => cubit,
      // Act
      act: (cubit) async {
        await cubit.load();
        arrangeSummary(left(const Failure.network(message: 'لا يوجد اتصال')));
        await cubit.refresh();
      },
      // Assert — it comes back to the numbers it already had, never to an error page, and
      // carries why so the screen can offer a retry (QA28).
      expect: () => const [
        HomeState.loading(),
        HomeState.loaded(user: user, summary: summary),
        HomeState.loaded(user: user, summary: summary, isRefreshing: true),
        HomeState.loaded(
          user: user,
          summary: summary,
          refreshError: Failure.network(message: 'لا يوجد اتصال'),
        ),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'the next attempt clears the error, and a successful one brings the new numbers',
      setUp: () {
        // Arrange
        arrangeUser(right(user));
        arrangeSummary(left(const Failure.network(message: 'لا يوجد اتصال')));
      },
      build: () => cubit,
      seed: () => const HomeState.loaded(
        user: user,
        summary: summary,
        refreshError: Failure.network(message: 'قديم'),
      ),
      // Act
      act: (cubit) async {
        arrangeSummary(right(_fresher));
        await cubit.refresh();
      },
      // Assert — the retry runs without the old error showing, then lands clean.
      expect: () => const [
        HomeState.loaded(user: user, summary: summary, isRefreshing: true),
        HomeState.loaded(user: user, summary: _fresher),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'a first load that fails is still a failure page: there is nothing to keep',
      setUp: () {
        // Arrange
        arrangeUser(right(user));
        arrangeSummary(left(const Failure.network(message: 'لا يوجد اتصال')));
      },
      build: () => cubit,
      // Act
      act: (cubit) => cubit.refresh(),
      // Assert
      expect: () => const [
        HomeState.loading(),
        HomeState.failure(Failure.network(message: 'لا يوجد اتصال')),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'refreshing before anything loaded is a first load',
      setUp: () {
        // Arrange
        arrangeUser(right(user));
        arrangeSummary(right(summary));
      },
      build: () => cubit,
      // Act
      act: (cubit) => cubit.refresh(),
      // Assert
      expect: () => const [HomeState.loading(), HomeState.loaded(user: user, summary: summary)],
    );

    test('an older answer arriving after a newer one does not replace it', () async {
      // Arrange — the first pull is slow, the second is quick.
      arrangeUser(right(user));
      arrangeSummary(right(summary));
      await cubit.load();

      const older = HomeSummary(
        totalOrders: 1,
        customersCount: 1,
        dailyOrders: 1,
        monthlyOrders: 1,
      );
      const newer = HomeSummary(
        totalOrders: 2,
        customersCount: 2,
        dailyOrders: 2,
        monthlyOrders: 2,
      );
      final slow = Completer<Either<Failure, HomeSummary>>();
      var calls = 0;
      when(() => homeRepository.summary()).thenAnswer((_) {
        calls++;

        return calls == 1 ? slow.future : Future.value(right(newer));
      });

      // Act
      final first = cubit.refresh();
      await cubit.refresh();
      slow.complete(right(older));
      await first;

      // Assert
      expect(cubit.state, const HomeState.loaded(user: user, summary: newer));
    });
  });

  group('changePhoto', () {
    const withPhoto = AuthUser(
      id: 2,
      name: 'موظف',
      phone: '0911000001',
      employeeCode: '1002',
      photoUrl: 'https://example.test/users/2/a.jpg',
    );

    blocTest<HomeCubit, HomeState>(
      'redraws the card with the account the server answered, numbers untouched',
      setUp: () {
        // Arrange
        when(() => authRepository.removeMyPhoto()).thenAnswer((_) async => right(user));
      },
      build: () => cubit,
      seed: () => const HomeState.loaded(user: withPhoto, summary: summary),
      // Act
      act: (cubit) async => expect(await cubit.changePhoto(const RemoveProfilePhoto()), isNull),
      // Assert
      expect: () => const [HomeState.loaded(user: user, summary: summary)],
    );

    blocTest<HomeCubit, HomeState>(
      'answers the failure and leaves the screen as it was',
      setUp: () {
        // Arrange
        when(
          () => authRepository.removeMyPhoto(),
        ).thenAnswer((_) async => left(const Failure.server(message: 'تعذر الحذف')));
      },
      build: () => cubit,
      seed: () => const HomeState.loaded(user: withPhoto, summary: summary),
      // Act
      act: (cubit) async => expect(
        await cubit.changePhoto(const RemoveProfilePhoto()),
        const Failure.server(message: 'تعذر الحذف'),
      ),
      // Assert
      expect: () => const <HomeState>[],
    );
  });
}

const _fresher = HomeSummary(
  totalOrders: 9652,
  customersCount: 8041,
  dailyOrders: 6,
  monthlyOrders: 35,
  statuses: [OrderStatusCount(status: 'new', label: 'الجديدة', count: 73)],
);
