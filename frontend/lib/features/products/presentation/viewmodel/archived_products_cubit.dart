import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/pagination/paged_cubit.dart';
import 'package:dayaa/features/products/models/product.dart';
import 'package:dayaa/features/products/usecases/archive_product.dart';

/// «أرشيف المنتجات» — the archived products, and the one thing to do with them: bring one back.
///
/// The debounce, the paging and the out-of-order guard come from [PagedCubit], as for every list
/// in the app. [belongs] keeps archived products only, so a restored one leaves the list through
/// [replace] with no request.
class ArchivedProductsCubit extends PagedCubit<Product> {
  ArchivedProductsCubit({
    required GetArchivedProducts getArchivedProducts,
    required RestoreProduct restoreProduct,
  }) : _getArchivedProducts = getArchivedProducts,
       _restoreProduct = restoreProduct;

  final GetArchivedProducts _getArchivedProducts;
  final RestoreProduct _restoreProduct;

  /// The ids being restored right now, so a second tap on the same card sends nothing.
  final Set<int> _restoring = <int>{};

  @override
  Object identityOf(Product item) => item.id;

  @override
  bool belongs(Product item) => item.isArchived;

  @override
  Future<Either<Failure, Paginated<Product>>> fetchPage({String? search, required int page}) =>
      _getArchivedProducts(search: search, page: page);

  /// Brings [product] back into the catalogue, and takes it off this list.
  ///
  /// Answers with the failure rather than parking it in the state: the list stays as it was,
  /// and the screen says the server's sentence where the user is looking.
  Future<Failure?> restore(Product product) async {
    if (!_restoring.add(product.id)) return null;

    final result = await _restoreProduct(product.id);
    _restoring.remove(product.id);

    if (isClosed) return null;

    return result.fold((failure) => failure, (restored) {
      replace(restored);

      return null;
    });
  }
}
