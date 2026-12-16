import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/features/tools/models/new_preview_mockup.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';

/// What the app can ask about the design preview's products, stated without saying how.
abstract interface class PreviewMockupRepository {
  /// The active mockups, in the order staff arranged them.
  Future<Either<Failure, List<PreviewMockup>>> active();

  /// Every mockup, switched-off ones included, for the manage screen.
  Future<Either<Failure, List<PreviewMockup>>> all();

  /// Adds a mockup with its photo (multipart). The server puts it last.
  Future<Either<Failure, PreviewMockup>> create(NewPreviewMockup mockup, PickedFile image);

  /// Changes some fields of a mockup; only the non-null ones are sent.
  Future<Either<Failure, PreviewMockup>> update(int id, NewPreviewMockup changes);

  /// Replaces a mockup's photo.
  Future<Either<Failure, PreviewMockup>> replaceImage(int id, PickedFile image);

  /// Removes a mockup. Answers the server's message.
  Future<Either<Failure, String>> delete(int id);

  /// Saves the order: every id, in its new position. Answers the server's message.
  Future<Either<Failure, String>> reorder(List<int> ids);
}
