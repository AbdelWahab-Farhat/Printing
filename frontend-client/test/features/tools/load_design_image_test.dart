import 'dart:io';
import 'dart:ui' as ui;

import 'package:dayaa_client/core/files/picked_file.dart';
import 'package:dayaa_client/features/tools/models/ink_mode.dart';
import 'package:dayaa_client/features/tools/usecases/load_design_image.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// The ink mode suggestion as `LoadDesignImage` computes it from real decoded files, including
/// the branch that reads a downsampled copy.
///
/// Arrange - Act - Assert throughout.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('load_design_image_test');
  });

  tearDown(() async {
    await temp.delete(recursive: true);
  });

  /// A PNG of [width] x [height]: [background] (or transparent) with a [ink] block over the
  /// right half.
  Future<PickedFile> png(
    String name, {
    required int width,
    required int height,
    required Color ink,
    Color? background,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    if (background != null) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        Paint()..color = background,
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(width / 2, 0, width / 2, height.toDouble()),
      Paint()..color = ink,
    );
    final image = await recorder.endRecording().toImage(width, height);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();

    final file = File('${temp.path}/$name')..writeAsBytesSync(data!.buffer.asUint8List());

    return PickedFile(path: file.path, name: name, sizeBytes: file.lengthSync());
  }

  test('a white logo on transparency suggests wholeShape', () async {
    // Arrange — half of the pixels are transparent, the rest white.
    final file = await png('white.png', width: 40, height: 40, ink: const Color(0xFFFFFFFF));

    // Act
    final result = await const LoadDesignImage()(file);

    // Assert
    final design = result.getOrElse(() => throw StateError('should decode'));
    expect(design.suggestedMode, InkMode.wholeShape);
    design.dispose();
  });

  test('a black logo on transparency suggests darkParts', () async {
    final file = await png('black.png', width: 40, height: 40, ink: const Color(0xFF000000));

    final result = await const LoadDesignImage()(file);

    final design = result.getOrElse(() => throw StateError('should decode'));
    expect(design.suggestedMode, InkMode.darkParts);
    design.dispose();
  });

  test('a design over 256 px is sampled from a smaller copy and keeps its full size', () async {
    // Arrange — 600 x 300, white on transparency: the downsample branch must still see it.
    final light = await png('big-white.png', width: 600, height: 300, ink: const Color(0xFFFFFFFF));
    final dark = await png('big-black.png', width: 600, height: 300, ink: const Color(0xFF000000));

    // Act
    final lightDesign = (await const LoadDesignImage()(
      light,
    )).getOrElse(() => throw StateError('light'));
    final darkDesign = (await const LoadDesignImage()(
      dark,
    )).getOrElse(() => throw StateError('dark'));

    // Assert
    expect(lightDesign.image.width, 600);
    expect(lightDesign.image.height, 300);
    expect(lightDesign.suggestedMode, InkMode.wholeShape);
    expect(darkDesign.suggestedMode, InkMode.darkParts);
    lightDesign.dispose();
    darkDesign.dispose();
  });

  test('a design over 2048 px is decoded with its longest side capped at 2048', () async {
    // Arrange
    final file = await png('huge.png', width: 3000, height: 1500, ink: const Color(0xFFFFFFFF));

    // Act
    final design = (await const LoadDesignImage()(file)).getOrElse(() => throw StateError('huge'));

    // Assert
    expect(design.image.width, 2048);
    expect(design.image.height, 1024);
    design.dispose();
  });
}
