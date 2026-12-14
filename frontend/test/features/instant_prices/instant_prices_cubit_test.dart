import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/presentation/viewmodel/instant_prices_cubit.dart';
import 'package:dayaa/features/instant_prices/repositories/instant_price_repository.dart';
import 'package:dayaa/features/instant_prices/usecases/acknowledge_instant_prices.dart';
import 'package:dayaa/features/instant_prices/usecases/get_instant_prices.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// «البيع الفوري» on the home screen — INSTANT-PRICES-HANDOVER.md §5; spec §6, §8.
///
/// Arrange - Act - Assert throughout.
class _MockRepository extends Mock implements InstantPriceRepository {}

void main() {
  late _MockRepository repository;
  late StreamController<void> pushes;

  const changed = InstantPriceProduct(
    id: 7,
    name: 'أكياس شحن سادة',
    unit: 'kilogram',
    unitLabel: 'سعر الكيلو',
    revisionId: 12,
    price: PriceRange(min: '36.000', max: '36.000'),
    previous: PriceRange(min: '32.000', max: '32.000'),
    alert: 'تم تحديث السعر',
    needsAcknowledgement: true,
    sizes: [InstantPriceSize(id: 1, label: 'صغير', price: '36.000', previousPrice: '32.000')],
  );

  const board = InstantPriceBoard(products: [changed]);

  const offline = Failure.network(message: 'لا اتصال');

  InstantPricesCubit build() => InstantPricesCubit(
    getPrices: GetInstantPrices(repository),
    acknowledge: AcknowledgeInstantPrices(repository),
    pushes: pushes.stream,
  );

  setUp(() {
    repository = _MockRepository();
    pushes = StreamController<void>.broadcast();
    when(() => repository.lastSaved()).thenReturn(null);
  });

  tearDown(() => pushes.close());

  group('load', () {
    blocTest<InstantPricesCubit, InstantPricesState>(
      'shows the skeleton, then the prices',
      setUp: () => when(() => repository.board()).thenAnswer((_) async => right(board)),
      build: build,
      // Act
      act: (cubit) => cubit.load(),
      // Assert
      expect: () => const [InstantPricesState.loading(), InstantPricesState.loaded(board: board)],
    );

    blocTest<InstantPricesCubit, InstantPricesState>(
      'offline with saved prices shows them as possibly out of date',
      setUp: () {
        when(() => repository.board()).thenAnswer((_) async => left(offline));
        when(() => repository.lastSaved()).thenReturn(board);
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [
        InstantPricesState.loading(),
        InstantPricesState.loaded(board: board, isStale: true),
      ],
    );

    blocTest<InstantPricesCubit, InstantPricesState>(
      'offline with nothing saved fails — no price is ever invented',
      setUp: () => when(() => repository.board()).thenAnswer((_) async => left(offline)),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [InstantPricesState.loading(), InstantPricesState.failure(offline)],
    );
  });

  group('refresh', () {
    blocTest<InstantPricesCubit, InstantPricesState>(
      'a failed refresh keeps the prices on screen and marks them stale',
      setUp: () => when(() => repository.board()).thenAnswer((_) async => left(offline)),
      build: build,
      seed: () => const InstantPricesState.loaded(board: board),
      act: (cubit) => cubit.refresh(),
      expect: () => const [
        InstantPricesState.loaded(board: board, isRefreshing: true),
        InstantPricesState.loaded(board: board, isStale: true),
      ],
    );

    blocTest<InstantPricesCubit, InstantPricesState>(
      'coming back online clears the warning',
      setUp: () => when(() => repository.board()).thenAnswer((_) async => right(board)),
      build: build,
      seed: () => const InstantPricesState.loaded(board: board, isStale: true),
      act: (cubit) => cubit.refresh(),
      expect: () => const [
        InstantPricesState.loaded(board: board, isStale: true, isRefreshing: true),
        InstantPricesState.loaded(board: board),
      ],
    );

    blocTest<InstantPricesCubit, InstantPricesState>(
      'a push arriving reads the prices again',
      setUp: () => when(() => repository.board()).thenAnswer((_) async => right(board)),
      build: build,
      seed: () => const InstantPricesState.loaded(board: board),
      act: (cubit) => pushes.add(null),
      wait: const Duration(milliseconds: 10),
      verify: (_) => verify(() => repository.board()).called(1),
    );
  });

  group('acknowledge', () {
    blocTest<InstantPricesCubit, InstantPricesState>(
      'once the server has it, the card reads as read',
      setUp: () => when(() => repository.acknowledge(productId: 7, revisionId: 12)).thenAnswer(
        (_) async => right(const InstantPriceAcknowledgement(productId: 7, revisionId: 12)),
      ),
      build: build,
      seed: () => const InstantPricesState.loaded(board: board),
      act: (cubit) => cubit.acknowledge(changed),
      expect: () => [
        const InstantPricesState.loaded(board: board, acknowledging: {7}),
        InstantPricesState.loaded(board: InstantPriceBoard(products: [changed.acknowledged()])),
      ],
    );

    test('a failure keeps the alert and is handed back for the screen to say', () async {
      // Arrange
      const refused = Failure.server(message: 'تعذّر الحفظ', statusCode: 500);
      when(
        () => repository.acknowledge(productId: 7, revisionId: 12),
      ).thenAnswer((_) async => left(refused));
      final cubit = build()..emit(const InstantPricesState.loaded(board: board));

      // Act
      final failure = await cubit.acknowledge(changed);

      // Assert
      expect(failure, refused);
      expect(cubit.state, const InstantPricesState.loaded(board: board));
      await cubit.close();
    });

    test('prices that changed again meanwhile are read again, not marked read', () async {
      // Arrange — spec test 22.
      const outdated = Failure.server(message: 'تغيّرت الأسعار مرة أخرى', statusCode: 409);
      const newer = InstantPriceBoard(products: [changed]);
      when(
        () => repository.acknowledge(productId: 7, revisionId: 12),
      ).thenAnswer((_) async => left(outdated));
      when(() => repository.board()).thenAnswer((_) async => right(newer));
      final cubit = build()..emit(const InstantPricesState.loaded(board: board));

      // Act
      final failure = await cubit.acknowledge(changed);
      await Future<void>.delayed(Duration.zero);

      // Assert
      expect(failure, outdated);
      verify(() => repository.board()).called(1);
      expect(
        (cubit.state as InstantPricesLoaded).board.products.single.needsAcknowledgement,
        isTrue,
      );
      await cubit.close();
    });

    blocTest<InstantPricesCubit, InstantPricesState>(
      'a second tap while the first is on its way sends nothing',
      build: build,
      seed: () => const InstantPricesState.loaded(board: board, acknowledging: {7}),
      act: (cubit) => cubit.acknowledge(changed),
      expect: () => const <InstantPricesState>[],
      verify: (_) => verifyNever(
        () => repository.acknowledge(
          productId: any(named: 'productId'),
          revisionId: any(named: 'revisionId'),
        ),
      ),
    );
  });

  group('the card once read', () {
    test('strikes nothing and asks nothing', () {
      // Act
      final read = changed.acknowledged();

      // Assert
      expect(read.previous, isNull);
      expect(read.alert, isNull);
      expect(read.needsAcknowledgement, isFalse);
      expect(read.sizes.single.previousPrice, isNull);
      expect(read.price, changed.price);
    });
  });
}
