import 'package:dartz/dartz.dart';
import 'package:dayaa_client/core/error/failure.dart';
import 'package:dayaa_client/features/tools/models/preview_mockup.dart';

/// What the app can ask about the design preview's products, stated without saying how.
abstract interface class PreviewMockupRepository {
  /// The active mockups, in the order staff arranged them.
  Future<Either<Failure, List<PreviewMockup>>> active();
}
