import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/features/customers/models/customer_design.dart';
import 'package:dayaa/features/design_tickets/models/design_ticket_file.dart';
import 'package:dayaa/features/design_tickets/presentation/widgets/design_version_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// One version, and the reviewer's words on it.
///
/// **The note is headed by the verdict it came with.** The box was red and headed «المطلوب
/// تعديله» on any note at all, so a version the reviewer had approved with a word of praise
/// was drawn as a rejection — a green «معتمد» pill a centimetre above a red heading saying the
/// opposite.
///
/// Arrange - Act - Assert throughout.
void main() {
  DesignTicketFile version({
    required DesignSubmissionStatus status,
    required String? note,
    String? designerNote,
  }) => DesignTicketFile(
    id: 3,
    designTicketId: 1,
    kind: DesignTicketFileKind.submission,
    kindLabel: 'نسخة',
    label: 'النسخة 1',
    fileKind: DesignKind.image,
    fileKindLabel: 'صورة',
    status: status,
    statusLabel: status == DesignSubmissionStatus.approved ? 'معتمد' : 'تعديل مطلوب',
    reviewNote: note,
    note: designerNote,
  );

  Widget host(DesignTicketFile file) => ScreenUtilInit(
    designSize: const Size(430, 932),
    builder: (context, _) => MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: DesignVersionTile(version: file, onTap: () {})),
      ),
    ),
  );

  testWidgets('an approved version does not read as a rejection', (tester) async {
    // Arrange
    final file = version(
      status: DesignSubmissionStatus.approved,
      note: 'منظمة واطلع طول',
    );

    // Act
    await tester.pumpWidget(host(file));
    await tester.pumpAndSettle();

    // Assert — the words are kept, the heading that contradicts the verdict is not.
    expect(find.text('منظمة واطلع طول'), findsOneWidget);
    expect(find.text('المطلوب تعديله'), findsNothing);
    expect(find.text('ملاحظة المُراجِع'), findsOneWidget);
  });

  testWidgets('a rejected version still says what has to change', (tester) async {
    // Arrange
    final file = version(
      status: DesignSubmissionStatus.changesRequested,
      note: 'كبّر الشعار',
    );

    // Act
    await tester.pumpWidget(host(file));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('المطلوب تعديله'), findsOneWidget);
    expect(find.text('كبّر الشعار'), findsOneWidget);
  });

  testWidgets('the designer\'s note is its own green box, above the reviewer\'s answer', (
    tester,
  ) async {
    // Arrange
    final file = version(
      status: DesignSubmissionStatus.changesRequested,
      note: 'كبّر الشعار',
      designerNote: 'غيّرت الخط\nهل اللون صحيح؟',
    );

    // Act
    await tester.pumpWidget(host(file));
    await tester.pumpAndSettle();

    // Assert — green, with the line break as typed, and the red box still there under it.
    final context = tester.element(find.byType(DesignVersionTile));
    final box = tester.widget<VersionNoteBox>(
      find.ancestor(of: find.text('ملاحظة المصمم'), matching: find.byType(VersionNoteBox)),
    );
    expect(box.background, Theme.of(context).colorScheme.paidContainer);
    expect(find.text('غيّرت الخط\nهل اللون صحيح؟'), findsOneWidget);
    expect(find.text('المطلوب تعديله'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('ملاحظة المصمم')).dy,
      lessThan(tester.getTopLeft(find.text('المطلوب تعديله')).dy),
    );
  });

  testWidgets('no designer note, no green box', (tester) async {
    // Arrange
    final file = version(status: DesignSubmissionStatus.proposed, note: null);

    // Act
    await tester.pumpWidget(host(file));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('ملاحظة المصمم'), findsNothing);
    expect(find.byType(VersionNoteBox), findsNothing);
  });
}
