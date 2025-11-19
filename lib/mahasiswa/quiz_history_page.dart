import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/models/quiz_result.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart'; // Import User
import 'package:uts_kuis_interaktif/services/database_helper.dart';

class QuizHistoryPage extends StatelessWidget {
  const QuizHistoryPage({super.key});

  Future<List<Map<String, dynamic>>> _loadHistory(String userId) async {
    final dbHelper = DatabaseHelper();
    final List<QuizResult> results = await dbHelper.getResultsForUser(userId);
    return results.map((result) => {'result': result}).toList();
  }

  @override
  Widget build(BuildContext context) {
    final User? user = ModalRoute.of(context)?.settings.arguments as User?;
    if (user == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('User tidak ditemukan.')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Kuis')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _loadHistory(user.id),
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
                'Anda belum mengerjakan kuis apapun.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final userResults = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: userResults.length,
            itemBuilder: (context, index) {
              final historyData = userResults[index];
              final QuizResult result = historyData['result'];
              final Quiz quiz = result.quizSnapshot;

              final scorePercentage = result.totalObjectiveQuestions > 0
                  ? (result.score / result.totalObjectiveQuestions) * 100 : 0;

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