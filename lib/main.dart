import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'core/storage/local_storage_service.dart';
import 'core/theme/theme_provider.dart';
import 'features/auth/auth_gateway.dart';
import 'features/auth/auth_provider.dart';
import 'features/bookmarks/bookmark_provider.dart';
import 'features/profile/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.init();
  final authProvider = AuthProvider(
    gateway: LocalSecureAuthGateway(prefs: storage.prefs),
    storage: storage,
  );
  await authProvider.restoreSession();

  runApp(
    MultiProvider(
      providers: [
        Provider<LocalStorageService>.value(value: storage),
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(storage),
        ),
        ChangeNotifierProvider<BookmarkProvider>(
          create: (_) => BookmarkProvider(storage),
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(storage),
        ),
      ],
      child: const CashoraApp(),
    ),
  );
}
