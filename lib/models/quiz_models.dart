import 'dart:convert';

enum QuestionType { multipleChoice, trueFalse, essay }

// =======================================================
// QUIZ OPTION
// =======================================================
class QuizOption {
  final String text;
  final bool isCorrect;

  QuizOption({
    required this.text,
    this.isCorrect = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'isCorrect': isCorrect,
    };
  }

  factory QuizOption.fromMap(Map<String, dynamic> map) {
    return QuizOption(
      text: map['text'] as String,
      isCorrect: map['isCorrect'] as bool,
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory QuizOption.fromJson(Map<String, dynamic> json) {
    return QuizOption.fromMap(json);
  }
}

// =======================================================
// QUESTION
// =======================================================
class Question {
  final String id;
  final String? quizId;
  final String text;
  final QuestionType type;
  final List<QuizOption> options;

  Question({
    required this.id,
    this.quizId,
    required this.text,
    required this.type,
    this.options = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'quizId': quizId,
      'text': text,
      'type': type.name,
      'options': json.encode(
        options.map((opt) => opt.toMap()).toList(),
      ),
    };
  }

  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      id: map['id'],
      quizId: map['quizId'],
      text: map['text'],
      type: QuestionType.values.firstWhere(
            (e) => e.name == map['type'],
      ),
      options: (json.decode(map['options']) as List)
          .map((opt) => QuizOption.fromMap(opt))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quizId': quizId,
      'text': text,
      'type': type.name,
      'options': options.map((opt) => opt.toJson()).toList(),
    };
  }

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      quizId: json['quizId'],
      text: json['text'],
      type: QuestionType.values.firstWhere(
            (e) => e.name == json['type'],
      ),
      options: (json['options'] as List)
          .map((opt) => QuizOption.fromJson(opt))
          .toList(),
    );
  }
}

// =======================================================
// QUIZ
// =======================================================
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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'durationInMinutes': durationInMinutes,
      'dosenId': dosenId,
    };
  }

  factory Quiz.fromMap(
      Map<String, dynamic> map,
      List<Question> questions,
      ) {
    return Quiz(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      durationInMinutes: map['durationInMinutes'],
      dosenId: map['dosenId'],
      questions: questions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'durationInMinutes': durationInMinutes,
      'dosenId': dosenId,
      'questions': questions.map((q) => q.toJson()).toList(),
    };
  }

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      durationInMinutes: json['durationInMinutes'],
      dosenId: json['dosenId'],
      questions: (json['questions'] as List)
          .map((q) => Question.fromJson(q))
          .toList(),
    );
  }
}
