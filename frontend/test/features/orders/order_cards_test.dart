import 'package:dayaa/features/orders/models/order_cards.dart';
import 'package:dayaa/features/products/models/product.dart';
import 'package:dayaa/features/products/models/product_category.dart';
import 'package:dayaa/features/products/models/production_mode.dart';
import 'package:flutter_test/flutter_test.dart';

/// Which order card a product line goes into, and which cards it may be moved to.
///
/// Arrange - Act - Assert throughout.
void main() {
  Product under(ProductionMode? mode) => Product(
    id: 1,
    code: 'P1',
    slug: 'p-1',
    name: 'منتج',
    pricingUnit: 'piece',
    pricingUnitLabel: 'قطعة',
    pricingMode: 'tiered',
    pricingModeLabel: 'حسب الكمية',
    minOrderQuantity: '1.000',
    productCategory: mode == null
        ? null
        : ProductCategory(id: 9, name: 'تصنيف', productionMode: mode),
  );

  group('benchOf', () {
    test('an in-house product is ours', () {
      expect(benchOf(under(ProductionMode.inHouse)), Bench.ours);
    });

    test('a no-production product is ours', () {
      expect(benchOf(under(ProductionMode.none)), Bench.ours);
    });

    test('an outsourced product is outside', () {
      expect(benchOf(under(ProductionMode.outsourced)), Bench.outside);
    });

    test('a product without a category is ours', () {
      expect(benchOf(under(null)), Bench.ours);
    });
  });

  group('placeLine', () {
    test('an empty active card takes the line', () {
      expect(placeLine(cards: [null], active: 0, line: Bench.ours), 0);
    });

    test('a line of the other bench opens a new card when none fits', () {
      expect(placeLine(cards: [Bench.ours], active: 0, line: Bench.outside), 1);
    });

    test('a line of the other bench goes to the first card that fits', () {
      expect(placeLine(cards: [Bench.ours, Bench.outside], active: 0, line: Bench.outside), 1);
      expect(placeLine(cards: [Bench.outside, Bench.ours], active: 0, line: Bench.ours), 1);
    });

    test('the active card is kept when it fits', () {
      expect(placeLine(cards: [Bench.ours, Bench.outside], active: 1, line: Bench.outside), 1);
    });
  });

  group('moveTargets', () {
    test('lists every other card of the same bench or empty', () {
      expect(
        moveTargets(
          cards: [Bench.ours, Bench.outside, Bench.outside, null],
          from: 1,
          line: Bench.outside,
        ),
        [2, 3],
      );
    });

    test('has none when there is no other card', () {
      expect(moveTargets(cards: [Bench.ours], from: 0, line: Bench.ours), isEmpty);
    });
  });
}
