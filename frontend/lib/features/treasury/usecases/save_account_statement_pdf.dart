import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/local_files.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/orders/models/order_invoice_pdf.dart';
import 'package:dayaa/features/orders/usecases/save_order_invoice_pdf.dart';
import 'package:dayaa/features/treasury/models/account_statement_pdf.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/usecases/treasury_usecases.dart';
import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;

/// Reads an account's whole statement for a period, draws it, and writes the PDF where the
/// phone's share sheet can pick it up — the same temp-file courier as [SaveOrderInvoicePdf].
///
/// **The whole period, not the lines on screen.** The screen loads twenty at a time; a printed
/// statement that stopped where the scrolling stopped would be wrong without saying so. The
/// lines are read a hundred at a time — the most the server sends — and the screen's filter and
/// search are left out: a statement is the account's ledger, all of it.
class SaveAccountStatementPdf {
  SaveAccountStatementPdf(this._getMovements, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final GetAccountMovements _getMovements;
  final DateTime Function() _now;

  /// The most the server sends in one page.
  static const int pageSize = 100;

  /// Past this the statement is refused rather than drawn: about seventy pages, and as many
  /// requests. A shorter period is the answer.
  static const int maxLines = 2000;

  static final String tooLongMessage =
      'الكشف أطول من ${maxLines.grouped} حركة — اختر فترة أقصر';

  static const String emptyMessage = 'لا حركات في هذه الفترة لطباعتها';

  static InvoiceAssets? _assets;

  /// The written file's path, or why there is none.
  Future<Either<Failure, ({String path, String fileName})>> call(
    TreasuryAccount account, {
    DateTime? from,
    DateTime? to,
  }) async {
    final collected = await collect(account.id, from: from, to: to);

    return collected.fold(Left.new, (lines) async {
      if (lines.isEmpty) return const Left(Failure.unexpected(message: emptyMessage));

      try {
        final statement = AccountStatement(
          account: account,
          lines: lines,
          from: from,
          to: to,
          printedAt: _now(),
        );
        final assets = _assets ??= await SaveOrderInvoicePdf.loadAssets();
        final bytes = await AccountStatementPdf.build(statement: statement, assets: assets);
        final fileName = AccountStatementPdf.fileNameFor(statement);
        final path = await LocalFiles.writeTemporary(fileName, bytes, mimeType: 'application/pdf');

        return Right((path: path, fileName: fileName));
      } on Object catch (error, stack) {
        // Broad for the invoice's reason: fonts, an image, the PDF writer and the filesystem
        // can each be what failed, and the exception is carried out so the toast says which.
        debugPrint('⚠️ Account statement was not built: $error\n$stack');

        return Left(Failure.unexpected(message: 'تعذّر إنشاء ملف كشف الحساب', cause: '$error'));
      }
    });
  }

  /// Every line of the period, oldest first.
  ///
  /// A line written while the pages are read pushes the rest down by one, so the next page
  /// starts with a line already read; it is dropped by id. Nothing is ever deleted from a
  /// ledger, so no line can be skipped that way.
  @visibleForTesting
  Future<Either<Failure, List<TreasuryMovement>>> collect(
    int accountId, {
    DateTime? from,
    DateTime? to,
  }) async {
    final seen = <int>{};
    final newestFirst = <TreasuryMovement>[];

    for (var page = 1; ; page++) {
      final result = await _getMovements(
        accountId,
        page: page,
        perPage: pageSize,
        from: from,
        to: to,
      );

      Failure? failure;
      Paginated<TreasuryMovement>? found;
      result.fold((value) => failure = value, (value) => found = value);

      final paginated = found;

      if (paginated == null) return Left(failure!);

      if (paginated.meta.total > maxLines) {
        return Left(Failure.unexpected(message: tooLongMessage));
      }

      for (final line in paginated.items) {
        if (seen.add(line.id)) newestFirst.add(line);
      }

      if (!paginated.hasMore || paginated.items.isEmpty) break;
    }

    return Right(newestFirst.reversed.toList(growable: false));
  }
}
