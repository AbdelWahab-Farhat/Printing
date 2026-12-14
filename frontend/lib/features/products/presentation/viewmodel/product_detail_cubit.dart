import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/products/models/product.dart';
import 'package:dayaa/features/products/usecases/archive_product.dart';
import 'package:dayaa/features/products/usecases/get_product.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_detail_cubit.freezed.dart';
part 'product_detail_state.dart';

/// One product, everything about it.
///
/// Parameterised by the product, like every other screen that is *about* one record: the id is a
/// construction argument rather than something the Cubit is told afterwards and might be asked
/// for twice with two different answers.
///
/// **Read-only, and it became so on purpose.** It used to carry one write — declaring what the
/// warehouse counted this product in — and that endpoint no longer exists: a pile is not one
/// product's, so «كيس شحن سادة 25*35» and «كيس شحن مطبوع 25*35» cannot be allowed to disagree
/// about how the heap they share is counted. The unit moved onto the «صنف مخزني», and so did its
/// control: `PATCH /stock-items/{id}/unit`, on the stock-item screen, where the thing being
/// counted is what is on the screen. Stopping a product and editing its prices go through the
/// form.
///
/// **One write is back: archiving** — see [archive].
class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit({
    required int productId,
    required GetProduct getProduct,
    required ArchiveProduct archiveProduct,
  }) : _productId = productId,
       _getProduct = getProduct,
       _archiveProduct = archiveProduct,
       super(const ProductDetailState.loading());

  final int _productId;
  final GetProduct _getProduct;
  final ArchiveProduct _archiveProduct;

  /// Set while an archive call is in flight, so a second tap sends nothing.
  bool _archiving = false;

  /// Moves the product to «أرشيف المنتجات».
  ///
  /// On success the state carries the product as the server returned it — stamped with
  /// `archived_at` — so the screen hands that row back and the catalogue behind drops it; the
  /// screen then closes, because an archived product has no page of its own.
  ///
  /// **Answers with the failure rather than parking it in the state.** The refusal that matters
  /// — «لارتباطه بـ: طلبيات…» — is the server's sentence, names what holds the product back and
  /// says to deactivate it instead; the product on screen stays exactly as it was.
  Future<Failure?> archive() async {
    if (_archiving || state.product == null) return null;

    _archiving = true;
    final result = await _archiveProduct(_productId);
    _archiving = false;

    if (isClosed) return null;

    return result.fold((failure) => failure, (archived) {
      emit(ProductDetailState.loaded(archived));

      return null;
    });
  }

  Future<void> load() async {
    // Only from nothing: pulling to refresh a product somebody is reading must not blank it to
    // a spinner and lose their place in a long price list.
    if (state.product == null) emit(const ProductDetailState.loading());

    final result = await _getProduct(_productId);

    // The screen may have been popped while the request was in flight, and emitting into a
    // closed Cubit throws.
    if (isClosed) return;

    emit(result.fold((f) => ProductDetailState.failure(f), (p) => ProductDetailState.loaded(p)));
  }

  /// Takes a reading the caller already has — the form's saved copy, straight from the server.
  ///
  /// The alternative was [load], which is a request for something this screen was just handed:
  /// the form posts the product and the server answers with the whole record, prices and all.
  /// A pull still re-reads, and so does the retry on the failure view.
  void show(Product product) {
    if (isClosed) return;

    emit(ProductDetailState.loaded(product));
  }
}
