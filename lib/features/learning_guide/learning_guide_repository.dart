import 'package:material_ui/material_ui.dart';
import 'learning_stage_model.dart';

/// Supplies the 3-stage illustrated ATM learning workflow.
class LearningGuideRepository {
  const LearningGuideRepository();

  List<LearningStage> getStages() {
    return const [
      LearningStage(
        id: 'learning_guide_before',
        stepNumber: 1,
        stageLabel: 'Stage 1 of 3',
        title: 'Before Using ATM',
        summary: 'Inspect the kiosk location, surroundings, and card slot before inserting your card.',
        steps: [
          'Choose a well-lit, camera-monitored ATM—ideally attached to a bank branch.',
          'Check that nobody is standing too close or loitering near the booth.',
          'Inspect the card reader and keypad for loose attachments, tape, or odd trims.',
          'Have your debit card ready in hand before approaching the terminal.',
        ],
        illustrationIcon: Icons.location_city_rounded,
        accentIcon: Icons.visibility_rounded,
      ),
      LearningStage(
        id: 'learning_guide_during',
        stepNumber: 2,
        stageLabel: 'Stage 2 of 3',
        title: 'During ATM Use',
        summary: 'Protect your PIN, ignore unsolicited help, and keep your eyes on the screen.',
        steps: [
          'Shield the keypad completely with your free hand while entering your PIN.',
          'Never accept help from strangers if the screen freezes or a card jams.',
          'Double-check the withdrawal amount before confirming on screen.',
          'Wait patiently if the dispenser takes a few seconds—never walk away mid-session.',
        ],
        illustrationIcon: Icons.pin_rounded,
        accentIcon: Icons.pan_tool_alt_rounded,
      ),
      LearningStage(
        id: 'learning_guide_after',
        stepNumber: 3,
        stageLabel: 'Stage 3 of 3',
        title: 'After Completing Transaction',
        summary: 'Verify your card and cash, end the session, and keep your receipt safe.',
        steps: [
          'Retrieve your debit card first and verify it has your name on it.',
          'Count your cash discreetly inside the booth and place it in your wallet/pocket.',
          'Press Cancel and confirm the ATM returns to the welcome screen.',
          'Keep your printed receipt or shred it; verify the SMS debit alert matches.',
        ],
        illustrationIcon: Icons.task_alt_rounded,
        accentIcon: Icons.receipt_long_rounded,
      ),
    ];
  }
}
