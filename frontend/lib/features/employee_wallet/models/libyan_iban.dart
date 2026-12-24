import 'package:dayaa/core/utils/validators.dart';

/// A Libyan IBAN: `LY`, two check digits, then 21 digits — the twin of the server's
/// `LibyanIban.php`, so a wrong number is said on the phone before it is sent.
abstract final class LibyanIban {
  static const String _dots = '••••';

  /// Every kind of space, the dash, and the control and direction marks a copied number carries.
  static final RegExp _noise = RegExp(r'[\p{Z}\p{C}\-]+', unicode: true);

  static final RegExp _shape = RegExp(r'^LY\d{23}$');

  /// What somebody typed or pasted, as the bank writes it: no spaces, Latin digits, upper case.
  static String normalize(String written) =>
      Validators.toWesternDigits(written).replaceAll(_noise, '').toUpperCase();

  /// Expects what [normalize] returns.
  static bool isValid(String iban) {
    if (!_shape.hasMatch(iban)) return false;

    // ISO 13616: the first four move to the end, letters become numbers (L = 21, Y = 34), and
    // the whole is 1 modulo 97. Digit by digit, because the number does not fit an int.
    final digits = '${iban.substring(4)}2134${iban.substring(2, 4)}';
    var remainder = 0;

    for (final digit in digits.codeUnits) {
      remainder = (remainder * 10 + digit - 0x30) % 97;
    }

    return remainder == 1;
  }

  /// Enough to recognise an account: «LY83 •••• 0361», or «•••• 5678» for a plain number.
  ///
  /// A number the server already masked for this reader stays as it came.
  static String mask(String number) {
    if (number.contains(_dots)) return number;
    if (number.length < 6) return _dots;

    final end = number.substring(number.length - (number.length < 9 ? 2 : 4));

    return isValid(number) ? '${number.substring(0, 4)} $_dots $end' : '$_dots $end';
  }

  /// In fours, the way a bank card prints it. Anything that is not an IBAN stays as it is.
  static String grouped(String number) {
    if (!isValid(number)) return number;

    return [
      for (var at = 0; at < number.length; at += 4)
        number.substring(at, at + 4 > number.length ? number.length : at + 4),
    ].join(' ');
  }
}
