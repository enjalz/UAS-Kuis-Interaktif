// Enum untuk tipe pertanyaan
enum QuestionType { multipleChoice, trueFalse, essay }

class QuizOption {
  final String text;
  bool isCorrect;

  QuizOption({required this.text, this.isCorrect = false});
}

class Question {
  final String id;
  final String text;
  final QuestionType type;
  final List<QuizOption> options;

  Question({
    required this.id,
    required this.text,
    required this.type,
    this.options = const [],
  });
}

class Quiz {
  final String id;
  final String title;
  final String description;
  final int durationInMinutes;
  final List<Question> questions;
  final String dosenId;

  Quiz({
    required this.id,
    required this.title,
    required this.description,
    required this.durationInMinutes,
    required this.questions,
    required this.dosenId,
  });
}