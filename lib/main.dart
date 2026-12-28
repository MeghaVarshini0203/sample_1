import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'core/storage/local_storage_service.dart';
import 'core/theme/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.init();

  runApp(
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
}
