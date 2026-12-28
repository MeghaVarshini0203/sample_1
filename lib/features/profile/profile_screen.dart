import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_icons.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_provider.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/cashora_section_header.dart';
import '../../shared/widgets/responsive_layout.dart';
import '../bookmarks/bookmark_provider.dart';
import '../progress/progress_calculator.dart';
import 'settings_provider.dart';

/// Profile and Settings screen with learning stats, achievements, theme,
/// text-size options, notification preferences, and progress reset.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const List<({String label, double scale})> _textSizeOptions = [
    (label: 'Small', scale: 0.9),
    (label: 'Standard', scale: 1.0),
    (label: 'Large', scale: 1.15),
    (label: 'XL', scale: 1.3),
  ];

  Future<void> _confirmResetProgress() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Learning Progress?'),
        content: const Text(
          'This will clear your completed lessons, quiz scores, and saved bookmarks. Your theme and display settings will remain intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: AppColors.pureWhite,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final storage = context.read<LocalStorageService?>();
    final bookmarkProvider = context.read<BookmarkProvider?>();
    await storage?.resetLearningProgress();
    if (bookmarkProvider != null) {
      for (final id in bookmarkProvider.ids.toList()) {
        await bookmarkProvider.remove(id);
      }
    }
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Learning progress has been reset.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final storage = context.watch<LocalStorageService?>();
    final themeProvider = context.watch<ThemeProvider?>();
    final settingsProvider = context.watch<SettingsProvider?>();
    context.watch<BookmarkProvider?>();

    final progress = const ProgressCalculator().compute(storage);
    final unlockedBadges =
        progress.achievements.where((a) => a.unlocked).toList();
    final currentScale =
        settingsProvider?.textScale ?? storage?.userSettings.textScale ?? 1.0;
    final remindersOn = settingsProvider?.remindersEnabled ??
        storage?.userSettings.remindersEnabled ??
        false;
    final dailyTipsOn = settingsProvider?.dailyTipsEnabled ??
        storage?.userSettings.dailyTipsEnabled ??
        true;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.navyPrimary, AppColors.tealSecondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white24,
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 32,
                      color: AppColors.pureWhite,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Cashora Learner',
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${progress.overallPercentage}% Course Complete  •  Best Quiz: ${progress.bestQuizScore}%',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const CashoraSectionHeader(
              title: 'Learning Statistics',
              subtitle: 'Your offline progress summary',
            ),
            const SizedBox(height: 10),
            CashoraCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatColumn(
                    label: 'Lessons',
                    value: '${progress.completedLessons}/${progress.totalLessons}',
                    theme: theme,
                  ),
                  _StatColumn(
                    label: 'Quizzes',
                    value: '${progress.quizzesCompleted}',
                    theme: theme,
                  ),
                  _StatColumn(
                    label: 'Best Score',
                    value: '${progress.bestQuizScore}%',
                    theme: theme,
                  ),
                  _StatColumn(
                    label: 'Bookmarks',
                    value: '${progress.bookmarksCount}',
                    theme: theme,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            CashoraSectionHeader(
              title: 'Achievements',
              subtitle:
                  '${unlockedBadges.length} of ${progress.achievements.length} unlocked',
              actionLabel: 'View All',
              onAction: () => Navigator.pushNamed(context, AppRoutes.progress),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: progress.achievements
                  .map(
                    (badge) => CashoraBadge(
                      label: badge.title,
                      icon: badge.icon,
                      backgroundColor: badge.unlocked
                          ? AppColors.success.withValues(alpha: 0.14)
                          : null,
                      foregroundColor:
                          badge.unlocked ? AppColors.success : null,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
            const CashoraSectionHeader(
              title: 'Appearance & Text Size',
              subtitle: 'Customize theme and reading comfort',
            ),
            const SizedBox(height: 10),
            CashoraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Theme Mode', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.brightness_auto_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(AppIcons.lightMode),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(AppIcons.darkMode),
                      ),
                    ],
                    selected: {themeProvider?.themeMode ?? ThemeMode.system},
                    onSelectionChanged: (modes) {
                      themeProvider?.setThemeMode(modes.first);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text('Text Size', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _textSizeOptions
                        .map(
                          (opt) => ChoiceChip(
                            label: Text(opt.label),
                            selected: (currentScale - opt.scale).abs() < 0.02,
                            onSelected: (_) {
                              settingsProvider?.setTextScale(opt.scale);
                            },
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const CashoraSectionHeader(
              title: 'Notification Preferences',
              subtitle: 'Optional local learning reminders and safety tips',
            ),
            const SizedBox(height: 10),
            CashoraCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Learning Reminders'),
                    subtitle: const Text('Periodic ATM safety practice alerts'),
                    value: remindersOn,
                    onChanged: (val) =>
                        settingsProvider?.setRemindersEnabled(val),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Daily Safety Tip Alerts'),
                    subtitle: const Text('Show daily ATM security tip alerts'),
                    value: dailyTipsOn,
                    onChanged: (val) =>
                        settingsProvider?.setDailyTipsEnabled(val),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: const Text('Manage Reminders & Permissions'),
                    trailing: const Icon(AppIcons.chevronRight),
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.notifications),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CashoraButton(
              label: 'Reset Learning Progress',
              icon: Icons.restart_alt_rounded,
              variant: CashoraButtonVariant.danger,
              isFullWidth: true,
              onPressed: _confirmResetProgress,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.label,
    required this.value,
    required this.theme,
  });

  final String label;
  final String value;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: AppColors.tealSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
