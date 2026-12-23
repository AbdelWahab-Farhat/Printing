import 'package:dayaa/features/order_bundles/models/order_bundle.dart';

/// What the bundle page leaves for the list that opened it, so its tags follow without a request.
///
/// A class rather than a bare bundle: the list has to tell «deleted» ([bundle] is null) from «the
/// page was left before it had anything to say», which is no [BundleHandBack] at all.
class BundleHandBack {
  const BundleHandBack(this.bundle, {this.stale = false});

  /// The bundle as the page last showed it, orders included; null once it was deleted.
  final OrderBundle? bundle;

  /// Whether the server may already hold something newer than [bundle]: the page was left with a
  /// move or a re-read still unanswered. The list then has to ask for itself.
  final bool stale;
}
