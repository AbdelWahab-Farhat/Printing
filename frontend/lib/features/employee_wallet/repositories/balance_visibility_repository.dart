/// Whether the signed-in employee chose to see their balance on the home card.
///
/// **Per employee, not per phone**: staff share devices, and one person's choice must not reveal
/// the next person's balance.
abstract interface class BalanceVisibilityRepository {
  /// Hidden until they ask, and hidden when nobody is signed in.
  bool get isShown;

  Future<void> setShown({required bool isShown});
}
