class QuizResult {
  final String quizId;
  final String userId;
  final int score; // Skor dari soal objektif
  final int totalObjectiveQuestions;
  final Map<String, dynamic> answers; // <questionId, answer>
  final DateTime completionTime;

  QuizResult({
    required this.quizId,
    required this.userId,
    required this.score,
    required this.totalObjectiveQuestions,
    required this.answers,
    required this.completionTime,
  });
}