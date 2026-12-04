// A tool, not a test: draws the Google Play feature graphic in the Daaya identity.
// It lives outside `test/` so `flutter test` does not collect it.
//
//   FEATURE_GRAPHIC_OUT=<folder> flutter test tool/make_feature_graphic.dart
//   sips -s format jpeg -s formatOptions 95 <folder>/feature_graphic.png --out <folder>/feature_graphic.jpg
//
// **Play refuses a PNG with an alpha channel**, and Flutter always writes RGBA, so the file to
// upload is the JPEG. Play also refuses calls to action ("download now") and claims ("best") in
// store graphics, which is why this one has no button, unlike the billboards it is drawn after.
//
// Drawn by Flutter for the reason `make_billboards.dart` gives: the text is Arabic, and Flutter
// shapes it with the app's own Cairo. The layout is the `bag_preview` billboard's: the paper bag
// with the mark printed on it, beside a flat panel in the brand yellow.
//
// 1024×500 at a pixel ratio of 1: the size Play requires.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dayaa_client/core/theme/app_tones.dart';
import 'package:dayaa_client/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = Size(1024, 500);

/// The photo's own size, and where the printed mark sits on it — the same numbers as the
/// `bag_preview` billboard, so the mark lands on the bag's face whatever the crop.
const _photoSize = Size(468, 528);
const _markOffset = Offset(172, 244);
const _markSide = 124.0;

const _light = MaterialTheme.lightScheme;

final _images = <String, ui.Image>{};

Future<ui.Image> _decode(String path) async {
  final codec = await ui.instantiateImageCodec(await File(path).readAsBytes());

  return (await codec.getNextFrame()).image;
}

Future<void> _loadCairo() async {
  final loader = FontLoader('Cairo');
  for (final face in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black']) {
    final bytes = await File('assets/fonts/Cairo-$face.ttf').readAsBytes();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  final out = Platform.environment['FEATURE_GRAPHIC_OUT'] ?? 'build/store';
  setUpAll(() async {
    await _loadCairo();
    await Directory(out).create(recursive: true);
  });

  testWidgets('feature_graphic: «أكياس متجرك مطبوعة بشعارك»', (tester) async {
    await tester.runAsync(() async {
      _images['logo'] = await _decode('assets/images/logo.png');
      _images['paper_bag'] = await _decode('tool/billboards/paper_bag.jpg');
    });

    tester.view.physicalSize = _size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: DefaultTextStyle(
          style: const TextStyle(fontFamily: 'Cairo'),
          child: RepaintBoundary(
            key: key,
            child: SizedBox.fromSize(size: _size, child: const _FeatureGraphic()),
          ),
        ),
      ),
    );
    await tester.pump();

    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$out/feature_graphic.png').writeAsBytes(bytes!.buffer.asUint8List());
    });
  });
}

class _FeatureGraphic extends StatelessWidget {
  const _FeatureGraphic();

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        SizedBox(
          width: 380,
          height: _size.height,
          // The photo and its mark are laid out at the photo's own size, then scaled together,
          // so cropping to this box can never slide the mark off the bag.
          child: ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox.fromSize(
                size: _photoSize,
                child: Stack(
                  children: [
                    Positioned.fill(child: RawImage(image: _images['paper_bag'], fit: BoxFit.cover)),
                    Positioned(
                      left: _markOffset.dx,
                      top: _markOffset.dy,
                      child: const _PrintedMark(side: _markSide),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: ColoredBox(color: _light.brandYellow, child: const _Copy()),
        ),
      ],
    );
  }
}

/// The lockup, the title, and one line naming what is printed.
class _Copy extends StatelessWidget {
  const _Copy();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(56, 40, 48, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const _Lockup(),
          const SizedBox(height: 26),
          Text(
            'أكياس متجرك\nمطبوعة بشعارك',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 60,
              fontWeight: FontWeight.w900,
              height: 1.2,
              color: _light.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'أكياس شحن  ·  أكياس يد  ·  أكياس ورقية',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: _light.brand,
            ),
          ),
        ],
      ),
    );
  }
}

/// The mark on its white plate beside «دعاية», as `BrandMark` draws it in the app.
class _Lockup extends StatelessWidget {
  const _Lockup();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: _light.logoPlate,
            borderRadius: BorderRadius.circular(15),
          ),
          child: RawImage(image: _images['logo'], fit: BoxFit.contain),
        ),
        const SizedBox(width: 14),
        Text(
          'دعاية',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 40,
            fontWeight: FontWeight.w900,
            height: 1.2,
            color: _light.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}

/// The logo as a printed square on the bag: a white label, faintly edged so it reads as print on
/// paper rather than a hole in the photo.
class _PrintedMark extends StatelessWidget {
  const _PrintedMark({required this.side});

  final double side;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: side,
      height: side,
      padding: EdgeInsets.all(side * 0.1),
      decoration: BoxDecoration(
        color: _light.logoPlate,
        borderRadius: BorderRadius.circular(side * 0.22),
        border: Border.all(color: _light.outlineVariant),
      ),
      child: RawImage(image: _images['logo'], fit: BoxFit.contain),
    );
  }
}
