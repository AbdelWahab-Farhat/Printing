import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/api_endpoints.dart';
import 'package:dayaa/core/network/safe_request.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/repositories/instant_price_repository.dart';
import 'package:dayaa/features/instant_prices/repositories/instant_price_store.dart';
import 'package:dio/dio.dart';

class InstantPriceRepositoryImpl implements InstantPriceRepository {
  const InstantPriceRepositoryImpl(this._dio, this._store, this._userId);

  final Dio _dio;
  final InstantPriceStore _store;

  /// Who is signed in — the saved copy is theirs alone.
  final int? Function() _userId;

  @override
  Future<Either<Failure, InstantPriceBoard>> board({int? branchId}) async {
    final result = await safeMetaRequest<InstantPriceBoard>(
      () => _dio.get(InstantPriceEndpoints.board, queryParameters: {'branch_id': ?branchId}),
      parse: (data, meta) => InstantPriceBoard(
        products: [
          for (final row in data as List<dynamic>)
            InstantPriceProduct.fromJson(row as Map<String, dynamic>),
        ],
        branch: _place(meta['branch']),
        warehouse: _place(meta['warehouse']),
      ),
    );

    final userId = _userId();
    if (userId != null) {
      final board = result.toOption().toNullable();
      if (board != null) await _store.write(userId, board);
    }

    return result;
  }

  @override
  InstantPriceBoard? lastSaved() {
    final userId = _userId();

    return userId == null ? null : _store.read(userId);
  }

  @override
  Future<Either<Failure, InstantPriceAcknowledgement>> acknowledge({
    required int productId,
    required int revisionId,
  }) {
    return safeRequest<InstantPriceAcknowledgement>(
      () => _dio.post(
        InstantPriceEndpoints.acknowledge(productId),
        data: <String, dynamic>{'revision_id': revisionId},
      ),
      parse: (data) => InstantPriceAcknowledgement.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, InstantPriceReadership>> readers(int productId) {
    return safeRequest<InstantPriceReadership>(
      () => _dio.get(InstantPriceEndpoints.readers(productId)),
      parse: (data) => InstantPriceReadership.fromJson(data as Map<String, dynamic>),
    );
  }

  static NamedRef? _place(Object? json) =>
      json is Map<String, dynamic> ? NamedRef.fromJson(json) : null;
}
