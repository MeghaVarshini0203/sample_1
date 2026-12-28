import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_icons.dart';

/// Data model for a single Cashora onboarding slide.
class OnboardingSlide {
  const OnboardingSlide({
    required this.title,
    required this.description,
    required this.highlights,
    required this.icon,
  });

  final String title;
  final String description;
  final List<String> highlights;
  final IconData icon;
}

const List<OnboardingSlide> cashoraOnboardingSlides = [
  OnboardingSlide(
    title: 'ATM Safety First',
    description:
        'Follow simple physical and PIN-shielding habits every time you use an ATM.',
    highlights: [
      'Choose well-lit ATMs in secure locations',
      'Shield the keypad with your hand while entering your PIN',
      'Inspect the card slot and keypad before inserting your card',
    ],
    icon: AppIcons.safety,
  ),
  OnboardingSlide(
    title: 'Stop ATM Fraud',
    description:
        'Recognize tampering, skimmers, and social engineering before a loss happens.',
    highlights: [
      'Spot loose card readers, hidden pinhole cameras, or cash traps',
      'Never accept help from strangers inside the ATM cabin',
      'Enable instant SMS/app transaction alerts for every withdrawal',
    ],
    icon: AppIcons.fraud,
  ),
  OnboardingSlide(
    title: 'Know Your Customer Rights',
    description:
        'Stay calm during failed transactions and recover funds using official rules.',
    highlights: [
      'Zero-liability & limited-liability protections on timely reporting',
      'Mandatory bank turnaround timelines for failed ATM debits',
      'Quick access to emergency card-blocking and escalation steps',
    ],
    icon: AppIcons.rights,
  ),
];
