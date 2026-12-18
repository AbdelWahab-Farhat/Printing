import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository.dart';

/// The active preview mockups, ordered.
class GetPreviewMockups {
  const GetPreviewMockups(this._repository);

  final PreviewMockupRepository _repository;

  Future<Either<Failure, List<PreviewMockup>>> call() => _repository.active();
}
