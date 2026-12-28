/// Difficulty levels available in Cashora's ATM safety quiz.
enum QuizDifficulty {
  beginner('Beginner', 'Core physical and PIN safety habits'),
  intermediate('Intermediate', 'Spotting fraud, skimmers, and social tricks'),
  advanced('Advanced', 'RBI customer rights, disputes, and emergencies');

  const QuizDifficulty(this.label, this.description);

  final String label;
  final String description;
}

/// Topic categories for topic-wise quizzes and weak-topic analytics.
enum QuizTopic {
  cardSafety('ATM Card Safety'),
  pinProtection('PIN Protection'),
  skimmingFraud('Skimming & Fraud'),
  cashAndFailures('Cash & Failed Txns'),
  customerRights('Customer Rights'),
  digitalAndEmergency('Digital & Emergency');

  const QuizTopic(this.label);

  final String label;
}

/// Format of a quiz question.
enum QuizQuestionType {
  multipleChoice('Multiple Choice'),
  trueFalse('True / False'),
  scenario('Scenario');

  const QuizQuestionType(this.label);

  final String label;
}

/// Quiz question with options, validation index, explanation, topic, and type.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.difficulty,
    this.topic = QuizTopic.cardSafety,
    this.type = QuizQuestionType.multipleChoice,
  });

  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final QuizDifficulty difficulty;
  final QuizTopic topic;
  final QuizQuestionType type;
}

/// Stores a user's selected answer for a single question.
class QuizAnswerRecord {
  const QuizAnswerRecord({
    required this.question,
    required this.selectedIndex,
  });

  final QuizQuestion question;
  final int selectedIndex;

  bool get isCorrect => selectedIndex == question.correctIndex;
}

/// Aggregated result of a completed quiz session.
class QuizResultSummary {
  const QuizResultSummary({
    required this.difficulty,
    required this.records,
    required this.score,
    required this.total,
    required this.percentage,
    this.modeLabel,
    this.elapsedSeconds,
  });

  final QuizDifficulty difficulty;
  final List<QuizAnswerRecord> records;
  final int score;
  final int total;
  final int percentage;
  final String? modeLabel;
  final int? elapsedSeconds;

  int get incorrectCount => total - score;
  bool get passed => percentage >= 60;
  List<QuizQuestion> get incorrectQuestions =>
      records.where((r) => !r.isCorrect).map((r) => r.question).toList();
}
