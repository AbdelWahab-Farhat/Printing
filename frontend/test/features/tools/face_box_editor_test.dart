import 'dart:ui' as ui;

import 'package:dayaa/features/tools/models/face_box.dart';
import 'package:dayaa/features/tools/presentation/widgets/face_box_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

/// The editor turns pointer moves into fractions of the drawn photo.
///
/// Arrange - Act - Assert throughout.
void main() {
  late ui.Image image;

  // 35 x 45 cm on a square photo.
  final draft = mockupFixture();
  const ratio = 35 / 45;

  setUp(() async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(const Rect.fromLTWH(0, 0, 10, 10), Paint());
    image = await recorder.endRecording().toImage(10, 10);
  });

  tearDown(() => image.dispose());

  /// A 400 x 400 editor: the photo fills it, so 40 px is 0.1 of the photo.
  Future<List<Rect>> pump(WidgetTester tester, Rect face) async {
    final changes = <Rect>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: 400,
              child: FaceBoxEditor(image: image, face: face, draft: draft, onChanged: changes.add),
            ),
          ),
        ),
      ),
    );

    return changes;
  }

  testWidgets('dragging the body moves the box by the pointer move as a fraction', (tester) async {
    // Arrange
    const face = Rect.fromLTRB(.2, .2, .5, .6);
    final changes = await pump(tester, face);

    // Act
    await tester.drag(find.byKey(const Key('face-box-body')), const Offset(40, 40));

    // Assert
    expect(changes, isNotEmpty);
    expect(changes.last.left, closeTo(.3, 1e-6));
    expect(changes.last.top, closeTo(.3, 1e-6));
    expect(changes.last.width, closeTo(.3, 1e-6));
  });

  testWidgets('dragging a corner keeps the opposite corner and the ratio', (tester) async {
    // Arrange
    final face = initialFace(
      ratioCm: ratio,
      imagePx: const Size(10, 10),
    ).shift(const Offset(-.1, -.1));
    final changes = await pump(tester, face);

    // Act
    await tester.drag(find.byKey(const Key('face-box-bottomRight')), const Offset(40, 40));

    // Assert
    final moved = changes.last;
    expect(moved.left, closeTo(face.left, 1e-6));
    expect(moved.top, closeTo(face.top, 1e-6));
    expect(moved.width, greaterThan(face.width));
    expect(moved.width / moved.height, closeTo(ratio, 1e-6));
  });

  testWidgets('a corner handle is at least 44 logical pixels', (tester) async {
    // Arrange
    await pump(tester, const Rect.fromLTRB(.2, .2, .5, .6));

    // Assert
    final size = tester.getSize(find.byKey(const Key('face-box-topLeft')));
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
  });
}
