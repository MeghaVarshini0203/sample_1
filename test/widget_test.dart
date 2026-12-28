import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cashora/app.dart';
import 'package:cashora/core/storage/local_storage_service.dart';
import 'package:cashora/core/theme/theme_provider.dart';
import 'package:cashora/shared/widgets/cashora_badge.dart';
import 'package:cashora/shared/widgets/cashora_button.dart';
import 'package:cashora/shared/widgets/responsive_layout.dart';

void main() {
  testWidgets('CashoraApp boots to SplashScreen and toggles light/dark theme',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();
    final themeProvider = ThemeProvider(storage);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ],
        child: const CashoraApp(),
      ),
    );

    expect(find.text('Cashora'), findsOneWidget);
    expect(find.text('Your Safety, Our Priority.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Cashora – ATM Safety Guide'), findsOneWidget);
    expect(find.text('ATM Safety'), findsOneWidget);
    expect(find.text('Offline Ready'), findsOneWidget);

    expect(themeProvider.isDarkMode, isFalse);
    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();
    expect(themeProvider.isDarkMode, isTrue);
  });

  testWidgets('Reusable CashoraButton and CashoraBadge render properly',
      (WidgetTester tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const CashoraBadge(label: 'Verified'),
              CashoraButton(
                label: 'Take Quiz',
                variant: CashoraButtonVariant.secondary,
                onPressed: () => tapped = true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Verified'), findsOneWidget);
    await tester.tap(find.text('Take Quiz'));
    expect(tapped, isTrue);
  });

  test('ResponsiveBreakpoints returns adaptive column counts', () {
    expect(ResponsiveBreakpoints.gridColumns(360), 2);
    expect(ResponsiveBreakpoints.gridColumns(720), 3);
    expect(ResponsiveBreakpoints.gridColumns(1024), 4);
  });
}
