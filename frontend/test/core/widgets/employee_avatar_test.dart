import 'package:cached_network_image/cached_network_image.dart';
import 'package:dayaa/core/widgets/employee_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Whether a photo replaces the caller's letter avatar, and only when there is one.
///
/// Arrange - Act - Assert throughout.
void main() {
  Widget host(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('an employee without a photo keeps the letter avatar', (
    tester,
  ) async {
    // Arrange
    const avatar = EmployeeAvatar(
      photoUrl: null,
      size: 40,
      fallback: Text('س'),
    );

    // Act
    await tester.pumpWidget(host(avatar));

    // Assert
    expect(find.text('س'), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('an empty URL counts as no photo', (tester) async {
    // Arrange
    const avatar = EmployeeAvatar(photoUrl: '', size: 40, fallback: Text('س'));

    // Act
    await tester.pumpWidget(host(avatar));

    // Assert
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('a photo is drawn in a circle at the given size', (tester) async {
    // Arrange
    const avatar = EmployeeAvatar(
      photoUrl: 'https://example.test/users/2/a.jpg',
      size: 40,
      fallback: Text('س'),
    );

    // Act
    await tester.pumpWidget(host(avatar));

    // Assert
    expect(find.byType(CachedNetworkImage), findsOneWidget);
    expect(find.byType(ClipOval), findsOneWidget);
    expect(tester.getSize(find.byType(EmployeeAvatar)), const Size(40, 40));
  });

  testWidgets('a rounded square when the caller asks for one', (tester) async {
    // Arrange
    final avatar = EmployeeAvatar(
      photoUrl: 'https://example.test/users/2/a.jpg',
      size: 40,
      borderRadius: BorderRadius.circular(12),
      fallback: const Text('س'),
    );

    // Act
    await tester.pumpWidget(host(avatar));

    // Assert
    expect(find.byType(ClipRRect), findsOneWidget);
    expect(find.byType(ClipOval), findsNothing);
  });
}
