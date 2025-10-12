// lib/mahasiswa/mahasiswa_dashboard_page.dart

import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/data/dummy_data.dart';
import 'package:uts_kuis_interaktif/mahasiswa/quiz_taking_page.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/services/auth_service.dart';
import 'package:uts_kuis_interaktif/widgets/dashboard_card.dart';
import 'package:uts_kuis_interaktif/widgets/quiz_list_card.dart';

class MahasiswaDashboardPage extends StatelessWidget {
  const MahasiswaDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final User? user = ModalRoute.of(context)?.settings.arguments as User?;
    if (user == null) {
      return Scaffold(
          body: Center(child: Text('Error: User data not found.')));
    }

    final completedQuizIds = dummyResults
        .where((result) => result.userId == user.id)
        .map((result) => result.quizId)
        .toSet();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Mahasiswa'),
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
              'Halo, ${user.name}!',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(color: Colors.red[800]),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ayo kerjakan kuis dan tingkatkan pengetahuanmu.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            Text(
              'Kuis Aktif untuk Anda',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: Colors.red[800]),
            ),
            const SizedBox(height: 15),
            dummyQuizzes.isEmpty
                ? const Center(child: Text('Tidak ada kuis aktif saat ini.'))
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: dummyQuizzes.length,
              itemBuilder: (context, index) {
                final quiz = dummyQuizzes[index];
                final dosenUser = dummyUsers.firstWhere(
                      (u) => u.id == quiz.dosenId,
                  orElse: () => User(
                      id: '',
                      name: 'N/A',
                      email: '',
                      role: UserRole.dosen),
                );
                final bool isCompleted = completedQuizIds.contains(quiz.id);

                return QuizListCard(
                  title: quiz.title,
                  dosen: dosenUser.name,
                  info:
                  '${quiz.questions.length} Soal, ${quiz.durationInMinutes} Menit',
                  isCompleted: isCompleted,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              QuizTakingPage(quiz: quiz, user: user),
                        ));
                  },
                );
              },
            ),
            const SizedBox(height: 30),
            Text(
              'Fitur Lainnya',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: Colors.red[800]),
            ),
            const SizedBox(height: 15),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: 0.9,
              children: [
                DashboardCard(
                  title: 'Riwayat Kuis',
                  icon: Icons.history_edu,
                  description: 'Lihat skor dan pembahasan kuis.',
                  color: Colors.orange.shade100,
                  iconColor: Colors.orange.shade700,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/mahasiswa/history',
                      arguments: user,
                    );
                  },
                ),
                DashboardCard(
                  title: 'Leaderboard',
                  icon: Icons.leaderboard,
                  description: 'Lihat peringkatmu.',
                  color: Colors.red.shade100,
                  iconColor: Colors.red.shade700,
                  onTap: () =>
                      Navigator.pushNamed(context, '/mahasiswa/leaderboard'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}