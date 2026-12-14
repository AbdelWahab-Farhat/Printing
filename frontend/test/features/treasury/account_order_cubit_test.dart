import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/presentation/viewmodel/account_order_cubit.dart';
import 'package:dayaa/features/treasury/repositories/treasury_repository.dart';
import 'package:dayaa/features/treasury/usecases/treasury_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTreasuryRepository extends Mock implements TreasuryRepository {}

TreasuryAccount _cash(int id, String name, {bool isDefault = false}) => TreasuryAccount(
  id: id,
  name: name,
  kind: AccountKind.cash,
  kindLabel: 'كاش',
  isDefault: isDefault,
  isActive: true,
  isSystem: false,
  isSpendable: true,
);

/// «ترتيب الحسابات» — TREASURY-DESIGN §٢٦. Arrange - Act - Assert throughout.
void main() {
  late _MockTreasuryRepository repository;

  final gargi = _cash(1, 'بريمولا قرجي', isDefault: true);
  final crownPrince = _cash(2, 'بريمولا ولي العهد');
  final ali = _cash(3, 'علي توفيق');
  final omar = _cash(4, 'عمر بادي');
  const bank = TreasuryAccount(
    id: 5,
    name: 'المصرف',
    kind: AccountKind.bank,
    kindLabel: 'مصرف',
    isDefault: true,
    isActive: true,
    isSystem: false,
    isSpendable: true,
  );

  setUp(() {
    repository = _MockTreasuryRepository();

    when(() => repository.accounts(activeOnly: any(named: 'activeOnly'))).thenAnswer(
      (_) async => Right(
        TreasuryAccounts(
          accounts: [gargi, crownPrince, ali, omar, bank],
          total: '0.00',
          canViewAll: true,
        ),
      ),
    );
    when(() => repository.reorderAccounts(any())).thenAnswer((_) async => const Right(unit));
  });

  AccountOrderCubit build() => AccountOrderCubit(
    getAccounts: GetTreasuryAccounts(repository),
    reorderAccounts: ReorderTreasuryAccounts(repository),
  );

  List<int> idsOf(AccountOrderCubit cubit) => [
    for (final group in (cubit.state as AccountOrderLoaded).groups) ...[
      ?group.pinned?.id,
      for (final account in group.movable) account.id,
    ],
  ];

  blocTest<AccountOrderCubit, AccountOrderState>(
    'pins each default first and leaves the rest movable, in the server order',
    build: build,
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      final groups = (cubit.state as AccountOrderLoaded).groups;

      expect(groups.first.pinned, gargi);
      expect(groups.first.movable, [crownPrince, ali, omar]);
      expect(groups.last.pinned, bank);
      expect(groups.last.movable, isEmpty);
    },
  );

  blocTest<AccountOrderCubit, AccountOrderState>(
    'the arrows step a row, and nothing steps past either end',
    build: build,
    act: (cubit) async {
      await cubit.load();
      cubit
        ..moveDown(AccountKind.cash, 0)
        ..moveUp(AccountKind.cash, 0)
        ..moveDown(AccountKind.cash, 2);
    },
    verify: (cubit) {
      expect(idsOf(cubit), [1, 3, 2, 4, 5]);
      expect((cubit.state as AccountOrderLoaded).changed, isTrue);
    },
  );

  blocTest<AccountOrderCubit, AccountOrderState>(
    'a drag lands where onReorderItem says',
    build: build,
    act: (cubit) async {
      await cubit.load();
      cubit.reorder(AccountKind.cash, 2, 0);
    },
    verify: (cubit) => expect(idsOf(cubit), [1, 4, 2, 3, 5]),
  );

  test('saving sends every account in its place, the default first', () async {
    // Arrange
    final cubit = build();
    addTearDown(cubit.close);
    await cubit.load();
    cubit.moveDown(AccountKind.cash, 0);

    // Act
    final failure = await cubit.save();

    // Assert
    expect(failure, isNull);
    verify(() => repository.reorderAccounts([1, 3, 2, 4, 5])).called(1);
    expect((cubit.state as AccountOrderLoaded).changed, isFalse);
  });

  test('a refused save keeps the order on screen to try again', () async {
    // Arrange
    const refusal = Failure.server(message: 'لا تملك الصلاحية');
    when(() => repository.reorderAccounts(any())).thenAnswer((_) async => const Left(refusal));
    final cubit = build();
    addTearDown(cubit.close);
    await cubit.load();
    cubit.moveDown(AccountKind.cash, 0);

    // Act
    final failure = await cubit.save();

    // Assert
    expect(failure, refusal);
    expect(idsOf(cubit), [1, 3, 2, 4, 5]);
    expect((cubit.state as AccountOrderLoaded).changed, isTrue);
  });
}
