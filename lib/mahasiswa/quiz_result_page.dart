import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart'; // DIPERBAIKI: Tambah import

class QuizResultPage extends StatelessWidget {
  final int score;
  final int totalQuestions;
  final User user;

  const QuizResultPage({
    super.key,
    required this.score,
    required this.totalQuestions,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    double percentage = totalQuestions > 0 ? (score / totalQuestions) * 100 : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Kuis'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Kuis Selesai!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              Text(
                'Skor Soal Objektif Anda:',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                percentage.toStringAsFixed(0), // DIPERBAIKI: Hapus interpolasi
                style: Theme.of(context)
                    .textTheme
                    .displayLarge
                    ?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
              ),
              const SizedBox(height: 10),
              Text(
                'Anda benar $score dari $totalQuestions pertanyaan.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/mahasiswa-dashboard',
                        (route) => false,
                    arguments: user,
                  );
                },
                icon: const Icon(Icons.home),
                label: const Text('Kembali ke Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}