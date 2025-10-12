import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/data/dummy_data.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:intl/intl.dart';

class QuizHistoryPage extends StatelessWidget {
  const QuizHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final User? user = ModalRoute.of(context)?.settings.arguments as User?;
    if (user == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('User tidak ditemukan.')));
    }

    final userResults = dummyResults.where((result) => result.userId == user.id).toList();
    userResults.sort((a, b) => b.completionTime.compareTo(a.completionTime));

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Kuis')),
      body: userResults.isEmpty
          ? const Center(
        child: Text(
          'Anda belum mengerjakan kuis apapun.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: userResults.length,
        itemBuilder: (context, index) {
          final result = userResults[index];
          final quiz = dummyQuizzes.firstWhere((q) => q.id == result.quizId);
          final scorePercentage = result.totalObjectiveQuestions > 0
              ? (result.score / result.totalObjectiveQuestions) * 100
              : 0;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: Colors.red.shade100,
                child: Text(
                  '${scorePercentage.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red[800],
                  ),
                ),
              ),
              title: Text(quiz.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                'Dikerjakan pada: ${DateFormat('d MMM yyyy, HH:mm').format(result.completionTime)}',
              ),
              trailing: const Icon(Icons.chevron_right),
              // --- UPDATED: Tambahkan navigasi onTap ---
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/quiz/detail',
                  arguments: {
                    'quiz': quiz,
                    'result': result,
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}