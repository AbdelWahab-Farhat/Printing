import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository.dart';

/// Replaces a preview mockup's photo.
class ReplacePreviewMockupImage {
  const ReplacePreviewMockupImage(this._repository);

  final PreviewMockupRepository _repository;

  Future<Either<Failure, PreviewMockup>> call(int id, PickedFile image) =>
      _repository.replaceImage(id, image);
}
