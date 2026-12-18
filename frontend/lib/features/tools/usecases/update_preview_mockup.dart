import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/tools/models/new_preview_mockup.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository.dart';

/// Changes some fields of a preview mockup.
class UpdatePreviewMockup {
  const UpdatePreviewMockup(this._repository);

  final PreviewMockupRepository _repository;

  Future<Either<Failure, PreviewMockup>> call(int id, NewPreviewMockup changes) =>
      _repository.update(id, changes);
}
