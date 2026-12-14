import 'package:dayaa_client/core/utils/fixed_point.dart';

/// A wallet below zero: the customer owes the shop — CUSTOMER-WALLET §٩. Staff with
/// `customers.wallet.below_zero` can charge a wallet past its balance.
///
/// **The app never shows the minus sign.** It says «عليك» with the positive figure: «-50» reads
/// as a glitch to a customer, and inside Arabic text the bidi algorithm moves the sign to the
/// wrong side.
extension WalletDebt on String {
  /// The balance is below zero.
  bool get isWalletDebt => startsWith('-');

  /// What is owed, positive: `'-50.00'` → `'50.00'`. Only meaningful when [isWalletDebt].
  String get walletDebt => isWalletDebt ? substring(1) : this;

  /// The balance as the customer reads it: «50 د.ل», or «عليك 50 د.ل» when the wallet owes.
  String get asWalletBalance => isWalletDebt ? 'عليك ${walletDebt.asMoney} د.ل' : '$asMoney د.ل';
}
