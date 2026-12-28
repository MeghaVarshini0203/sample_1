/// Decision-making ATM simulation scenario.
class InteractiveScenario {
  const InteractiveScenario({
    required this.id,
    required this.title,
    required this.situation,
    required this.choices,
    required this.bestChoiceIndex,
    required this.feedback,
  });

  final String id;
  final String title;
  final String situation;
  final List<String> choices;
  final int bestChoiceIndex;
  final String feedback;
}

/// Pair of fraud type and its primary warning sign for matching activity.
class FraudMatchPair {
  const FraudMatchPair({
    required this.id,
    required this.fraudType,
    required this.warningSign,
  });

  final String id;
  final String fraudType;
  final String warningSign;
}

/// Practice statement classified as Safe or Unsafe.
class SafetyPracticeItem {
  const SafetyPracticeItem({
    required this.id,
    required this.statement,
    required this.isSafe,
    required this.explanation,
  });

  final String id;
  final String statement;
  final bool isSafe;
  final String explanation;
}

/// Ordered step for the drag-and-drop / reorderable ATM safety sequence activity.
class SequenceStep {
  const SequenceStep({
    required this.order,
    required this.label,
  });

  final int order;
  final String label;
}

const List<InteractiveScenario> interactiveScenarios = [
  InteractiveScenario(
    id: 'sim_stuck_card',
    title: 'Simulation 1: Card Retained at Off-Site ATM',
    situation:
        'At 9:30 PM, an unstaffed roadside ATM does not return your card. A stranger outside offers to call a "technician number" written on the wall.',
    choices: [
      'Call the handwritten number and share your PIN to eject it',
      'Decline help, press Cancel, and immediately hotlist the card via your official bank app',
      'Leave the booth and check back tomorrow afternoon',
    ],
    bestChoiceIndex: 1,
    feedback:
        'Correct! Never trust handwritten numbers or strangers. Block the card immediately through your official bank app or card-back helpline.',
  ),
  InteractiveScenario(
    id: 'sim_no_cash',
    title: 'Simulation 2: Debited Without Cash',
    situation:
        'You requested ₹3,000. You receive an SMS debit alert, but the dispenser shutter stays closed and no cash comes out.',
    choices: [
      'Immediately withdraw ₹3,000 again from the same machine',
      'Wait 30–60s, press Cancel, save the SMS RRN & ATM ID, and track the RBI T+5 auto-reversal',
      'Tap a link in an unknown SMS promising instant refund',
    ],
    bestChoiceIndex: 1,
    feedback:
        'Correct! Avoid repeat attempts on a faulty machine. Under RBI rules, banks must auto-reverse failed ATM debits within T+5 calendar days.',
  ),
  InteractiveScenario(
    id: 'sim_loose_slot',
    title: 'Simulation 3: Loose Card Reader Bezel',
    situation:
        'Before inserting your card, you gently tug the card slot and notice it wobbles slightly with faint tape residue.',
    choices: [
      'Insert your card carefully anyway',
      'Pull the attachment off yourself',
      'Do not insert your card; leave calmly and report the ATM Terminal ID to your bank',
    ],
    bestChoiceIndex: 2,
    feedback:
        'Correct! A loose slot can indicate a skimmer. Do not touch it or insert your card—report the ATM to your bank.',
  ),
];

const List<FraudMatchPair> fraudMatchPairs = [
  FraudMatchPair(
    id: 'm_skimming',
    fraudType: 'Card Skimming',
    warningSign: 'Bulky or wobbly plastic overlay on the card reader slot',
  ),
  FraudMatchPair(
    id: 'm_shoulder',
    fraudType: 'Shoulder Surfing',
    warningSign: 'Someone standing too close behind you watching the keypad',
  ),
  FraudMatchPair(
    id: 'm_trapping',
    fraudType: 'Card Trapping',
    warningSign: 'Card feels tight on entry and fails to eject after Cancel',
  ),
  FraudMatchPair(
    id: 'm_phishing',
    fraudType: 'Phishing / Vishing',
    warningSign: 'Urgent SMS link or caller asking for your OTP or ATM PIN',
  ),
];

const List<SafetyPracticeItem> safetyPracticeItems = [
  SafetyPracticeItem(
    id: 'sp_1',
    statement: 'Shielding the keypad with your free hand even when alone',
    isSafe: true,
    explanation: 'Safe: Blocks hidden pinhole cameras as well as bystanders.',
  ),
  SafetyPracticeItem(
    id: 'sp_2',
    statement: 'Writing your 4-digit PIN inside your phone notes for convenience',
    isSafe: false,
    explanation: 'Unsafe: Unencrypted notes expose your PIN if your phone is lost.',
  ),
  SafetyPracticeItem(
    id: 'sp_3',
    statement: 'Choosing a well-lit bank-branch ATM with visible CCTV',
    isSafe: true,
    explanation: 'Safe: Monitored branch ATMs reduce tampering and personal risk.',
  ),
  SafetyPracticeItem(
    id: 'sp_4',
    statement: 'Letting a helpful bystander press Cancel when your screen freezes',
    isSafe: false,
    explanation: 'Unsafe: Distraction helpers may swap cards or observe your PIN.',
  ),
  SafetyPracticeItem(
    id: 'sp_5',
    statement: 'Using the ATM audio jack and raised dot on key 5 for accessibility',
    isSafe: true,
    explanation: 'Safe: Accessible ATMs support independent, private transactions.',
  ),
];

const List<SequenceStep> correctSafetySequence = [
  SequenceStep(order: 1, label: 'Inspect surroundings, slot, and keypad'),
  SequenceStep(order: 2, label: 'Insert card and shield keypad for PIN'),
  SequenceStep(order: 3, label: 'Collect card and count cash discreetly'),
  SequenceStep(order: 4, label: 'Press Cancel and verify welcome screen'),
];
