import 'dart:typed_data';

import 'package:dayaa/core/utils/arabic_text.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/orders/models/order_invoice_pdf.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// One account's statement over a period, ready to be drawn: the lines oldest first, and the
/// figures a printed statement opens with.
///
/// **Every balance is the server's.** The opening balance is the first line's «before», the
/// closing one the last line's «after», and each row's balance is the running sum the ledger
/// computed over the whole history (TREASURY-DESIGN §26). The phone adds up only the two totals,
/// in thousandths as whole numbers, so no float ever touches a sum of money.
class AccountStatement {
  AccountStatement({
    required this.account,
    required this.lines,
    required this.printedAt,
    this.from,
    this.to,
  });

  final TreasuryAccount account;

  /// Oldest first — the order a statement is read in, the opposite of the screen's.
  final List<TreasuryMovement> lines;

  /// The period chosen on the screen; a null end is open.
  final DateTime? from;
  final DateTime? to;

  final DateTime printedAt;

  /// What the account stood at before the period's first line. Null with no lines.
  String? get opening {
    final first = lines.firstOrNull;
    if (first == null) return null;

    if (first.balanceBefore case final before?) return before;

    // An older server sends «after» alone; «before» is the same line undone.
    if (first.balanceAfter case final after?) {
      return _fromThousandths(_thousandths(after) - _thousandths(first.signedAmount));
    }

    return null;
  }

  /// What the account stood at after the period's last line. Null with no lines.
  String? get closing => lines.lastOrNull?.balanceAfter;

  /// Every amount that came in over the period, reversed lines and their reversals included:
  /// both are on the ledger, so opening + in − out is the closing balance.
  String get totalIn => _fromThousandths(_sum(lines.where((line) => line.isIn)));

  String get totalOut => _fromThousandths(_sum(lines.where((line) => !line.isIn)));

  static int _sum(Iterable<TreasuryMovement> lines) =>
      lines.fold(0, (total, line) => total + _thousandths(line.signedAmount).abs());
}

/// The account's statement as an A4 document: the shop's mark, the account and its period, the
/// opening and closing balances, and every line in a ruled table with its running balance.
///
/// Built like [OrderInvoicePdf] and for the same reasons: the Arabic faces are embedded, the page
/// runs right to left, and it paginates — a month of a busy cash box is many pages, and the
/// column headings repeat at the top of each one.
class AccountStatementPdf {
  const AccountStatementPdf._();

  static const PdfColor _brand = PdfColor.fromInt(0xff006a69);
  static const PdfColor _ink = PdfColor.fromInt(0xff161d1c);
  static const PdfColor _quiet = PdfColor.fromInt(0xff5c6665);
  static const PdfColor _rule = PdfColor.fromInt(0xffcfd9d8);
  static const PdfColor _panel = PdfColor.fromInt(0xfff1f7f6);
  static const PdfColor _income = PdfColor.fromInt(0xff006a69);
  static const PdfColor _danger = PdfColor.fromInt(0xffba1a1a);

  /// Far above the package's default of 20: 2,000 lines is the most the app asks for, at about
  /// thirty a page.
  static const int _maxPages = 200;

  /// `كشف-حساب-بريمولا-2026-12-02.pdf`. Characters a file system refuses are replaced.
  static String fileNameFor(AccountStatement statement) {
    final name = statement.account.name.trim().replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '-');

    return 'كشف-حساب-$name-${_day(statement.printedAt)}.pdf';
  }

  static Future<Uint8List> build({
    required AccountStatement statement,
    required InvoiceAssets assets,
    InvoiceBrand brand = InvoiceBrand.shop,
  }) async {
    final document = pw.Document(
      title: 'كشف حساب ${statement.account.name}',
      author: brand.name,
      creator: brand.name,
    );

    final logo = assets.logo == null ? null : pw.MemoryImage(assets.logo!);

    document.addPage(
      pw.MultiPage(
        maxPages: _maxPages,
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: assets.base, bold: assets.bold).copyWith(
            defaultTextStyle: pw.TextStyle(font: assets.base, fontSize: 10, color: _ink),
          ),
          margin: const pw.EdgeInsets.symmetric(horizontal: 28, vertical: 26),
        ),
        header: (context) => _header(statement: statement, brand: brand, logo: logo),
        footer: _footer,
        build: (context) => [
          _summary(statement),
          pw.SizedBox(height: 14),
          if (statement.lines.isEmpty)
            _empty()
          else
            _table(statement),
        ],
      ),
    );

    return document.save();
  }

  static pw.Widget _header({
    required AccountStatement statement,
    required InvoiceBrand brand,
    required pw.ImageProvider? logo,
  }) {
    final account = statement.account;

    return pw.Column(
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            if (logo != null) ...[
              pw.SizedBox(height: 50, width: 50, child: pw.Image(logo, fit: pw.BoxFit.contain)),
              pw.SizedBox(width: 12),
            ],
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _text(
                  brand.name,
                  style: const pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: _brand),
                ),
                pw.SizedBox(height: 4),
                _text(
                  'كشف حساب',
                  style: const pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
              ],
            ),
            pw.Spacer(),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                _headerFact('الحساب', [account.name]),
                if (account.kindLabel.trim().isNotEmpty) _headerFact('النوع', [account.kindLabel]),
                _headerFact('العملة', [account.currency.label]),
                _headerFact('الفترة', _period(statement)),
                _headerFact('تاريخ الطباعة', [_day(statement.printedAt), _time(statement.printedAt)]),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Container(height: 2, color: _brand),
        pw.SizedBox(height: 12),
      ],
    );
  }

  /// A label and its value. **The value comes in parts, each its own text**: «من 2026-11-01 إلى
  /// 2026-11-30» written as one string had its dates reordered by the bidi pass, the way two
  /// numbers either side of an Arabic word always are. Laid out by the row, they cannot be.
  static pw.Widget _headerFact(String label, List<String> parts) {
    const style = pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold);

    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.end,
        children: [
          _text('$label: ', style: const pw.TextStyle(fontSize: 9, color: _quiet)),
          for (final (index, part) in parts.indexed) ...[
            if (index > 0) pw.SizedBox(width: 3),
            _text(part, style: style),
          ],
        ],
      ),
    );
  }

  /// Opening, in, out, closing — four boxes side by side, read right to left in that order.
  static pw.Widget _summary(AccountStatement statement) {
    final currency = statement.account.currency;

    pw.Widget box(String label, String value, {PdfColor colour = _ink}) => pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: pw.BoxDecoration(
          color: _panel,
          borderRadius: pw.BorderRadius.circular(6),
          border: pw.Border.all(color: _rule, width: 0.5),
        ),
        child: pw.Column(
          children: [
            _text(label, style: const pw.TextStyle(fontSize: 9, color: _quiet)),
            pw.SizedBox(height: 4),
            _text(
              value,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: colour),
            ),
          ],
        ),
      ),
    );

    String withCurrency(String figure) => '$figure ${currency.label}';

    return pw.Row(
      children: [
        box('الرصيد الافتتاحي', withCurrency(balanceLabel(statement.opening, statement.account))),
        pw.SizedBox(width: 8),
        box('إجمالي الداخل', withCurrency(statement.totalIn.grouped), colour: _income),
        pw.SizedBox(width: 8),
        box('إجمالي الخارج', withCurrency(statement.totalOut.grouped), colour: _danger),
        pw.SizedBox(width: 8),
        box('الرصيد الختامي', withCurrency(balanceLabel(statement.closing, statement.account))),
      ],
    );
  }

  static pw.Widget _empty() {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: _panel,
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: _rule, width: 0.5),
      ),
      child: _text('لا حركات في هذه الفترة', textAlign: pw.TextAlign.center),
    );
  }

  /// Date, description, in, out, balance. The heading row repeats on every page.
  static pw.Widget _table(AccountStatement statement) {
    final account = statement.account;

    return pw.Table(
      border: pw.TableBorder.symmetric(
        inside: const pw.BorderSide(color: _rule, width: 0.5),
        outside: const pw.BorderSide(color: _rule, width: 0.5),
      ),
      // Keyed by physical position, so this is the reading order backwards — see [_rtl].
      columnWidths: const {
        0: pw.FlexColumnWidth(1.9), // الرصيد
        1: pw.FlexColumnWidth(1.4), // خارج
        2: pw.FlexColumnWidth(1.4), // داخل
        3: pw.FlexColumnWidth(4.2), // البيان
        4: pw.FlexColumnWidth(1.5), // التاريخ
      },
      children: [
        pw.TableRow(
          repeat: true,
          decoration: const pw.BoxDecoration(color: _brand),
          children: _rtl([
            for (final heading in ['التاريخ', 'البيان', 'داخل', 'خارج', 'الرصيد'])
              _cell(heading, bold: true, colour: PdfColors.white, align: pw.TextAlign.center),
          ]),
        ),
        for (final (index, line) in statement.lines.indexed)
          pw.TableRow(
            decoration: index.isOdd ? const pw.BoxDecoration(color: _panel) : null,
            children: _rtl([
              _cell(
                line.occurredAt == null ? '—' : _day(line.occurredAt!),
                note: line.occurredAt == null ? null : _time(line.occurredAt!),
                align: pw.TextAlign.center,
              ),
              _description(line),
              _cell(
                line.isIn ? _unsigned(line.signedAmount) : '',
                align: pw.TextAlign.center,
                colour: line.isReversed ? _quiet : _income,
              ),
              _cell(
                line.isIn ? '' : _unsigned(line.signedAmount),
                align: pw.TextAlign.center,
                colour: line.isReversed ? _quiet : _danger,
              ),
              // After, and the balance before it under it — §٢٦ lists both.
              _cell(
                balanceLabel(line.balanceAfter, account),
                note: line.balanceBefore == null ? null : 'قبل: ${balanceLabel(line.balanceBefore, account)}',
                align: pw.TextAlign.center,
                bold: true,
              ),
            ]),
          ),
      ],
    );
  }

  /// What happened, then who and what it touched and who recorded it, then the note, then the
  /// correction reference — every field §٢٦ lists for the statement.
  static pw.Widget _description(TreasuryMovement line) {
    final title = [
      if (line.isReversal) 'إلغاء: ${line.kindLabel}' else line.kindLabel,
      if (line.isReversed) '(معكوسة)',
    ].join(' ');

    final story = [
      if (line.counterpartName case final other?) line.isIn ? 'من $other' : 'إلى $other',
      ?line.categoryName,
      ?line.employeeName,
      // No «#»: beside Arabic the bidi pass prints it after the number.
      if (line.orderId case final order?) 'الطلبية $order',
      if (line.recorderName case final who?) 'سجّلها $who',
    ].join(' · ');

    final notes = line.notes?.trim();
    final correction = _correction(line);

    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _text(
            title,
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: line.isReversed ? _quiet : _ink,
            ),
          ),
          if (story.isNotEmpty) ...[
            pw.SizedBox(height: 2),
            _text(story, style: const pw.TextStyle(fontSize: 8, color: _quiet)),
          ],
          if (notes != null && notes.isNotEmpty) ...[
            pw.SizedBox(height: 2),
            _text(notes, style: const pw.TextStyle(fontSize: 8, color: _quiet)),
          ],
          if (correction != null) ...[
            pw.SizedBox(height: 2),
            _text(correction, style: const pw.TextStyle(fontSize: 8, color: _quiet)),
          ],
        ],
      ),
    );
  }

  /// «مرجع التصحيح» — the line a correction moved money off, or the party a corrected line's
  /// money went to. Null on every other line.
  @visibleForTesting
  static String? correctionOf(TreasuryMovement line) => _correction(line);

  static String? _correction(TreasuryMovement line) {
    if (line.correctsLine case final corrected?) {
      return [
        'يصحّح: ${_unsigned(corrected.amount)}',
        ?corrected.accountName,
        if (corrected.occurredAt case final at?) _day(at),
      ].join(' · ');
    }

    if (line.isCorrected) {
      return 'نُقل مالها إلى ذمة ${line.correctedIntoParty ?? 'طرف'}';
    }

    return null;
  }

  /// A [pw.Table] lays its cells left to right whatever the page direction says, so the cells
  /// are written in reading order and reversed here — as in [OrderInvoicePdf].
  static List<pw.Widget> _rtl(List<pw.Widget> cells) => cells.reversed.toList(growable: false);

  /// Every word goes through here, folded out of presentation forms first — see
  /// [OrderInvoicePdf] for the order that failed without it.
  static pw.Widget _text(String text, {pw.TextStyle? style, pw.TextAlign? textAlign}) =>
      pw.Text(text.deshaped, style: style, textAlign: textAlign);

  static pw.Widget _cell(
    String text, {
    bool bold = false,
    PdfColor? colour,
    pw.TextAlign align = pw.TextAlign.right,
    String? note,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          _text(
            text,
            textAlign: align,
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: colour ?? _ink,
            ),
          ),
          if (note != null) ...[
            pw.SizedBox(height: 1),
            _text(note, textAlign: align, style: const pw.TextStyle(fontSize: 7.5, color: _quiet)),
          ],
        ],
      ),
    );
  }

  static pw.Widget _footer(pw.Context context) {
    return pw.Column(
      children: [
        pw.SizedBox(height: 8),
        pw.Container(height: 0.5, color: _rule),
        pw.SizedBox(height: 5),
        pw.Row(
          children: [
            _text(
              'صفحة ${context.pageNumber} من ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 8, color: _quiet),
            ),
          ],
        ),
      ],
    );
  }

  /// A balance as the account's screen says it. A receivable or a payable reads «لنا 630» /
  /// «علينا 4,370» rather than a sign; any other account prints its sign, which only an
  /// overdrawn wallet ever shows.
  @visibleForTesting
  static String balanceLabel(String? balance, TreasuryAccount account) {
    if (balance == null) return '—';

    final value = _thousandths(balance);
    final figure = _fromThousandths(value.abs()).grouped;

    if (value == 0) return '0';

    if (account.isPayable || account.isReceivable) {
      return value > 0 ? 'لنا $figure' : 'علينا $figure';
    }

    return value < 0 ? '- $figure' : figure;
  }

  static String _unsigned(String signed) => _fromThousandths(_thousandths(signed).abs()).grouped;

  static List<String> _period(AccountStatement statement) => switch ((statement.from, statement.to)) {
    (final from?, final to?) => ['من', _day(from), 'إلى', _day(to)],
    (final from?, null) => ['من', _day(from)],
    (null, final to?) => ['حتى', _day(to)],
    (null, null) => ['كل الحركات'],
  };

  static String _two(int value) => value.toString().padLeft(2, '0');

  static String _day(DateTime at) {
    final local = at.toLocal();

    return '${local.year}-${_two(local.month)}-${_two(local.day)}';
  }

  static String _time(DateTime at) {
    final local = at.toLocal();

    return '${_two(local.hour)}:${_two(local.minute)}';
  }
}

/// `'-1,250.5'` → `-1250500`. Thousandths, so a three-place amount survives; a separator or a
/// leading «+» is ignored, and anything unreadable counts as zero rather than throwing mid-page.
int _thousandths(String amount) {
  final cleaned = amount.trim().replaceAll(',', '').replaceAll('+', '');
  final negative = cleaned.startsWith('-');
  final digits = negative ? cleaned.substring(1) : cleaned;
  final point = digits.indexOf('.');
  final whole = point == -1 ? digits : digits.substring(0, point);
  final fraction = point == -1 ? '' : digits.substring(point + 1);

  final wholeValue = int.tryParse(whole.isEmpty ? '0' : whole);
  final fractionValue = int.tryParse(fraction.padRight(3, '0').substring(0, 3));

  if (wholeValue == null || fractionValue == null) return 0;

  final value = wholeValue * 1000 + fractionValue;

  return negative ? -value : value;
}

/// `-1250500` → `'-1250.500'`, the plain form [GroupedNumberText.grouped] then trims and groups.
String _fromThousandths(int value) {
  final negative = value < 0;
  final magnitude = value.abs();
  final text = '${magnitude ~/ 1000}.${(magnitude % 1000).toString().padLeft(3, '0')}';

  return negative ? '-$text' : text;
}
