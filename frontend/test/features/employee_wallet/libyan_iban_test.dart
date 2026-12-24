import 'package:dayaa/features/employee_wallet/models/libyan_iban.dart';
import 'package:flutter_test/flutter_test.dart';

/// The same rule the server applies (`LibyanIban.php`), so a wrong number is said on the phone
/// before it is sent.
///
/// Arrange - Act - Assert throughout.
void main() {
  group('normalize', () {
    test('drops spaces, dashes and the invisible marks a copy carries', () {
      expect(
        LibyanIban.normalize('\u200fly83 0020-4800 0020\u00a01001 2036 1\u200e'),
        'LY83002048000020100120361',
      );
    });

    test('reads Arabic and Persian digits', () {
      expect(LibyanIban.normalize('LY٨٣۰۰٢٠'), 'LY830020');
    });
  });

  group('isValid', () {
    test('accepts a number whose check digits agree', () {
      expect(LibyanIban.isValid('LY83002048000020100120361'), isTrue);
      expect(LibyanIban.isValid('LY38021001000000123456789'), isTrue);
    });

    test('refuses one digit changed, two swapped, another country, and a short one', () {
      expect(LibyanIban.isValid('LY83002048000020100120362'), isFalse);
      expect(LibyanIban.isValid('LY83002048000020100120316'), isFalse);
      expect(LibyanIban.isValid('TN5910006035183598478831'), isFalse);
      expect(LibyanIban.isValid('LY8300204800002010012036'), isFalse);
      expect(LibyanIban.isValid(''), isFalse);
    });
  });

  group('mask', () {
    test('an IBAN keeps both ends', () {
      expect(LibyanIban.mask('LY83002048000020100120361'), 'LY83 •••• 0361');
    });

    test('a plain number keeps its end, and a short one less of it', () {
      expect(LibyanIban.mask('0012345678'), '•••• 5678');
      expect(LibyanIban.mask('1234567'), '•••• 67');
      expect(LibyanIban.mask('12345'), '••••');
    });

    test('a number the server already masked stays as it came', () {
      expect(LibyanIban.mask('LY83 •••• 0361'), 'LY83 •••• 0361');
      expect(LibyanIban.mask('•••• 5678'), '•••• 5678');
    });
  });

  test('grouped in fours for reading', () {
    expect(LibyanIban.grouped('LY83002048000020100120361'), 'LY83 0020 4800 0020 1001 2036 1');
    expect(LibyanIban.grouped('LY83 •••• 0361'), 'LY83 •••• 0361');
    expect(LibyanIban.grouped('0012345678'), '0012345678');
  });
}
