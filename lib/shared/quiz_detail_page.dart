import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/models/quiz_result.dart'; // Import

class QuizDetailPage extends StatelessWidget {
  const QuizDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final QuizResult result = arguments['result'];
    final Quiz quiz = result.quizSnapshot;

    return Scaffold(
      appBar: AppBar(
        title: Text('Detail: ${quiz.title}'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: quiz.questions.length,
        itemBuilder: (context, index) {
          final question = quiz.questions[index];
          final userAnswer = result.answers[question.id];

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pertanyaan ${index + 1}:',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Text(question.text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
                  const Divider(height: 24, thickness: 1),
                  _buildAnswerSection(context, question, userAnswer),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnswerSection(BuildContext context, Question question, dynamic userAnswer) {
    if (question.type == QuestionType.essay) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Jawaban Mahasiswa (Esai):', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Text(
              userAnswer as String? ?? '(Tidak dijawab)',
              style: const TextStyle(fontSize: 15, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      );
    }

    final correctAnswerIndex = question.options.indexWhere((opt) => opt.isCorrect);
    final userAnswerIndex = userAnswer as int?;

    if (userAnswerIndex == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Jawaban Mahasiswa:', style: TextStyle(fontWeight: FontWeight.bold)),
          Text('(Tidak dijawab)', style: TextStyle(fontSize: 16, color: Colors.red[800])),
          const SizedBox(height: 16),
          const Text('Kunci Jawaban:', style: TextStyle(fontWeight: FontWeight.bold)),
          Text(question.options[correctAnswerIndex].text, style: TextStyle(fontSize: 16, color: Colors.green[800])),
        ],
      );
    }

    final isCorrect = userAnswerIndex == correctAnswerIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Jawaban Mahasiswa:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(
          question.options[userAnswerIndex].text,
          style: TextStyle(
            fontSize: 16,
            color: isCorrect ? Colors.green[800] : Colors.red[800],
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        const Text('Kunci Jawaban:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(
          question.options[correctAnswerIndex].text,
          style: TextStyle(fontSize: 16, color: Colors.green[800]),
        ),
      ],
    );
  }
}