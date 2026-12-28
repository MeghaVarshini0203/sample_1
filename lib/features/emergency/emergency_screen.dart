import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_icons.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/cashora_section_header.dart';
import '../../shared/widgets/responsive_layout.dart';
import 'emergency_guide_model.dart';
import 'emergency_repository.dart';

/// Emergency ATM Safety Guide with official Indian reporting contacts and privacy guarantee.
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> _copyContact(
    BuildContext context,
    String label,
    String value,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied $label: $value'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const repo = EmergencyRepository();
    final helplines = repo.getHelplines();
    final scenarios = repo.getScenarios();

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Safety Guide')),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.danger, AppColors.navyPrimary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(AppIcons.emergency, color: AppColors.pureWhite),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Emergency Response Guide',
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      CashoraBadge(
                        label: 'Dial 1930',
                        backgroundColor: Colors.white24,
                        foregroundColor: AppColors.pureWhite,
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Stay calm, block your card using official bank channels, and report financial fraud immediately.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            CashoraCard(
              child: Row(
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.tealSecondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Privacy Guarantee: Cashora never asks for, collects, or stores ATM PINs, OTPs, CVVs, or card numbers.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const CashoraSectionHeader(
              title: 'Official Indian Reporting Helplines',
              subtitle: 'Tap copy to save a helpline or portal URL',
            ),
            const SizedBox(height: 10),
            ...helplines.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CashoraCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            AppColors.danger.withValues(alpha: 0.12),
                        child: Icon(item.icon, color: AppColors.danger),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title, style: theme.textTheme.titleSmall),
                            const SizedBox(height: 2),
                            Text(
                              item.contactValue,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: AppColors.tealSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.description,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy ${item.title}',
                        icon: const Icon(Icons.copy_rounded),
                        onPressed: () => _copyContact(
                          context,
                          item.title,
                          item.contactValue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const CashoraSectionHeader(
              title: 'Emergency Scenarios',
              subtitle: 'Immediate actions for urgent situations',
            ),
            const SizedBox(height: 10),
            ...scenarios.map(
              (scenario) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _EmergencyScenarioCard(
                  scenario: scenario,
                  theme: theme,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                CashoraButton(
                  label: 'ATM Problem Solutions',
                  icon: AppIcons.solutions,
                  variant: CashoraButtonVariant.primary,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.solutions),
                ),
                CashoraButton(
                  label: 'Customer Rights',
                  icon: AppIcons.rights,
                  variant: CashoraButtonVariant.outline,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.rights),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmergencyScenarioCard extends StatelessWidget {
  const _EmergencyScenarioCard({
    required this.scenario,
    required this.theme,
  });

  final EmergencyScenario scenario;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return CashoraCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.danger.withValues(alpha: 0.14),
          child: Icon(scenario.icon, color: AppColors.danger),
        ),
        title: Text(scenario.title, style: theme.textTheme.titleSmall),
        subtitle: Text(scenario.summary, style: theme.textTheme.bodySmall),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          const Divider(),
          ...scenario.actions.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.key + 1}. ',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.danger,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
