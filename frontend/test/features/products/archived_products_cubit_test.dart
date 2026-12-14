import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/features/products/models/product.dart';
import 'package:dayaa/features/products/presentation/viewmodel/archived_products_cubit.dart';
import 'package:dayaa/features/products/presentation/viewmodel/products_cubit.dart';
import 'package:dayaa/features/products/repositories/product_repository.dart';
import 'package:dayaa/features/products/usecases/archive_product.dart';
import 'package:dayaa/features/products/usecases/get_products.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// «أرشيف المنتجات», and how an archived product leaves the catalogue. The repository is faked.
///
/// Arrange - Act - Assert throughout.
class _MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late _MockProductRepository repository;

  final archivedAt = DateTime.utc(2026, 11, 30);

  Product product(int id, {DateTime? archived}) => Product(
    id: id,
    code: 'P$id',
    slug: 'product-$id',
    name: 'منتج $id',
    pricingUnit: 'piece',
    pricingUnitLabel: 'قطعة',
    pricingMode: 'tiered',
    pricingModeLabel: 'أسعار مدرجة',
    minOrderQuantity: '100.000',
    archivedAt: archived,
  );

  Paginated<Product> page(List<Product> items) => Paginated(
    items: items,
    meta: PageMeta(currentPage: 1, perPage: 20, lastPage: 1, total: items.length),
  );

  List<Product> itemsOf(PagedState<Product> state) => switch (state) {
    PagedLoaded(:final page) => page.items,
    _ => const <Product>[],
  };

  setUp(() {
    repository = _MockProductRepository();
  });

  ArchivedProductsCubit archiveCubit() => ArchivedProductsCubit(
    getArchivedProducts: GetArchivedProducts(repository),
    restoreProduct: RestoreProduct(repository),
  );

  test('restoring takes the product off the archive without a reload', () async {
    // Arrange
    when(
      () => repository.archivedProducts(
        search: any(named: 'search'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async =>
          Right(page([product(1, archived: archivedAt), product(2, archived: archivedAt)])),
    );
    when(() => repository.restore(1)).thenAnswer((_) async => Right(product(1)));
    final cubit = archiveCubit();
    await cubit.load();

    // Act
    final failure = await cubit.restore(product(1, archived: archivedAt));

    // Assert
    expect(failure, isNull);
    expect(itemsOf(cubit.state).map((p) => p.id), [2]);
    verify(
      () => repository.archivedProducts(
        search: any(named: 'search'),
        page: any(named: 'page'),
      ),
    ).called(1);
    await cubit.close();
  });

  test('a refused restore leaves the archive as it was', () async {
    // Arrange
    const refusal = Failure.server(message: 'تعذّرت الاستعادة');
    when(
      () => repository.archivedProducts(
        search: any(named: 'search'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) async => Right(page([product(1, archived: archivedAt)])));
    when(() => repository.restore(1)).thenAnswer((_) async => const Left(refusal));
    final cubit = archiveCubit();
    await cubit.load();

    // Act
    final failure = await cubit.restore(product(1, archived: archivedAt));

    // Assert
    expect(failure, refusal);
    expect(itemsOf(cubit.state).map((p) => p.id), [1]);
    await cubit.close();
  });

  test('a product handed back archived leaves the catalogue', () async {
    // Arrange
    when(
      () => repository.products(
        search: any(named: 'search'),
        productCategoryId: any(named: 'productCategoryId'),
        pricingUnit: any(named: 'pricingUnit'),
        isActive: any(named: 'isActive'),
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
      ),
    ).thenAnswer((_) async => Right(page([product(1), product(2)])));
    final cubit = ProductsCubit(getProducts: GetProducts(repository));
    await cubit.load();

    // Act — what the detail screen hands back after «حذف المنتج».
    cubit.replace(product(1, archived: archivedAt));

    // Assert
    expect(itemsOf(cubit.state).map((p) => p.id), [2]);
    await cubit.close();
  });
}
