import 'package:dartz/dartz.dart';
import 'package:dayaa_client/core/error/failure.dart';
import 'package:dayaa_client/core/network/api_endpoints.dart';
import 'package:dayaa_client/core/network/safe_request.dart';
import 'package:dayaa_client/features/tools/models/preview_mockup.dart';
import 'package:dayaa_client/features/tools/repositories/preview_mockup_repository.dart';
import 'package:dio/dio.dart';

/// Fulfils [PreviewMockupRepository] over HTTP.
class PreviewMockupRepositoryImpl implements PreviewMockupRepository {
  const PreviewMockupRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Either<Failure, List<PreviewMockup>>> active() {
    return safeRequest<List<PreviewMockup>>(
      () => _dio.get(PreviewMockupEndpoints.index),
      parse: (data) => (data as List)
          .whereType<Map<String, dynamic>>()
          .map(PreviewMockup.fromJson)
          .toList(growable: false),
    );
  }
}
