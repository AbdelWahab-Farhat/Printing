import 'dart:ui';

import 'package:dayaa_client/features/tools/models/design_placement.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

/// **الشرط الذي تقوم عليه الأداة كلها: لا بكسل من التصميم يقع في الهامش.**
///
/// وهو ينكسر بصمت — تصميمٌ زحف سنتيمتراً داخل الطيّة يبدو سليماً على الشاشة، ويُكتشف على ألف
/// كيس مطبوع. فهذه أول الاختبارات وأكثرها تفصيلاً، والحساب كله هنا خالصٌ بلا ويدجت ولا قماشة.
///
/// Arrange - Act - Assert throughout.
void main() {
  /// المثال الذي ورد في المواصفة حرفياً: عرض ٣٥ سم، هامش ٢ سم من كل جانب، فتبقى ٣١.
  final bag = mockupFixture();

  /// الكيس مرسوماً على الشاشة، وما بداخله منطقة الطباعة.
  const bagRect = Rect.fromLTWH(0, 0, 350, 450);

  group('PreviewMockup', () {
    test('تطرح الهوامش من المقاس فتعطي منطقة الطباعة', () {
      // Assert — ٣٥ ‎−‎ ٢ ‎−‎ ٢ = ٣١، وهو الرقم الذي في المواصفة.
      expect(bag.printableWidth, 31);
      expect(bag.printableHeight, 41);
      expect(bag.isPrintable, isTrue);
    });

    test('كل نوعٍ في القائمة كيسٌ يُطبع عليه فعلاً', () {
      // Assert — margins larger than the product give a negative area that is neither drawn nor
      // clipped. Mockups now come from the server, so this guards the fixtures' own numbers and
      // also catches an inverted face inside the image, which would draw the frame in empty space.
      for (final type in [mockupFixture(), innerHandleFixture()]) {
        expect(type.isPrintable, isTrue, reason: type.name);
        expect(type.face.left, lessThan(type.face.right), reason: 'وجه ${type.name}');
        expect(type.face.top, lessThan(type.face.bottom), reason: 'وجه ${type.name}');
        expect(type.face.left, greaterThanOrEqualTo(0), reason: 'وجه ${type.name}');
        expect(type.face.bottom, lessThanOrEqualTo(1), reason: 'وجه ${type.name}');
      }
    });
  });

  group('منطقة الطباعة داخل الكيس المرسوم', () {
    test('تقتطع الهوامش بنفس نسبتها من الكيس الحقيقي', () {
      // Act
      final print = DesignPlacement.printAreaIn(bagRect, bag);

      // Assert — ٢ من ٣٥ = ٥.٧١٪، وعلى ٣٥٠ بكسل تساوي ٢٠.
      expect(print.left, closeTo(20, .001));
      expect(print.width, closeTo(310, .001));
      expect(print.top, closeTo(20, .001));
      expect(print.height, closeTo(410, .001));
    });

    test('هوامش غير متساوية تقتطع كلٌّ من جهتها', () {
      // Arrange — اليد المقطوعة تأكل خمسة سنتيمترات من الأعلى، والقصّة السفلية اثنين.
      final handled = innerHandleFixture();
      expect(handled.marginTop, 5);

      // Act — وجه الكيس مرسوماً بعشرة بكسلات للسنتيمتر.
      final print = DesignPlacement.printAreaIn(const Rect.fromLTWH(0, 0, 300, 400), handled);

      // Assert
      expect(print.top, closeTo(50, .001));
      expect(print.bottom, closeTo(380, .001));
    });
  });

  group('الوضع الابتدائي', () {
    test('يملأ منطقة الطباعة بلا قصٍّ ولا تشويه', () {
      // Arrange — تصميمٌ مربّع، ومنطقة طباعة أطول منها عرضاً.
      const design = Size(500, 500);
      final print = DesignPlacement.printAreaIn(bagRect, bag);

      // Act
      final rect = const DesignPlacement.initial().rectIn(print, design);

      // Assert — يدخل كاملاً، وبنسبته: لا يُمطّ ليملأ ما ليس على شكله.
      expect(rect.width, closeTo(rect.height, .001));
      expect(rect.width, lessThanOrEqualTo(print.width + .001));
      expect(rect.height, lessThanOrEqualTo(print.height + .001));
      expect(rect.center.dx, closeTo(print.center.dx, .001));
      expect(rect.center.dy, closeTo(print.center.dy, .001));
    });
  });

  group('القيد — لا شيء يدخل الهامش', () {
    /// أقصى ما يمكن أن تصل إليه حافةٌ من حواف التصميم بعد التقييد، عند [scale].
    Rect draggedTo(Offset target, {double scale = 1}) {
      const design = Size(500, 500);
      final print = DesignPlacement.printAreaIn(bagRect, bag);

      final placement = DesignPlacement(scale: scale, offset: target).clamped(print, design);

      return placement.rectIn(print, design);
    }

    test('السحب بعيداً لا يُخرج تصميماً أصغر من المنطقة عنها', () {
      // Arrange — تصميمٌ يدخل كاملاً، يُدفع إلى أقصى اليمين والأسفل بقوة.
      final print = DesignPlacement.printAreaIn(bagRect, bag);

      // Act
      final rect = draggedTo(const Offset(10, 10));

      // Assert — يقف عند الحافة ولا يتجاوزها.
      expect(rect.right, lessThanOrEqualTo(print.right + .001));
      expect(rect.bottom, lessThanOrEqualTo(print.bottom + .001));
      expect(rect.left, greaterThanOrEqualTo(print.left - .001));
      expect(rect.top, greaterThanOrEqualTo(print.top - .001));
    });

    test('والسحب في الاتجاه المضاد كذلك', () {
      // Arrange
      final print = DesignPlacement.printAreaIn(bagRect, bag);

      // Act
      final rect = draggedTo(const Offset(-10, -10));

      // Assert
      expect(rect.left, greaterThanOrEqualTo(print.left - .001));
      expect(rect.top, greaterThanOrEqualTo(print.top - .001));
    });

    test('تصميمٌ مكبَّر فوق المنطقة يبقى مغطّياً لها، فلا تظهر فجوة', () {
      // Arrange — ضِعف المقاس: أكبر من المنطقة في الاتجاهين.
      final print = DesignPlacement.printAreaIn(bagRect, bag);

      // Act — يُدفع إلى أقصى ما يستطيع.
      final rect = draggedTo(const Offset(10, 10), scale: 2);

      // Assert — الحافة اليمنى لا تدخل داخل المنطقة: الفجوة البيضاء بين التصميم والهامش هي
      // بالضبط ما لا يريد الزبون أن يراه في المعاينة.
      expect(rect.right, greaterThanOrEqualTo(print.right - .001));
      expect(rect.left, lessThanOrEqualTo(print.left + .001));
    });

    test('القيد لا يعتمد على مقاس الشاشة', () {
      // Arrange — نفس الوضع، مرسوماً على شاشتين مختلفتين.
      const design = Size(500, 500);
      const placement = DesignPlacement(scale: 1.4, offset: Offset(5, -5));

      final small = DesignPlacement.printAreaIn(const Rect.fromLTWH(0, 0, 350, 450), bag);
      final large = DesignPlacement.printAreaIn(const Rect.fromLTWH(0, 0, 700, 900), bag);

      // Act
      final onSmall = placement.clamped(small, design).rectIn(small, design);
      final onLarge = placement.clamped(large, design).rectIn(large, design);

      // Assert — نفس الموضع نسبةً إلى المنطقة، مهما كان حجم ما رُسم عليه: دوران الهاتف يجب
      // ألّا يحرّك التصميم على الكيس.
      expect(
        (onSmall.left - small.left) / small.width,
        closeTo((onLarge.left - large.left) / large.width, .0001),
      );
    });

    test('التكبير محصورٌ بين حدّين', () {
      // Act
      final tiny = const DesignPlacement.initial().scaledBy(.001);
      final huge = const DesignPlacement.initial().scaledBy(1000);

      // Assert — تصميمٌ بحجم النملة وتصميمٌ لا يظهر منه إلا بكسل، كلاهما ليس معاينة.
      expect(tiny.scale, DesignPlacement.minScale);
      expect(huge.scale, DesignPlacement.maxScale);
    });
  });

  group('size in centimetres', () {
    // A wide design on the 31 x 41 cm print area: width is the limiting side.
    const design = Size(1000, 500);

    test('widthCm and heightCm at scale 1 fit the area', () {
      expect(const DesignPlacement.initial().widthCm(design, bag), closeTo(31, .0001));
      expect(const DesignPlacement.initial().heightCm(design, bag), closeTo(15.5, .0001));
    });

    test('widthCm follows the scale', () {
      expect(
        const DesignPlacement(scale: .5, offset: Offset.zero).widthCm(design, bag),
        closeTo(15.5, .0001),
      );
    });

    test('scaleForWidthCm is the inverse of widthCm', () {
      expect(DesignPlacement.scaleForWidthCm(15.5, design, bag), closeTo(.5, .0001));
    });

    test('scaleForWidthCm clamps', () {
      expect(DesignPlacement.scaleForWidthCm(0, design, bag), DesignPlacement.minScale);
      expect(DesignPlacement.scaleForWidthCm(-3, design, bag), DesignPlacement.minScale);
      expect(DesignPlacement.scaleForWidthCm(double.nan, design, bag), DesignPlacement.minScale);
      expect(
        DesignPlacement.scaleForWidthCm(double.infinity, design, bag),
        DesignPlacement.minScale,
      );
      expect(DesignPlacement.scaleForWidthCm(999, design, bag), DesignPlacement.maxScale);
    });

    test('fillScale covers the area on the short side', () {
      expect(DesignPlacement.fillScale(design, bag), closeTo((41 / 500) / (31 / 1000), .0001));
    });

    test('fillScale is capped at the maximum scale', () {
      expect(DesignPlacement.fillScale(const Size(100000, 10), bag), DesignPlacement.maxScale);
    });

    test('slider mapping is logarithmic and invertible', () {
      expect(DesignPlacement.sliderOf(DesignPlacement.minScale), closeTo(0, 1e-9));
      expect(DesignPlacement.sliderOf(DesignPlacement.maxScale), closeTo(1, 1e-9));
      expect(DesignPlacement.sliderOf(DesignPlacement.scaleOfSlider(.37)), closeTo(.37, 1e-9));
    });

    test('withScale clamps and centered drops the offset', () {
      const placed = DesignPlacement(scale: 1, offset: Offset(.1, .2));

      expect(placed.withScale(100).scale, DesignPlacement.maxScale);
      expect(placed.withScale(.01).scale, DesignPlacement.minScale);
      expect(placed.centered().offset, Offset.zero);
      expect(placed.centered().scale, 1);
    });

    test('clampedFor keeps the design inside the print area', () {
      const placed = DesignPlacement(scale: 1, offset: Offset(5, 5));
      final clamped = placed.clampedFor(bag, design);

      // 1000 x 500 fills the width, so no horizontal slack; vertical slack is (41 - 15.5) / 2.
      expect(clamped.offset.dx, closeTo(0, 1e-9));
      expect(clamped.offset.dy, closeTo((41 - 15.5) / 2 / 41, 1e-9));
    });

    test('drawnSizeIn is public and matches rectIn', () {
      const area = Rect.fromLTWH(0, 0, 310, 410);
      const placed = DesignPlacement.initial();

      expect(placed.drawnSizeIn(area, design), placed.rectIn(area, design).size);
    });
  });
}
