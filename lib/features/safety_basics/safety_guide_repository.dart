import 'package:material_ui/material_ui.dart';
import 'safety_guide_model.dart';

/// Supplies the 6 core ATM Safety Basics topics with simple explanations and examples.
class SafetyGuideRepository {
  const SafetyGuideRepository();

  List<SafetyTopic> getTopics() {
    return const [
      SafetyTopic(
        id: 'safety_meaning',
        title: '1. Meaning of ATM Safety',
        summary: 'Protecting your card, PIN, cash, and personal safety at every step.',
        explanation:
            'ATM safety means taking simple precautions before, during, and after using an automated teller machine so neither criminals nor machine faults can compromise your money or personal security.',
        example:
            'Example: Just like locking your front door before leaving home, checking an ATM slot and shielding your PIN takes 5 seconds and prevents almost all common ATM thefts.',
        checklist: [
          'Treat every ATM visit as a quick security routine',
          'Never rush — take time to inspect and verify',
          'Keep your card, PIN, and cash private at all times',
        ],
        icon: Icons.shield_outlined,
      ),
      SafetyTopic(
        id: 'safety_before_visit',
        title: '2. Before Visiting an ATM',
        summary: 'Plan your withdrawal, choose a safe location, and prepare your card.',
        explanation:
            'Good ATM safety starts before you reach the machine. Prefer ATMs attached to busy bank branches or well-lit public areas, know your withdrawal amount in advance, and keep your card ready so you are not searching your wallet in public.',
        example:
            'Example: Instead of using an isolated roadside ATM at 11:00 PM, choose a well-lit bank-branch ATM with security cameras and visible foot traffic.',
        checklist: [
          'Prefer bank-branch or well-lit, camera-monitored ATMs',
          'Check that SMS/app transaction alerts are active on your phone',
          'Have your card ready before approaching the kiosk',
        ],
        icon: Icons.directions_walk_rounded,
      ),
      SafetyTopic(
        id: 'safety_surroundings',
        title: '3. Checking Surroundings',
        summary: 'Stay alert to people nearby and inspect the ATM hardware.',
        explanation:
            'Before inserting your card, look around for anyone standing too close or acting suspiciously. Then inspect the card reader, keypad, and cash dispenser for anything loose, crooked, or taped on.',
        example:
            'Example: If a stranger offers to "help" you use a stuck machine or stands right behind your shoulder, cancel, step back, and leave for another ATM.',
        checklist: [
          'Ensure no one is standing inside your personal space',
          'Gently tug the card slot to check for loose skimmer attachments',
          'Check above the keypad for tiny hidden pinhole cameras',
        ],
        icon: Icons.visibility_outlined,
      ),
      SafetyTopic(
        id: 'safety_pin_privacy',
        title: '4. Protecting PIN Privacy',
        summary: 'Keep your 4-digit PIN secret from eyes and hidden cameras.',
        explanation:
            'Your PIN is the key to your bank account. Always cover the keypad with your free hand when typing your PIN, never say it out loud, and avoid using birthdays or phone numbers.',
        example:
            'Example: Cup your left hand like a roof over the keypad while typing with your right hand—even if a pinhole camera is hidden above the screen, it cannot see your fingers.',
        checklist: [
          'Cover the keypad completely with your free hand',
          'Never write your PIN on your card or store it in plain notes',
          'Change your PIN immediately if you suspect someone saw it',
        ],
        icon: Icons.pin_outlined,
      ),
      SafetyTopic(
        id: 'safety_card_handling',
        title: '5. Safe Card Handling',
        summary: 'Insert, hold, and store your debit card securely.',
        explanation:
            'Keep your card in your sight and control throughout the transaction. Never hand your card to a stranger, and make sure the card you take back from the slot is actually yours.',
        example:
            'Example: Fraudsters sometimes swap cards while distracting a user. Check your name on the card and place it straight into your wallet before counting cash.',
        checklist: [
          'Never hand your card to anyone inside or outside the booth',
          'Wait until the ATM fully returns your card before stepping away',
          'Put your card securely into your wallet immediately',
        ],
        icon: Icons.credit_card_outlined,
      ),
      SafetyTopic(
        id: 'safety_completing_txn',
        title: '6. Completing Transactions Safely',
        summary: 'Verify cash, press Cancel, take your receipt, and leave safely.',
        explanation:
            'Do not leave the ATM as soon as cash appears. Confirm the screen returns to the welcome screen, press Cancel if needed, pocket your cash discreetly, and keep or shred your printed receipt.',
        example:
            'Example: After taking your cash, press the red Cancel button once, verify the welcome screen is back, and put your money away before walking out of the booth.',
        checklist: [
          'Count cash discreetly inside the booth before walking out',
          'Press Cancel and confirm the session has ended on screen',
          'Keep your receipt or destroy it—never leave it in the bin',
        ],
        icon: Icons.task_alt_rounded,
      ),
    ];
  }
}
