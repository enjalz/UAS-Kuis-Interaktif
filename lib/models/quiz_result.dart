import 'dart:convert';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';

class QuizResult {
  final Quiz quizSnapshot;
  final String userId;
  final int score;
  final int totalObjectiveQuestions;
  final Map<String, dynamic> answers;
  final DateTime completionTime;

  QuizResult({
    required this.quizSnapshot,
    required this.userId,
    required this.score,
    required this.totalObjectiveQuestions,
    required this.answers,
    required this.completionTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'quizSnapshot': json.encode(quizSnapshot.toJson()),
      'quizId': quizSnapshot.id,
      'userId': userId,
      'score': score,
      'totalObjectiveQuestions': totalObjectiveQuestions,
      'answers': json.encode(answers),
      'completionTime': completionTime.toIso8601String(),
    };
  }

  factory QuizResult.fromMap(Map<String, dynamic> map) {
    return QuizResult(
      quizSnapshot: Quiz.fromJson(json.decode(map['quizSnapshot'])),
      userId: map['userId'],
      score: map['score'],
      totalObjectiveQuestions: map['totalObjectiveQuestions'],
      answers: json.decode(map['answers']),
      completionTime: DateTime.parse(map['completionTime']),
    );
  }
}