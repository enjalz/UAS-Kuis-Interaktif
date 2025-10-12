// lib/dosen/dosen_dashboard_page.dart

import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/data/dummy_data.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/services/auth_service.dart';

class DosenDashboardPage extends StatefulWidget {
  const DosenDashboardPage({super.key});

  @override
  State<DosenDashboardPage> createState() => _DosenDashboardPageState();
}

class _DosenDashboardPageState extends State<DosenDashboardPage> {
  late User user;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    user = ModalRoute.of(context)?.settings.arguments as User;
  }

  void _deleteQuiz(Quiz quizToDelete) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content:
          Text('Apakah Anda yakin ingin menghapus kuis "${quizToDelete.title}"?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Hapus'),
              onPressed: () {
                setState(() {
                  dummyQuizzes.removeWhere((quiz) => quiz.id == quizToDelete.id);
                  dummyResults
                      .removeWhere((result) => result.quizId == quizToDelete.id);
                });
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Kuis berhasil dihapus!'),
                      backgroundColor: Colors.green),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final myQuizzes = dummyQuizzes.where((q) => q.dosenId == user.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Dosen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              AuthService().logout();
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selamat Datang, ${user.name}!',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(color: Colors.red[800]),
            ),
            const SizedBox(height: 8),
            const Text(
              'Kelola kuis dan pantau progres mahasiswa Anda.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Riwayat Kuis Dibuat',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(color: Colors.red[800])),
                ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.pushNamed(context, '/dosen/create-quiz');
                    setState(() {});
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Buat Baru'),
                )
              ],
            ),
            const Divider(height: 20),
            myQuizzes.isEmpty
                ? const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('Anda belum membuat kuis apapun.'),
              ),
            )
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: myQuizzes.length,
              itemBuilder: (context, index) {
                final quiz = myQuizzes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(quiz.title,
                        style:
                        const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        '${quiz.questions.length} Soal, ${quiz.durationInMinutes} Menit'),
                    trailing: IconButton(
                      icon: Icon(Icons.delete_outline,
                          color: Colors.red[700]),
                      onPressed: () => _deleteQuiz(quiz),
                      tooltip: 'Hapus Kuis',
                    ),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/dosen/statistics',
                        arguments: quiz,
                      );
                    },
                  ),
                );
              },
            )
          ],
        ),
      ),
    );
  }
}