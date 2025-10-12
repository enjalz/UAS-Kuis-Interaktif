import 'package:flutter/material.dart';

class ActiveQuizzesPage extends StatelessWidget {
  const ActiveQuizzesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kuis Aktif'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.assignment, size: 80, color: Theme.of(context).primaryColor),
              const SizedBox(height: 20),
              Text(
                'Daftar Kuis yang Tersedia',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                'Di sini mahasiswa bisa melihat dan mulai mengerjakan kuis yang diberikan dosen.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  // TODO: Implementasi logika daftar kuis
                  Navigator.pop(context); // Kembali ke dashboard
                },
                child: const Text('Lihat Semua Kuis'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}