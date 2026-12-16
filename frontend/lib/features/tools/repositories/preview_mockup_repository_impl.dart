import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/local_files.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/core/network/api_endpoints.dart';
import 'package:dayaa/core/network/safe_request.dart';
import 'package:dayaa/features/tools/models/new_preview_mockup.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository.dart';
import 'package:dio/dio.dart';

/// Fulfils [PreviewMockupRepository] over HTTP.
class PreviewMockupRepositoryImpl implements PreviewMockupRepository {
  const PreviewMockupRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Either<Failure, List<PreviewMockup>>> active() => _list(PreviewMockupEndpoints.index);

  @override
  Future<Either<Failure, List<PreviewMockup>>> all() => _list(PreviewMockupEndpoints.all);

  Future<Either<Failure, List<PreviewMockup>>> _list(String path) {
    return safeRequest<List<PreviewMockup>>(
      () => _dio.get(path),
      parse: (data) => (data as List)
          .whereType<Map<String, dynamic>>()
          .map(PreviewMockup.fromJson)
          .toList(growable: false),
    );
  }

  @override
  Future<Either<Failure, PreviewMockup>> create(NewPreviewMockup mockup, PickedFile image) {
    return safeRequest<PreviewMockup>(
      // Multipart: the server requires the photo together with the fields.
      () async => _dio.post(
        PreviewMockupEndpoints.index,
        data: FormData.fromMap(<String, dynamic>{
          ...mockup.toJson(),
          'image': await LocalFiles.multipart(image.path, filename: image.name),
        }),
      ),
      parse: _one,
    );
  }

  @override
  Future<Either<Failure, PreviewMockup>> update(int id, NewPreviewMockup changes) {
    return safeRequest<PreviewMockup>(
      () => _dio.patch(PreviewMockupEndpoints.one(id), data: changes.toJson()),
      parse: _one,
    );
  }

  @override
  Future<Either<Failure, PreviewMockup>> replaceImage(int id, PickedFile image) {
    return safeRequest<PreviewMockup>(
      () async => _dio.post(
        PreviewMockupEndpoints.image(id),
        data: FormData.fromMap(<String, dynamic>{
          'image': await LocalFiles.multipart(image.path, filename: image.name),
        }),
      ),
      parse: _one,
    );
  }

  @override
  Future<Either<Failure, String>> delete(int id) {
    return safeCommand(() => _dio.delete(PreviewMockupEndpoints.one(id)));
  }

  @override
  Future<Either<Failure, String>> reorder(List<int> ids) {
    return safeCommand(
      () => _dio.patch(PreviewMockupEndpoints.order, data: <String, dynamic>{'ids': ids}),
    );
  }

  static PreviewMockup _one(Object? data) => PreviewMockup.fromJson(data! as Map<String, dynamic>);
}
