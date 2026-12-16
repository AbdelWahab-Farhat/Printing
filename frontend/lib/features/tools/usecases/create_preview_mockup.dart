import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/features/tools/models/new_preview_mockup.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository.dart';

/// Adds a preview mockup with its photo.
class CreatePreviewMockup {
  const CreatePreviewMockup(this._repository);

  final PreviewMockupRepository _repository;

  Future<Either<Failure, PreviewMockup>> call(NewPreviewMockup mockup, PickedFile image) =>
      _repository.create(mockup, image);
}
