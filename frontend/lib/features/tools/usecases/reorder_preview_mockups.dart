import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository.dart';

/// Saves the order of the preview mockups: every id, in its new position.
class ReorderPreviewMockups {
  const ReorderPreviewMockups(this._repository);

  final PreviewMockupRepository _repository;

  Future<Either<Failure, String>> call(List<int> ids) => _repository.reorder(ids);
}
