import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cashora/core/storage/local_storage_service.dart';
import 'package:cashora/features/bookmarks/bookmark_provider.dart';
import 'package:cashora/features/education_hub/case_studies_screen.dart';
import 'package:cashora/features/education_hub/education_repository.dart';
import 'package:cashora/features/search/search_repository.dart';

void main() {
  test('EducationRepository provides 8 RBI-referenced case studies indexed in search', () {
    const repo = EducationRepository();
    final studies = repo.getCaseStudies();
    expect(studies.length, 8);
    for (final s in studies) {
      expect(s.referenceUrl.startsWith('https://'), isTrue);
      expect(s.revisionOptions.length, greaterThanOrEqualTo(2));
    }

    const searchRepo = SearchRepository();
    expect(
      searchRepo.search('Talking ATM').any((e) => e.id == 'edu_accessibility_case'),
      isTrue,
    );
  });

  testWidgets('CaseStudiesScreen filters, searches, validates revision, and saves bookmarks/progress',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();
    final bookmarkProvider = BookmarkProvider(storage);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider<BookmarkProvider>.value(
            value: bookmarkProvider,
          ),
        ],
        child: const MaterialApp(home: CaseStudiesScreen()),
      ),
    );

    expect(find.text('Real-World ATM Case Studies'), findsOneWidget);
    expect(find.text('0 / 8 Read'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Talking ATM');
    await tester.pumpAndSettle();
    expect(
      find.text('6. ATM Accessibility: Talking ATMs & Tactile Keypads'),
      findsOneWidget,
    );

    await tester.tap(
      find.text('6. ATM Accessibility: Talking ATMs & Tactile Keypads'),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Key 5'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Key 5'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Key 5'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct! Key 5 carries a raised tactile dot'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Mark as Read'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byTooltip('Bookmark lesson'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bookmark lesson'));
    await tester.ensureVisible(find.text('Mark as Read'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as Read'));
    await tester.pumpAndSettle();

    expect(storage.bookmarks, contains('edu_accessibility_case'));
    expect(storage.completedGuides, contains('edu_accessibility_case'));
    expect(storage.totalPoints, 25);
  });
}
