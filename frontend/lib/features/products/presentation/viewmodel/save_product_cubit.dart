import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/features/products/models/product.dart';
import 'package:dayaa/features/products/usecases/save_product.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'save_product_cubit.freezed.dart';
part 'save_product_state.dart';

/// The ViewModel behind the product form — adding one, and correcting one.
///
/// It talks to a use case, never to a repository or to Dio, and it holds no `BuildContext`.
/// It also holds **no draft**: the form owns its controllers, because those are widget-lifecycle
/// resources that must be disposed, and a Cubit is not a disposal mechanism.
class SaveProductCubit extends Cubit<SaveProductState> {
  SaveProductCubit({required SaveProduct saveProduct})
    : _saveProduct = saveProduct,
      super(const SaveProductState.initial());

  final SaveProduct _saveProduct;

  /// Sends the form.
  ///
  /// **A [Failure.network] here is not safe to retry blindly, and that changed on purpose.**
  ///
  /// This screen used to collect the slug, which is unique in the database, so a request that
  /// reached the server before the connection dropped came back as a 422 on the retry rather
  /// than a second product. Now the server generates the slug — nobody should have to invent a
  /// unique Latin string for أكياس الشحن — and with it went the accidental duplicate guard: a
  /// product has no other natural key, so two POSTs are two products.
  ///
  /// The screen still offers «أعد المحاولة», because the alternative — refusing to retry a
  /// request that probably never arrived — is worse far more often. What it costs when it does
  /// duplicate is one product to deactivate, which is visible in the catalogue immediately.
  Future<void> submit({
    /// Null adds; anything else corrects that product.
    int? id,
    required String name,
    String? description,
    List<String> features = const [],
    required int productCategoryId,

    /// «المادة» this product is cut from — the one choice that files every size of it onto a
    /// shelf. Null omits the key, which on an edit leaves the current material alone: the server
    /// offers no way to clear it. See `NewProduct.stockItemGroupId`.
    int? stockItemGroupId,
    required String pricingUnit,
    required String pricingMode,
    required String minOrderQuantity,
    List<DraftVariant> variants = const [],

    /// The photo. Required when adding — the server refuses a product without one — and ignored
    /// when correcting, because that product already has its picture.
    PickedFile? image,

    /// «متاح للبيع الفوري». Null leaves it as it is.
    bool? isInstantSale,

    /// «المنتج نشط». Null leaves it as it is.
    bool? isActive,
  }) async {
    // Ignored rather than queued: a second tap while the first is in flight is a second POST,
    // and with the slug generated server-side that is now a second *product* rather than a 422.
    if (state.isSubmitting) return;

    emit(const SaveProductState.submitting());

    final result = await _saveProduct(
      id: id,
      name: name,
      description: description,
      features: features,
      productCategoryId: productCategoryId,
      stockItemGroupId: stockItemGroupId,
      pricingUnit: pricingUnit,
      pricingMode: pricingMode,
      minOrderQuantity: minOrderQuantity,
      variants: variants,
      image: image,
      isInstantSale: isInstantSale,
      isActive: isActive,
    );

    // The screen may have been popped while the request was in flight, and emitting into a
    // closed Cubit throws.
    if (isClosed) return;

    emit(
      result.fold(
        (f) => SaveProductState.failure(f),
        (p) => SaveProductState.success(p),
      ),
    );
  }

  /// Clears a previous failure so an error under a field disappears as the user corrects it,
  /// rather than lingering until the next submit.
  void clearFailure() {
    if (state is SaveProductFailure) emit(const SaveProductState.initial());
  }
}
