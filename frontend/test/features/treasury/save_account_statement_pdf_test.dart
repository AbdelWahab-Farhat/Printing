import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/usecases/save_account_statement_pdf.dart';
import 'package:dayaa/features/treasury/usecases/treasury_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'treasury_fixtures.dart';

/// Reading a whole statement before it is printed: every page of the period, oldest first, and
/// the two cases that stop it — too many lines, or none at all.
///
/// Arrange - Act - Assert throughout.
void main() {
  late MockTreasuryRepository repository;
  late SaveAccountStatementPdf save;

  final from = DateTime(2026, 11);
  final to = DateTime(2026, 11, 30);

  TreasuryMovement movement(int id) => TreasuryMovement(
    id: id,
    kind: 'deposit',
    kindLabel: 'إيداع',
    isIn: true,
    signedAmount: '+1.00',
    isReversal: false,
    balanceAfter: '$id.00',
  );

  Paginated<TreasuryMovement> pageOf(List<int> ids, {required int page, required int last, int? total}) =>
      Paginated(
        items: [for (final id in ids) movement(id)],
        meta: PageMeta(
          currentPage: page,
          perPage: SaveAccountStatementPdf.pageSize,
          lastPage: last,
          total: total ?? ids.length,
        ),
      );

  void answer(int page, Either<Failure, Paginated<TreasuryMovement>> result) => when(
    () => repository.movements(
      cashBox.id,
      page: page,
      perPage: SaveAccountStatementPdf.pageSize,
      from: from,
      to: to,
    ),
  ).thenAnswer((_) async => result);

  setUpAll(() => registerFallbackValue(MovementFilter.all));

  setUp(() {
    repository = MockTreasuryRepository();
    save = SaveAccountStatementPdf(GetAccountMovements(repository));
  });

  test('every page of the period is read, and the lines come back oldest first', () async {
    // Arrange — the server sends newest first.
    answer(1, Right(pageOf([6, 5, 4], page: 1, last: 2, total: 6)));
    answer(2, Right(pageOf([3, 2, 1], page: 2, last: 2, total: 6)));

    // Act
    final result = await save.collect(cashBox.id, from: from, to: to);

    // Assert
    expect(result.getOrElse(() => const []).map((line) => line.id), [1, 2, 3, 4, 5, 6]);
  });

  test('a line written between two pages is not printed twice', () async {
    // Arrange — line 7 arrived after page 1 was read, so 4 slid onto page 2.
    answer(1, Right(pageOf([6, 5, 4], page: 1, last: 2, total: 6)));
    answer(2, Right(pageOf([4, 3, 2, 1], page: 2, last: 2, total: 7)));

    // Act
    final result = await save.collect(cashBox.id, from: from, to: to);

    // Assert
    expect(result.getOrElse(() => const []).map((line) => line.id), [1, 2, 3, 4, 5, 6]);
  });

  test('a period past the limit is refused after the first page, not read to the end', () async {
    // Arrange
    answer(
      1,
      Right(pageOf([3, 2, 1], page: 1, last: 21, total: SaveAccountStatementPdf.maxLines + 1)),
    );

    // Act
    final result = await save.collect(cashBox.id, from: from, to: to);

    // Assert
    expect(result.fold((failure) => failure.message, (_) => null), SaveAccountStatementPdf.tooLongMessage);
    verifyNever(
      () => repository.movements(
        any(),
        page: 2,
        perPage: any(named: 'perPage'),
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    );
  });

  test('a page that fails stops the statement and says why', () async {
    // Arrange
    const offline = Failure.network(message: FailureMessages.noConnection);
    answer(1, Right(pageOf([6, 5, 4], page: 1, last: 2, total: 6)));
    answer(2, const Left(offline));

    // Act
    final result = await save.collect(cashBox.id, from: from, to: to);

    // Assert
    expect(result, const Left<Failure, List<TreasuryMovement>>(offline));
  });

  test('a period with no lines is not printed', () async {
    // Arrange
    answer(1, Right(pageOf(const [], page: 1, last: 1)));

    // Act
    final result = await save(cashBox, from: from, to: to);

    // Assert
    expect(result.fold((failure) => failure.message, (_) => null), SaveAccountStatementPdf.emptyMessage);
  });
}
