/// How a design file is read as "printed" when it is recolored in one ink.
enum InkMode {
  /// Dark pixels take the ink; white is no ink and grays fall in between. Right for a logo on a
  /// white background (JPG) and a dark logo on transparency.
  darkParts('الأجزاء الداكنة'),

  /// Every non-transparent pixel becomes the solid ink. Right for a white or light logo on
  /// transparency, made for dark bags.
  wholeShape('الشكل كاملاً');

  const InkMode(this.label);

  final String label;
}
