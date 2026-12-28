import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cashora/app.dart';
import 'package:cashora/core/storage/local_storage_service.dart';
import 'package:cashora/core/theme/theme_provider.dart';

void main() {
  testWidgets('CashoraApp boots to SplashScreen then navigates to Dashboard',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.init();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<LocalStorageService>.value(value: storage),
          ChangeNotifierProvider<ThemeProvider>(
            create: (_) => ThemeProvider(storage),
          ),
        ],
        child: const CashoraApp(),
      ),
    );

    expect(find.text('Cashora'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Cashora – ATM Safety Guide'), findsOneWidget);
    expect(find.text('ATM Safety'), findsOneWidget);
    expect(find.text('Fraud Awareness'), findsOneWidget);
  });
}
