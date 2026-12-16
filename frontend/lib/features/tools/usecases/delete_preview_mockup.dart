import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository.dart';

/// Removes a preview mockup.
class DeletePreviewMockup {
  const DeletePreviewMockup(this._repository);

  final PreviewMockupRepository _repository;

  Future<Either<Failure, String>> call(int id) => _repository.delete(id);
}
