import 'package:dayaa_client/features/wallet/models/wallet_debt.dart';
import 'package:flutter_test/flutter_test.dart';

/// A wallet below zero reads «عليك» with a positive figure — CUSTOMER-WALLET §٩.
///
/// Arrange - Act - Assert throughout.
void main() {
  test('a wallet holding money reads as its amount', () {
    // Arrange
    const balance = '1250.00';

    // Act
    final shown = balance.asWalletBalance;

    // Assert
    expect(balance.isWalletDebt, isFalse);
    expect(shown, '1,250 د.ل');
  });

  test('a wallet below zero reads as what the customer owes, with no minus sign', () {
    // Arrange
    const balance = '-1250.50';

    // Act
    final shown = balance.asWalletBalance;

    // Assert
    expect(balance.isWalletDebt, isTrue);
    expect(balance.walletDebt, '1250.50');
    expect(shown, 'عليك 1,250.50 د.ل');
  });

  test('an empty wallet is not a debt', () {
    // Arrange
    const balance = '0.00';

    // Act
    final shown = balance.asWalletBalance;

    // Assert
    expect(balance.isWalletDebt, isFalse);
    expect(shown, '0 د.ل');
  });
}
