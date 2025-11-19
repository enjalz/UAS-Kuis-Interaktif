import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/models/quiz_result.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/services/database_helper.dart';

class QuizStatisticsPage extends StatelessWidget {
  const QuizStatisticsPage({super.key});

  Future<List<Map<String, dynamic>>> _loadResults(String quizId) async {
    final dbHelper = DatabaseHelper();
    final List<QuizResult> results = await dbHelper.getResultsForQuiz(quizId);
    final List<Map<String, dynamic>> detailedResults = [];

    for (var result in results) {
      final user = await dbHelper.getUserById(result.userId);
      detailedResults.add({
        'result': result,
        'user': user ?? User(id: '', name: 'Mahasiswa Dihapus', email: '', role: UserRole.mahasiswa),
      });
    }
    return detailedResults;
  }

  @override
  Widget build(BuildContext context) {
    final Quiz? quiz = ModalRoute.of(context)?.settings.arguments as Quiz?;
    if (quiz == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Kuis tidak ditemukan.')));
    }

    return Scaffold(
      appBar: AppBar(title: Text('Hasil: ${quiz.title}')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _loadResults(quiz.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada mahasiswa yang mengerjakan kuis ini.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final quizResults = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: quizResults.length,
            itemBuilder: (context, index) {
              final resultData = quizResults[index];
              final QuizResult result = resultData['result'];
              final User student = resultData['user'];

              final scorePercentage = result.totalObjectiveQuestions > 0
                  ? (result.score / result.totalObjectiveQuestions) * 100
                  : 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.red.shade100,
                    child: Text(
                      '${scorePercentage.toStringAsFixed(0)}',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red[800]),
                    ),
                  ),
                  title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Skor Objektif: ${result.score} / ${result.totalObjectiveQuestions}'),
                      Text('Waktu: ${DateFormat('d MMM y, HH:mm').format(result.completionTime)}'),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/quiz/detail',
                      arguments: {
                        'result': result,
                      },
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}