import 'package:dayaa_client/features/tools/models/preview_mockup.dart';

/// A [PreviewMockup] for tests. The defaults are the numbers the old shipping-bag preset had
/// (35 x 45 cm, 2 cm margins, face .27/.27/.72/.80), so geometry expectations written against
/// it keep holding.
PreviewMockup mockupFixture({
  int id = 1,
  String name = 'أكياس شحن',
  String imageUrl = 'https://cdn.test/preview-mockups/shipping.webp',
  double width = 35,
  double height = 45,
  double marginTop = 2,
  double marginBottom = 2,
  double marginStart = 2,
  double marginEnd = 2,
  double faceLeft = .27,
  double faceTop = .27,
  double faceRight = .72,
  double faceBottom = .80,
  int sortOrder = 0,
  bool isActive = true,
}) => PreviewMockup(
  id: id,
  name: name,
  imageUrl: imageUrl,
  width: width,
  height: height,
  marginTop: marginTop,
  marginBottom: marginBottom,
  marginStart: marginStart,
  marginEnd: marginEnd,
  faceLeft: faceLeft,
  faceTop: faceTop,
  faceRight: faceRight,
  faceBottom: faceBottom,
  imageWidth: 1200,
  imageHeight: 1200,
  sortOrder: sortOrder,
  isActive: isActive,
);

/// The inner-handle product: a 5 cm dead zone at the top.
PreviewMockup innerHandleFixture() => mockupFixture(
  id: 4,
  name: 'أكياس يد داخلية',
  width: 30,
  height: 40,
  marginTop: 5,
  faceLeft: .29,
  faceTop: .30,
  faceRight: .69,
  faceBottom: .76,
);
