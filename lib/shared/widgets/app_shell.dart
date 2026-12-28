import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/theme_provider.dart';
import '../../features/dashboard/dashboard_screen.dart';
import 'module_placeholder_screen.dart';

/// Primary Material 3 navigation shell hosting Cashora's bottom destinations.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    DashboardScreen(),
    ModulePlaceholderScreen(
      title: 'Safety Guides',
      description: 'ATM safety, fraud awareness, rights, and solutions.',
      icon: Icons.shield_outlined,
      showAppBar: false,
    ),
    ModulePlaceholderScreen(
      title: 'Safety Quizzes',
      description: 'Interactive quizzes to test your ATM safety knowledge.',
      icon: Icons.quiz_outlined,
      showAppBar: false,
    ),
    ModulePlaceholderScreen(
      title: 'Reference Library',
      description: 'Offline glossary, checklists, and emergency helplines.',
      icon: Icons.menu_book_outlined,
      showAppBar: false,
    ),
    ModulePlaceholderScreen(
      title: 'Your Progress',
      description: 'Track completed guides, bookmarks, and quiz scores.',
      icon: Icons.insights_outlined,
      showAppBar: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(AppIcons.search),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
          ),
          IconButton(
            tooltip: 'Bookmarks',
            icon: const Icon(AppIcons.bookmarks),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.bookmarks),
          ),
          IconButton(
            tooltip: 'Toggle theme',
            icon: Icon(
              themeProvider.isDarkMode
                  ? AppIcons.lightMode
                  : AppIcons.darkMode,
            ),
            onPressed: themeProvider.toggleTheme,
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: AppStrings.navDashboard,
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield),
            label: AppStrings.navGuides,
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz),
            label: AppStrings.navQuiz,
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: AppStrings.navLibrary,
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: AppStrings.navProgress,
          ),
        ],
      ),
    );
  }
}
