import 'package:dayaa/features/employee_wallet/repositories/balance_visibility_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BalanceVisibilityRepositoryImpl implements BalanceVisibilityRepository {
  const BalanceVisibilityRepositoryImpl(this._prefs, this._userId);

  final SharedPreferences _prefs;

  /// The signed-in employee, asked for each time: the session changes under a living app.
  final int? Function() _userId;

  static String keyFor(int userId) => 'employee_wallet.balance_shown.$userId';

  @override
  bool get isShown => switch (_userId()) {
    final id? => _prefs.getBool(keyFor(id)) ?? false,
    null => false,
  };

  @override
  Future<void> setShown({required bool isShown}) async {
    if (_userId() case final id?) await _prefs.setBool(keyFor(id), isShown);
  }
}
