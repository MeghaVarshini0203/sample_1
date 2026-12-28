import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/responsive_layout.dart';
import '../profile/settings_provider.dart';

/// Optional local notification & learning reminder configuration screen.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _notificationService = const NotificationService();
  bool _hasPermission = true;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final granted = await _notificationService.hasPermission();
    if (!mounted) return;
    setState(() => _hasPermission = granted);
  }

  Future<void> _requestPermission() async {
    final granted = await _notificationService.requestPermission();
    if (!mounted) return;
    setState(() => _hasPermission = granted);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          granted
              ? 'Notification permission granted.'
              : 'Notification permission denied in system settings.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _pickReminderTime(
    BuildContext context,
    SettingsProvider? settingsProvider,
  ) async {
    final initial = TimeOfDay(
      hour: settingsProvider?.reminderHour ?? 9,
      minute: settingsProvider?.reminderMinute ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null || settingsProvider == null) return;
    await settingsProvider.setReminderTime(picked.hour, picked.minute);
  }

  Future<void> _sendTestNotification() async {
    if (!_hasPermission) {
      await _requestPermission();
      if (!_hasPermission || !mounted) return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sample safety reminder triggered.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    await _notificationService.showSafetyReminder(
      title: 'Cashora ATM Safety Reminder',
      body: 'Always shield the keypad with your free hand when entering your PIN.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settingsProvider = context.watch<SettingsProvider?>();
    final remindersEnabled = settingsProvider?.remindersEnabled ?? false;
    final dailyTipsEnabled = settingsProvider?.dailyTipsEnabled ?? true;
    final hour = settingsProvider?.reminderHour ?? 9;
    final minute = settingsProvider?.reminderMinute ?? 0;
    final formattedTime =
        '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(title: const Text('Reminders & Notifications')),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.navyPrimary, AppColors.tealSecondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.pureWhite,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Local Safety Reminders',
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Optional offline reminders for ATM safety habits and daily tips.',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  CashoraBadge(
                    label: _hasPermission ? 'Allowed' : 'Permission Needed',
                    backgroundColor: Colors.white24,
                    foregroundColor: AppColors.pureWhite,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CashoraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Android Permission', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    _hasPermission
                        ? 'Notifications are permitted on this device.'
                        : 'Android 13+ requires notification permission to show local reminders.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  CashoraButton(
                    label: _hasPermission
                        ? 'Permission Active'
                        : 'Grant Notification Permission',
                    icon: Icons.verified_user_outlined,
                    variant: _hasPermission
                        ? CashoraButtonVariant.outline
                        : CashoraButtonVariant.primary,
                    onPressed: _requestPermission,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            CashoraCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Enable Learning Reminders'),
                    subtitle: const Text('Receive periodic ATM safety study nudges'),
                    value: remindersEnabled,
                    onChanged: (val) async {
                      await settingsProvider?.setRemindersEnabled(val);
                      if (!val) {
                        await _notificationService.cancelAllReminders();
                      }
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Daily ATM Safety Tip Notification'),
                    subtitle: const Text('Highlight a quick safety tip each day'),
                    value: dailyTipsEnabled,
                    onChanged: (val) =>
                        settingsProvider?.setDailyTipsEnabled(val),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.schedule_outlined),
                    title: const Text('Preferred Reminder Time'),
                    subtitle: Text('Scheduled for $formattedTime daily'),
                    trailing: TextButton(
                      onPressed: () =>
                          _pickReminderTime(context, settingsProvider),
                      child: const Text('Change'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CashoraButton(
              label: 'Send Test Safety Reminder',
              icon: Icons.notifications_outlined,
              variant: CashoraButtonVariant.secondary,
              isFullWidth: true,
              onPressed: _sendTestNotification,
            ),
          ],
        ),
      ),
    );
  }
}
