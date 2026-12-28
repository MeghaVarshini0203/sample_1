import 'dart:math';
import 'quiz_models.dart';
import 'quiz_question_bank.dart';

/// Supplies 108 ATM safety quiz questions across difficulties, topics,
/// daily/random/timed/final modes, search, and weak-topic recommendations.
class QuizRepository {
  const QuizRepository();

  /// Returns the 4 core 4-option questions for a given [difficulty].
  List<QuizQuestion> getQuestions(QuizDifficulty difficulty) {
    return _coreQuestions.where((q) => q.difficulty == difficulty).toList();
  }

  /// Returns the complete 108-question bank.
  List<QuizQuestion> getAllQuestions() {
    return [..._coreQuestions, ...extendedQuizQuestions];
  }

  /// Returns all questions matching [topic].
  List<QuizQuestion> getQuestionsByTopic(QuizTopic topic) {
    return getAllQuestions().where((q) => q.topic == topic).toList();
  }

  /// Returns a randomized revision quiz of [count] questions.
  List<QuizQuestion> getRandomQuiz({int count = 10, int? seed}) {
    final pool = List<QuizQuestion>.from(getAllQuestions());
    pool.shuffle(Random(seed));
    return pool.take(count.clamp(1, pool.length)).toList();
  }

  /// Returns a deterministic daily quiz seeded by today's calendar date.
  List<QuizQuestion> getDailyQuiz({int count = 5}) {
    final now = DateTime.now();
    final seed = now.year * 10000 + now.month * 100 + now.day;
    return getRandomQuiz(count: count, seed: seed);
  }

  /// Returns a balanced final ATM safety assessment across all topics.
  List<QuizQuestion> getFinalAssessment({int count = 15}) {
    final pool = <QuizQuestion>[];
    for (final topic in QuizTopic.values) {
      final topicQuestions = getQuestionsByTopic(topic);
      if (topicQuestions.isNotEmpty) {
        pool.addAll(topicQuestions.take(3));
      }
    }
    return pool.take(count.clamp(1, pool.length)).toList();
  }

  /// Searches the 108-question bank by keyword, topic, or explanation.
  List<QuizQuestion> searchQuestions(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return getAllQuestions().where((item) {
      return item.question.toLowerCase().contains(q) ||
          item.explanation.toLowerCase().contains(q) ||
          item.topic.label.toLowerCase().contains(q);
    }).toList();
  }

  /// Identifies the weakest [QuizTopic] from stored per-topic accuracy.
  QuizTopic getWeakestTopic(
    Map<String, ({int correct, int total})> accuracy,
  ) {
    if (accuracy.isEmpty) return QuizTopic.pinProtection;
    QuizTopic? weakestAttempted;
    double lowestRate = 1.0;
    for (final topic in QuizTopic.values) {
      final stats = accuracy[topic.name];
      if (stats != null && stats.total > 0) {
        final rate = stats.correct / stats.total;
        if (rate < lowestRate) {
          lowestRate = rate;
          weakestAttempted = topic;
        }
      }
    }
    if (weakestAttempted != null) return weakestAttempted;
    for (final topic in QuizTopic.values) {
      final stats = accuracy[topic.name];
      if (stats == null || stats.total == 0) return topic;
    }
    return QuizTopic.values.first;
  }

  static const List<QuizQuestion> _coreQuestions = [
    // Beginner
    QuizQuestion(
      id: 'q_beg_1',
      difficulty: QuizDifficulty.beginner,
      topic: QuizTopic.pinProtection,
      type: QuizQuestionType.multipleChoice,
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
      topic: QuizTopic.cardSafety,
      type: QuizQuestionType.multipleChoice,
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
      topic: QuizTopic.cashAndFailures,
      type: QuizQuestionType.multipleChoice,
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
      topic: QuizTopic.cashAndFailures,
      type: QuizQuestionType.multipleChoice,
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
      topic: QuizTopic.skimmingFraud,
      type: QuizQuestionType.multipleChoice,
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
      topic: QuizTopic.skimmingFraud,
      type: QuizQuestionType.multipleChoice,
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
      topic: QuizTopic.digitalAndEmergency,
      type: QuizQuestionType.multipleChoice,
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
      topic: QuizTopic.cashAndFailures,
      type: QuizQuestionType.multipleChoice,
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
      topic: QuizTopic.customerRights,
      type: QuizQuestionType.multipleChoice,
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
      topic: QuizTopic.customerRights,
      type: QuizQuestionType.multipleChoice,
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
      topic: QuizTopic.digitalAndEmergency,
      type: QuizQuestionType.multipleChoice,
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
      topic: QuizTopic.customerRights,
      type: QuizQuestionType.multipleChoice,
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
