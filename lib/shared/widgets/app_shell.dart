import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_provider.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/progress/progress_screen.dart';
import '../../features/quiz/quiz_screen.dart';
import '../../features/reference_library/reference_library_screen.dart';
import '../../features/safety_basics/atm_safety_screen.dart';

/// Primary Material 3 navigation shell hosting Cashora's bottom destinations and drawer menu.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    final pages = [
      DashboardScreen(onSelectTab: _selectTab),
      const AtmSafetyScreen(showAppBar: false),
      const QuizScreen(showAppBar: false),
      const ReferenceLibraryScreen(showAppBar: false),
      const ProgressScreen(showAppBar: false),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.brand, size: 22, color: AppColors.tealAccent),
            SizedBox(width: 8),
            Text(AppStrings.appName),
          ],
        ),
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
          IconButton(
            tooltip: 'Profile & Settings',
            icon: const Icon(Icons.person_outline_rounded),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
          ),
        ],
      ),
      drawer: _CashoraNavigationDrawer(
        selectedIndex: _selectedIndex,
        onSelectTab: (index) {
          Navigator.pop(context);
          _selectTab(index);
        },
        onNavigateRoute: (route) {
          Navigator.pop(context);
          Navigator.pushNamed(context, route);
        },
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(
          key: ValueKey<int>(_selectedIndex),
          child: pages[_selectedIndex],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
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

class _CashoraNavigationDrawer extends StatelessWidget {
  const _CashoraNavigationDrawer({
    required this.selectedIndex,
    required this.onSelectTab,
    required this.onNavigateRoute,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectTab;
  final ValueChanged<String> onNavigateRoute;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = context.watch<ThemeProvider>();

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.navyPrimary, AppColors.tealSecondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(AppIcons.brand, color: AppColors.pureWhite, size: 36),
                  SizedBox(height: 10),
                  Text(
                    AppStrings.appTitle,
                    style: TextStyle(
                      color: AppColors.pureWhite,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    AppStrings.splashTagline,
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Dashboard'),
              selected: selectedIndex == 0,
              onTap: () => onSelectTab(0),
            ),
            ListTile(
              leading: const Icon(AppIcons.safety),
              title: const Text('ATM Safety'),
              onTap: () => onNavigateRoute(AppRoutes.safety),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_rounded),
              title: const Text('3-Step Learning Guide'),
              onTap: () => onNavigateRoute(AppRoutes.learningGuide),
            ),
            ListTile(
              leading: const Icon(Icons.extension_outlined),
              title: const Text('Interactive Learning Lab'),
              onTap: () => onNavigateRoute(AppRoutes.interactiveLearning),
            ),
            ListTile(
              leading: const Icon(Icons.auto_stories_outlined),
              title: const Text('Case Studies & Deep Guides'),
              onTap: () => onNavigateRoute(AppRoutes.caseStudies),
            ),
            ListTile(
              leading: const Icon(AppIcons.fraud),
              title: const Text('Fraud Awareness'),
              onTap: () => onNavigateRoute(AppRoutes.fraud),
            ),
            ListTile(
              leading: const Icon(AppIcons.rights),
              title: const Text('Customer Rights'),
              onTap: () => onNavigateRoute(AppRoutes.rights),
            ),
            ListTile(
              leading: const Icon(AppIcons.solutions),
              title: const Text('ATM Solutions'),
              onTap: () => onNavigateRoute(AppRoutes.solutions),
            ),
            ListTile(
              leading: const Icon(AppIcons.emergency, color: AppColors.danger),
              title: const Text('Emergency Guide'),
              onTap: () => onNavigateRoute(AppRoutes.emergency),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(AppIcons.tips),
              title: const Text('Daily Tips'),
              onTap: () => onNavigateRoute(AppRoutes.tips),
            ),
            ListTile(
              leading: const Icon(AppIcons.bookmarks),
              title: const Text('Bookmarks'),
              onTap: () => onNavigateRoute(AppRoutes.bookmarks),
            ),
            ListTile(
              leading: const Icon(AppIcons.search),
              title: const Text('Search Guides'),
              onTap: () => onNavigateRoute(AppRoutes.search),
            ),
            ListTile(
              leading: const Icon(AppIcons.progress),
              title: const Text('Progress Summary'),
              onTap: () => onNavigateRoute(AppRoutes.progress),
            ),
            ListTile(
              leading: const Icon(Icons.workspace_premium_outlined),
              title: const Text('Rewards & Achievements'),
              onTap: () => onNavigateRoute(AppRoutes.rewards),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline_rounded),
              title: const Text('Profile & Settings'),
              onTap: () => onNavigateRoute(AppRoutes.profile),
            ),
            ListTile(
              leading: const Icon(Icons.help_outline_rounded),
              title: const Text('Help, FAQ & About'),
              onTap: () => onNavigateRoute(AppRoutes.helpAbout),
            ),
            const Divider(),
            SwitchListTile(
              secondary: Icon(
                themeProvider.isDarkMode
                    ? AppIcons.lightMode
                    : AppIcons.darkMode,
              ),
              title: Text(
                'Dark Mode',
                style: theme.textTheme.bodyLarge,
              ),
              value: themeProvider.isDarkMode,
              onChanged: (_) => themeProvider.toggleTheme(),
            ),
          ],
        ),
      ),
    );
  }
}
