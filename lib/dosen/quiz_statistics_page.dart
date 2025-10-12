import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uts_kuis_interaktif/data/dummy_data.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';

class QuizStatisticsPage extends StatelessWidget {
  const QuizStatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Quiz? quiz = ModalRoute.of(context)?.settings.arguments as Quiz?;
    if (quiz == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Kuis tidak ditemukan.')));
    }

    final quizResults = dummyResults.where((result) => result.quizId == quiz.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Hasil: ${quiz.title}'),
      ),
      body: quizResults.isEmpty
          ? const Center(
        child: Text(
          'Belum ada mahasiswa yang mengerjakan kuis ini.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: quizResults.length,
        itemBuilder: (context, index) {
          final result = quizResults[index];
          final student = dummyUsers.firstWhere(
                (user) => user.id == result.userId,
            orElse: () => User(id: '', name: 'Mahasiswa Dihapus', email: '', role: UserRole.mahasiswa),
          );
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