import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/data/dummy_data.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Logika sederhana untuk leaderboard: Hitung total skor dari semua kuis
    final scores = <String, int>{};
    for (var result in dummyResults) {
      final user = dummyUsers.firstWhere((u) => u.id == result.userId);
      scores.update(user.name, (value) => value + result.score, ifAbsent: () => result.score);
    }

    final sortedScores = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: ListView.builder(
        itemCount: sortedScores.length,
        itemBuilder: (context, index) {
          final entry = sortedScores[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                child: Text('${index + 1}'),
                backgroundColor: index < 3 ? Colors.amber : Colors.blue,
              ),
              title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
              trailing: Text('${entry.value} Poin', style: const TextStyle(fontSize: 16)),
            ),
          );
        },
      ),
    );
  }
}