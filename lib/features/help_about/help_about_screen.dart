import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/utils/share_helper.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_button.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/cashora_section_header.dart';
import '../../shared/widgets/responsive_layout.dart';
import '../bookmarks/bookmark_repository.dart';

/// About Cashora, Help guide, FAQ, Contact information, and Sharing hub.
class HelpAboutScreen extends StatelessWidget {
  const HelpAboutScreen({super.key});

  static const List<({String q, String a})> _faqs = [
    (
      q: 'Does Cashora work completely offline?',
      a: 'Yes. All ATM safety lessons, fraud guides, RBI rights, problem solutions, quizzes, bookmarks, and search work 100% offline.',
    ),
    (
      q: 'Does Cashora collect my ATM PIN, OTP, or card number?',
      a: 'Never. Cashora is an educational safety guide and never requests, stores, or transmits any banking credentials or personal card details.',
    ),
    (
      q: 'What should I do if an ATM debits my account without giving cash?',
      a: 'Keep your SMS/receipt, check ATM Problem Solutions, and track the RBI T+5 calendar day auto-reversal rule (₹100/day penalty for bank delays).',
    ),
    (
      q: 'How do I report unauthorized ATM transactions in India?',
      a: 'Block your card immediately via your official bank app or helpline, and call 1930 or visit cybercrime.gov.in.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final storage = context.watch<LocalStorageService?>();
    final bestScore = storage?.bestQuizScore ?? 0;
    final completedLessons = storage?.completedGuides.length ?? 0;
    final featuredTip = BookmarkRepository.dailySafetyTips.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Help, FAQ & About')),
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
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(AppIcons.brand, color: AppColors.pureWhite, size: 32),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AppStrings.appTitle,
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      CashoraBadge(
                        label: 'v1.0.0',
                        backgroundColor: Colors.white24,
                        foregroundColor: AppColors.pureWhite,
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'An offline-first Material Design 3 Android companion helping banking users stay safe at ATMs, recognize fraud, and exercise RBI customer rights.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const CashoraSectionHeader(
              title: 'Share Cashora',
              subtitle: 'Share safety tips, learning content, and quiz achievements',
            ),
            const SizedBox(height: 10),
            CashoraCard(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  CashoraButton(
                    label: 'Share Safety Tip',
                    icon: Icons.lightbulb_outline,
                    variant: CashoraButtonVariant.secondary,
                    onPressed: () => ShareHelper.shareText(
                      context,
                      label: 'Safety Tip',
                      text:
                          'Cashora ATM Safety Tip — ${featuredTip.title}: ${featuredTip.text}',
                    ),
                  ),
                  CashoraButton(
                    label: 'Share Learning Content',
                    icon: Icons.menu_book_outlined,
                    variant: CashoraButtonVariant.primary,
                    onPressed: () => ShareHelper.shareText(
                      context,
                      label: 'Learning Content',
                      text:
                          'Learn ATM safety, fraud prevention, and RBI customer rights offline with Cashora ($completedLessons lessons completed).',
                    ),
                  ),
                  CashoraButton(
                    label: 'Share Quiz Achievement',
                    icon: Icons.emoji_events_outlined,
                    variant: CashoraButtonVariant.outline,
                    onPressed: () => ShareHelper.shareText(
                      context,
                      label: 'Quiz Achievement',
                      text:
                          'I scored $bestScore% on the Cashora ATM Safety Quiz! Stay alert and protect your PIN.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const CashoraSectionHeader(
              title: 'Help & How to Use Cashora',
              subtitle: 'Quick guide to every section',
            ),
            const SizedBox(height: 10),
            CashoraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '1. Start on the Home Dashboard for quick actions, daily tips, and global search.\n'
                    '2. Open ATM Safety Basics or the 3-Step Learning Guide to build safe habits.\n'
                    '3. Use ATM Problem Solutions or the Emergency Guide immediately if an issue occurs.\n'
                    '4. Test your knowledge in the Quiz tab and track badges in Progress.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const CashoraSectionHeader(
              title: 'Frequently Asked Questions',
              subtitle: 'Tap any question to expand the answer',
            ),
            const SizedBox(height: 10),
            ..._faqs.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CashoraCard(
                  padding: EdgeInsets.zero,
                  child: ExpansionTile(
                    title: Text(item.q, style: theme.textTheme.titleSmall),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    children: [
                      Text(item.a, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const CashoraSectionHeader(
              title: 'Contact Information',
              subtitle: 'Support & official Indian reporting channels',
            ),
            const SizedBox(height: 10),
            CashoraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Cashora Support'),
                    subtitle: const Text('support@cashora-guide.example'),
                    trailing: IconButton(
                      tooltip: 'Copy support email',
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      onPressed: () => ShareHelper.shareText(
                        context,
                        label: 'Support Email',
                        text: 'support@cashora-guide.example',
                      ),
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.phone_in_talk_outlined,
                      color: AppColors.danger,
                    ),
                    title: const Text('National Cyber Crime Helpline'),
                    subtitle: const Text('1930  •  https://cybercrime.gov.in'),
                    trailing: IconButton(
                      tooltip: 'Copy helpline 1930',
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      onPressed: () => ShareHelper.shareText(
                        context,
                        label: 'Helpline 1930',
                        text: '1930 (https://cybercrime.gov.in)',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
