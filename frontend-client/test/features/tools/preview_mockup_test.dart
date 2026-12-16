import 'dart:ui';

import 'package:dayaa_client/features/tools/models/preview_mockup.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

/// Arrange - Act - Assert throughout.
void main() {
  /// The server's item shape (spec 5.4), with the face nested.
  const json = <String, dynamic>{
    'id': 3,
    'name': 'أكياس شحن',
    'image_url': 'https://cdn.test/storage/preview-mockups/uuid.webp',
    'image_width': 1200,
    'image_height': 1200,
    'width_cm': 35.0,
    'height_cm': 45,
    'margin_top_cm': 2.0,
    'margin_bottom_cm': 2.0,
    'margin_start_cm': 2.0,
    'margin_end_cm': 2.0,
    'face': {'left': 0.27, 'top': 0.27, 'right': 0.72, 'bottom': 0.80},
    'sort_order': 0,
    'is_active': true,
    'updated_at': '2026-12-16T10:00:00.000000Z',
  };

  test('reads the nested face and the printable size from the server shape', () {
    // Act
    final mockup = PreviewMockup.fromJson(json);

    // Assert
    expect(mockup.id, 3);
    expect(mockup.imageUrl, 'https://cdn.test/storage/preview-mockups/uuid.webp');
    expect(mockup.face, const Rect.fromLTRB(.27, .27, .72, .80));
    expect(mockup.printableWidth, 31);
    expect(mockup.printableHeight, 41);
    expect(mockup.isPrintable, isTrue);
    expect(mockup.imageWidth, 1200);
  });

  test('sort order and active flag default when absent', () {
    // Arrange
    final bare = {...json}
      ..remove('sort_order')
      ..remove('is_active');

    // Act
    final mockup = PreviewMockup.fromJson(bare);

    // Assert
    expect(mockup.sortOrder, 0);
    expect(mockup.isActive, isTrue);
  });

  test('margins bigger than the product are not printable', () {
    // Arrange — 18 + 18 on a 35 cm width.
    final mockup = mockupFixture(marginStart: 18, marginEnd: 18);

    // Assert
    expect(mockup.printableWidth, lessThan(0));
    expect(mockup.isPrintable, isFalse);
  });
}
