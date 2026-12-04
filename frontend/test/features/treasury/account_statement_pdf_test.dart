import 'dart:typed_data';

import 'package:dayaa/features/orders/models/order_invoice_pdf.dart';
import 'package:dayaa/features/orders/usecases/save_order_invoice_pdf.dart';
import 'package:dayaa/features/treasury/models/account_statement_pdf.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'treasury_fixtures.dart';

/// The printed account statement: its figures, its wording, and that a real document comes out
/// for every shape of statement — a receivable, a dollar account, a reversed line, a line with
/// no date, and one long enough to run onto many pages.
///
/// Arrange - Act - Assert throughout.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late InvoiceAssets assets;

  const primula = TreasuryAccount(
    id: 40,
    name: 'بريمولا الهادي',
    kind: AccountKind.payable,
    kindLabel: 'ذمة مالية',
    isDefault: false,
    isActive: true,
    isSystem: false,
    isSpendable: false,
    isPayable: true,
    isReceivable: true,
    balance: '630.00',
  );

  const dollars = TreasuryAccount(
    id: 41,
    name: 'خزنة الدولار',
    kind: AccountKind.cash,
    kindLabel: 'خزنة',
    isDefault: false,
    isActive: true,
    isSystem: false,
    isSpendable: true,
    currency: Currency.usd,
    balance: '-20.00',
  );

  TreasuryMovement line({
    required int id,
    required String signed,
    required String after,
    String? before,
    bool isReversed = false,
    bool isReversal = false,
    DateTime? at,
    String? notes,
  }) => TreasuryMovement(
    id: id,
    kind: signed.startsWith('-') ? 'transfer_out' : 'deposit',
    kindLabel: signed.startsWith('-') ? 'تحويل صادر' : 'إيداع',
    isIn: !signed.startsWith('-'),
    signedAmount: signed,
    isReversal: isReversal,
    isReversed: isReversed,
    balanceAfter: after,
    balanceBefore: before,
    occurredAt: at ?? DateTime(2026, 11, id.clamp(1, 28), 10, 30),
    counterpartName: 'الكاش الرئيسي',
    orderId: id.isEven ? 1200 + id : null,
    notes: notes,
  );

  AccountStatement statementOf(
    TreasuryAccount account,
    List<TreasuryMovement> lines, {
    DateTime? from,
    DateTime? to,
  }) => AccountStatement(
    account: account,
    lines: lines,
    from: from,
    to: to,
    printedAt: DateTime(2026, 12, 2, 9, 5),
  );

  setUpAll(() async {
    assets = await SaveOrderInvoicePdf.loadAssets();
  });

  group('the figures', () {
    test('opening is the first line before, closing the last line after, totals added up', () {
      // Arrange — 1,000 owed to us, 370 received, then a 0.5 debt recorded.
      final statement = statementOf(primula, [
        line(id: 1, signed: '-370.00', before: '1000.00', after: '630.00'),
        line(id: 2, signed: '+0.50', before: '630.00', after: '630.50'),
        line(id: 3, signed: '+1250.25', before: '630.50', after: '1880.75'),
      ]);

      // Act & Assert
      expect(statement.opening, '1000.00');
      expect(statement.closing, '1880.75');
      expect(statement.totalIn, '1250.750');
      expect(statement.totalOut, '370.000');
    });

    test('an older server without «before» still gets an opening balance', () {
      // Arrange
      final statement = statementOf(cashBox, [
        line(id: 1, signed: '-40.00', after: '60.00'),
      ]);

      // Act & Assert — 60 after a 40 that left: 100 before.
      expect(statement.opening, '100.000');
    });

    test('a statement with no lines has no balances to state', () {
      // Arrange
      final statement = statementOf(cashBox, const []);

      // Act & Assert
      expect(statement.opening, isNull);
      expect(statement.closing, isNull);
      expect(statement.totalIn, '0.000');
    });
  });

  group('how a balance is worded', () {
    test('a receivable says owed to us or we owe, never a sign', () {
      // Act & Assert
      expect(AccountStatementPdf.balanceLabel('630.00', primula), 'لنا 630');
      expect(AccountStatementPdf.balanceLabel('-4370.00', primula), 'علينا 4,370');
      expect(AccountStatementPdf.balanceLabel('0.00', primula), '0');
    });

    test('any other account prints its figure, with a sign only when overdrawn', () {
      // Act & Assert
      expect(AccountStatementPdf.balanceLabel('1250.50', cashBox), '1,250.5');
      expect(AccountStatementPdf.balanceLabel('-20.00', dollars), '- 20');
      expect(AccountStatementPdf.balanceLabel(null, cashBox), '—');
    });
  });

  group('the correction reference (§٢٦)', () {
    test('a correction names the line it moved money off', () {
      // Arrange
      final correction = TreasuryMovement(
        id: 7,
        kind: 'reclassification',
        kindLabel: 'تصحيح حركة مالية',
        isIn: true,
        signedAmount: '+630.00',
        isReversal: false,
        correctsMovementId: 3,
        correctsLine: CorrectedLine(
          id: 3,
          amount: '630.00',
          accountName: 'مصرف دعاية',
          occurredAt: DateTime(2026, 11, 28, 10),
        ),
      );

      // Act & Assert
      expect(AccountStatementPdf.correctionOf(correction), 'يصحّح: 630 · مصرف دعاية · 2026-11-28');
    });

    test('a corrected line names the party its money went to', () {
      // Arrange
      const corrected = TreasuryMovement(
        id: 3,
        kind: 'deposit',
        kindLabel: 'إيداع',
        isIn: true,
        signedAmount: '+630.00',
        isReversal: false,
        isCorrected: true,
        correctedIntoParty: 'بريمولا',
      );

      // Act & Assert
      expect(AccountStatementPdf.correctionOf(corrected), 'نُقل مالها إلى ذمة بريمولا');
      expect(AccountStatementPdf.correctionOf(line(id: 4, signed: '+1.00', after: '1.00')), isNull);
    });

    test('a statement with a correction, the employee and the balance before still lays out', () async {
      // Arrange
      final statement = statementOf(primula, [
        TreasuryMovement(
          id: 7,
          kind: 'reclassification',
          kindLabel: 'تصحيح حركة مالية',
          isIn: true,
          signedAmount: '+630.00',
          isReversal: false,
          balanceBefore: '0.00',
          balanceAfter: '630.00',
          occurredAt: DateTime(2026, 11, 29, 9),
          counterpartName: 'مصرف دعاية',
          recorderName: 'أحمد',
          notes: 'عربون زبون لدى بريمولا',
          correctsLine: CorrectedLine(id: 3, amount: '630.00', accountName: 'مصرف دعاية', occurredAt: DateTime(2026, 11, 28)),
        ),
      ]);

      // Act
      final bytes = await AccountStatementPdf.build(statement: statement, assets: assets);

      // Assert
      expect(String.fromCharCodes(bytes.sublist(0, 4)), '%PDF');
      expect(_pageCount(bytes), 1);
    });
  });

  group('the document', () {
    test('a receivable statement is a real PDF with the Arabic faces embedded', () async {
      // Arrange — «الهادي» is the name whose final ya once took an invoice down.
      final statement = statementOf(
        primula,
        [
          line(id: 1, signed: '-370.00', before: '1000.00', after: '630.00', notes: 'دفعة نقدية'),
          line(id: 2, signed: '+630.00', before: '630.00', after: '1260.00', isReversed: true),
          line(id: 3, signed: '-630.00', before: '1260.00', after: '630.00', isReversal: true),
        ],
        from: DateTime(2026, 11),
        to: DateTime(2026, 11, 30),
      );

      // Act
      final bytes = await AccountStatementPdf.build(statement: statement, assets: assets);

      // Assert
      expect(String.fromCharCodes(bytes.sublist(0, 4)), '%PDF');
      expect(bytes.length, greaterThan(20000));
      expect(_pageCount(bytes), 1);
    });

    test('a dollar account, an open period and a line with no date still lay out', () async {
      // Arrange
      final statement = statementOf(dollars, [
        const TreasuryMovement(
          id: 9,
          kind: 'expense',
          kindLabel: 'مصروف',
          isIn: false,
          signedAmount: '-20.00',
          isReversal: false,
          balanceAfter: '-20.00',
          balanceBefore: '0.00',
          categoryName: 'ضيافة',
        ),
      ], from: DateTime(2026, 11));

      // Act
      final bytes = await AccountStatementPdf.build(statement: statement, assets: assets);

      // Assert
      expect(String.fromCharCodes(bytes.sublist(0, 4)), '%PDF');
    });

    test('a long statement runs onto as many pages as it needs', () async {
      // Arrange — far more than one A4 page holds, and past the package's default of 20 pages.
      final many = [
        for (var i = 1; i <= 900; i++)
          line(id: i, signed: '+1.00', before: '${i - 1}.00', after: '$i.00'),
      ];

      // Act
      final bytes = await AccountStatementPdf.build(
        statement: statementOf(cashBox, many),
        assets: assets,
      );

      // Assert
      expect(_pageCount(bytes), greaterThan(20));
    });

    test('an empty statement still yields a document', () async {
      // Act
      final bytes = await AccountStatementPdf.build(
        statement: statementOf(cashBox, const []),
        assets: assets,
      );

      // Assert
      expect(String.fromCharCodes(bytes.sublist(0, 4)), '%PDF');
    });
  });

  test('the file is named for the account and the day, without characters a disk refuses', () {
    // Arrange
    final statement = statementOf(
      const TreasuryAccount(
        id: 3,
        name: 'عهدة / أحمد',
        kind: AccountKind.custody,
        kindLabel: 'عهدة',
        isDefault: false,
        isActive: true,
        isSystem: false,
        isSpendable: false,
      ),
      const [],
    );

    // Act
    final name = AccountStatementPdf.fileNameFor(statement);

    // Assert
    expect(name, 'كشف-حساب-عهدة-أحمد-2026-12-02.pdf');
  });
}

int _pageCount(Uint8List bytes) =>
    RegExp(r'/Type\s*/Page[^s]').allMatches(String.fromCharCodes(bytes)).length;
