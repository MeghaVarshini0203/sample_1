import 'quiz_models.dart';

/// Supplies ATM safety quiz questions across Beginner, Intermediate, and Advanced levels.
class QuizRepository {
  const QuizRepository();

  List<QuizQuestion> getQuestions(QuizDifficulty difficulty) {
    return _allQuestions.where((q) => q.difficulty == difficulty).toList();
  }

  static const List<QuizQuestion> _allQuestions = [
    // Beginner
    QuizQuestion(
      id: 'q_beg_1',
      difficulty: QuizDifficulty.beginner,
      question: 'What is the safest way to enter your PIN at an ATM keypad?',
      options: [
        'Say the digits softly to confirm',
        'Shield the keypad completely with your free hand',
        'Type quickly without looking at the screen',
        'Ask a friend nearby to watch for cameras',
      ],
      correctIndex: 1,
      explanation:
          'Covering the keypad with your free hand blocks both shoulder surfers and hidden pinhole cameras.',
    ),
    QuizQuestion(
      id: 'q_beg_2',
      difficulty: QuizDifficulty.beginner,
      question: 'Which ATM location is generally safest to use at night?',
      options: [
        'An unlit roadside booth with no cameras',
        'A secluded alley ATM with a broken door',
        'A well-lit bank-branch ATM with security cameras',
        'Any ATM where a stranger offers to hold the door',
      ],
      correctIndex: 2,
      explanation:
          'Well-lit, camera-monitored bank-branch ATMs reduce tampering and personal safety risks.',
    ),
    QuizQuestion(
      id: 'q_beg_3',
      difficulty: QuizDifficulty.beginner,
      question: 'What should you do with your printed ATM receipt?',
      options: [
        'Drop it in the ATM booth trash bin',
        'Leave it on top of the ATM machine',
        'Keep it until you verify your balance, or shred it',
        'Hand it to the security guard outside',
      ],
      correctIndex: 2,
      explanation:
          'Receipts contain partial account and transaction details; keep them for verification or destroy them.',
    ),
    QuizQuestion(
      id: 'q_beg_4',
      difficulty: QuizDifficulty.beginner,
      question: 'Before leaving the ATM booth, what should you always verify?',
      options: [
        'Your card is returned, cash is pocketed, and welcome screen is back',
        'The booth air conditioner is running',
        'The next person in line has entered',
        'Your PIN is written on the receipt',
      ],
      correctIndex: 0,
      explanation:
          'Always retrieve your card, secure your cash discreetly, and press Cancel so the session closes.',
    ),

    // Intermediate
    QuizQuestion(
      id: 'q_int_1',
      difficulty: QuizDifficulty.intermediate,
      question: 'You notice the ATM card slot wobbles slightly when you touch it. What should you do?',
      options: [
        'Push your card in harder so it reads properly',
        'Pull the plastic piece off yourself',
        'Do not insert your card; leave and report the ATM to the bank',
        'Ask the next person in line to try their card first',
      ],
      correctIndex: 2,
      explanation:
          'A loose or protruding card slot can indicate a skimming device. Never insert your card and report it.',
    ),
    QuizQuestion(
      id: 'q_int_2',
      difficulty: QuizDifficulty.intermediate,
      question: 'A stranger inside the booth offers to help when your ATM screen freezes. What is the safest action?',
      options: [
        'Share your PIN so they can restart the session',
        'Hand them your card to check the chip',
        'Decline politely, press Cancel, and contact your bank directly',
        'Let them press buttons while you step back',
      ],
      correctIndex: 2,
      explanation:
          'Unsolicited helpers often use distraction to swap cards or observe PINs. Decline and end the session.',
    ),
    QuizQuestion(
      id: 'q_int_3',
      difficulty: QuizDifficulty.intermediate,
      question: 'You receive an SMS claiming your ATM card is blocked and asking you to click a link and enter your PIN. This is:',
      options: [
        'A standard bank KYC update',
        'A phishing attempt trying to steal credentials',
        'An automatic RBI verification check',
        'Safe if the link uses your bank’s initials',
      ],
      correctIndex: 1,
      explanation:
          'Banks never ask for your PIN, CVV, or OTP through SMS links. Call the official number on your card back.',
    ),
    QuizQuestion(
      id: 'q_int_4',
      difficulty: QuizDifficulty.intermediate,
      question: 'How should you verify whether an ATM transaction debited your account?',
      options: [
        'Check your official banking app or bank SMS alert',
        'Ask a caller who phones you right after',
        'Try withdrawing the same amount twice more',
        'Click a link sent from an unknown mobile number',
      ],
      correctIndex: 0,
      explanation:
          'Always verify balances through your official banking app or registered SMS alerts.',
    ),

    // Advanced
    QuizQuestion(
      id: 'q_adv_1',
      difficulty: QuizDifficulty.advanced,
      question: 'Under RBI’s TAT guidelines, within how many days must a bank auto-reverse a failed ATM debit where cash was not dispensed?',
      options: [
        'T + 15 working days',
        'T + 5 calendar days',
        'T + 30 calendar days',
        'Only after visiting the home branch',
      ],
      correctIndex: 1,
      explanation:
          'RBI mandates auto-reversal within T+5 calendar days, with ₹100/day compensation for delays beyond T+5.',
    ),
    QuizQuestion(
      id: 'q_adv_2',
      difficulty: QuizDifficulty.advanced,
      question: 'Within how many working days of bank communication should you report an unauthorized third-party transaction for zero liability?',
      options: [
        'Within 3 working days',
        'Within 14 working days',
        'Within 30 working days',
        'No reporting timeline applies',
      ],
      correctIndex: 0,
      explanation:
          'Reporting within 3 working days of receiving bank communication qualifies for zero customer liability.',
    ),
    QuizQuestion(
      id: 'q_adv_3',
      difficulty: QuizDifficulty.advanced,
      question: 'Which national helpline number in India should you call immediately for financial/ATM cyber fraud?',
      options: [
        '1000',
        '1930',
        '1800-000',
        '1098',
      ],
      correctIndex: 1,
      explanation:
          '1930 is India’s 24x7 National Cyber Crime Helpline for immediate financial fraud reporting.',
    ),
    QuizQuestion(
      id: 'q_adv_4',
      difficulty: QuizDifficulty.advanced,
      question: 'If your bank fails to resolve an ATM complaint within 30 days, where can you escalate for free redressal?',
      options: [
        'Any local ATM security guard',
        'Social media comment sections',
        'RBI Integrated Ombudsman Scheme (cms.rbi.org.in)',
        'A paid third-party recovery agent',
      ],
      correctIndex: 2,
      explanation:
          'The RBI Integrated Ombudsman Scheme (RB-IOS) provides free, official escalation after 30 days.',
    ),
  ];
}
