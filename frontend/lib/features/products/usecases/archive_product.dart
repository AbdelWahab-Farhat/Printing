/// Moving a product to «أرشيف المنتجات», reading the archive, and taking a product back out.
///
/// Three classes in one file because they are one decision read from its ends — the same
/// arrangement `archive_order.dart` uses. See Docs/products/PRODUCT-ARCHIVE.md.
library;

import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/products/models/product.dart';
import 'package:dayaa/features/products/repositories/product_repository.dart';

/// Archives a product: it leaves the catalogue and every picker, and keeps its sizes, prices
/// and photos for a restore.
///
/// **Only for a product that should never have been entered** — a duplicate, a typo. The server
/// refuses one that any order, shortage, deal, billboard or cost rate points at, and says so by
/// name; that sentence is shown as sent. Deactivating is how a sold product is retired.
class ArchiveProduct {
  const ArchiveProduct(this._repository);

  final ProductRepository _repository;

  Future<Either<Failure, Product>> call(int productId) => _repository.archive(productId);
}

/// Puts an archived product back in the catalogue, exactly as it left — active or not.
class RestoreProduct {
  const RestoreProduct(this._repository);

  final ProductRepository _repository;

  Future<Either<Failure, Product>> call(int productId) => _repository.restore(productId);
}

/// One page of «أرشيف المنتجات».
class GetArchivedProducts {
  const GetArchivedProducts(this._repository);

  final ProductRepository _repository;

  Future<Either<Failure, Paginated<Product>>> call({String? search, int page = 1}) =>
      // Trimmed for the reason `GetProducts` trims: a trailing space from a paste is a search
      // that silently finds nothing.
      _repository.archivedProducts(search: search?.trim(), page: page);
}
