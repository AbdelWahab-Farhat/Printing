import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';

/// «البيع الفوري» prices and «تم الاطلاع على السعر الجديد» (INSTANT-PRICES-HANDOVER.md §4.5–§4.6).
abstract interface class InstantPriceRepository {
  /// The prices now, compared with what this employee last saw. Saved on the phone when it
  /// arrives, for [lastSaved].
  ///
  /// [branchId] names whose stock «متوفر» is read from; the employee's first branch otherwise.
  Future<Either<Failure, InstantPriceBoard>> board({int? branchId});

  /// The last board this phone was given, or null — what is shown, marked as possibly out of
  /// date, while the server cannot be reached.
  InstantPriceBoard? lastSaved();

  /// Records that the employee read [productId]'s prices at [revisionId]. A 409 means they
  /// changed again since: fetch the board again.
  Future<Either<Failure, InstantPriceAcknowledgement>> acknowledge({
    required int productId,
    required int revisionId,
  });

  /// Who has read [productId]'s latest price change — the product page.
  Future<Either<Failure, InstantPriceReadership>> readers(int productId);
}
