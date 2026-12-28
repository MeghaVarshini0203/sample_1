import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../data/repositories/module_repository.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/cashora_section_header.dart';
import '../../shared/widgets/responsive_layout.dart';

/// Foundation dashboard presenting Cashora's responsive ATM safety modules.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final modules = const ModuleRepository().getModules();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = ResponsiveBreakpoints.gridColumns(width);
        final padding = ResponsiveBreakpoints.horizontalPadding(width);

        return ResponsiveContainer(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: padding, vertical: 16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CashoraBadge(
                      label: 'Offline Ready',
                      icon: AppIcons.brand,
                      backgroundColor: Colors.white24,
                      foregroundColor: AppColors.pureWhite,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      AppStrings.appTitle,
                      style: TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      AppStrings.appTagline,
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    CashoraButton(
                      label: 'Emergency Guide',
                      icon: AppIcons.emergency,
                      variant: CashoraButtonVariant.danger,
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.emergency),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              CashoraSectionHeader(
                title: 'Core Modules',
                subtitle: 'Tap any guide to explore ATM safety tools',
                actionLabel: 'All Guides',
                onAction: () => Navigator.pushNamed(context, AppRoutes.safety),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: modules.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.15,
                ),
                itemBuilder: (context, index) {
                  final module = modules[index];
                  return CashoraModuleCard(
                    title: module.title,
                    subtitle: module.subtitle,
                    icon: module.icon,
                    onTap: () => Navigator.pushNamed(context, module.route),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
