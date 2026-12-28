/// Difficulty levels available in Cashora's ATM safety quiz.
enum QuizDifficulty {
  beginner('Beginner', 'Core physical and PIN safety habits'),
  intermediate('Intermediate', 'Spotting fraud, skimmers, and social tricks'),
  advanced('Advanced', 'RBI customer rights, disputes, and emergencies');

  const QuizDifficulty(this.label, this.description);

  final String label;
  final String description;
}

/// Multiple-choice ATM safety question with 4 options and explanation.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.difficulty,
  });

  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final QuizDifficulty difficulty;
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
  });

  final QuizDifficulty difficulty;
  final List<QuizAnswerRecord> records;
  final int score;
  final int total;
  final int percentage;

  int get incorrectCount => total - score;
  bool get passed => percentage >= 60;
}
