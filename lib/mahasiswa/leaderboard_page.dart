import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/services/database_helper.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      // --- DIPERBAIKI: Gunakan FutureBuilder ---
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DatabaseHelper().getLeaderboard(), // Ambil data dari DB
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada data leaderboard.'));
          }

          final sortedScores = snapshot.data!;

          return ListView.builder(
            itemCount: sortedScores.length,
            itemBuilder: (context, index) {
              final entry = sortedScores[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: index < 3 ? Colors.amber.shade700 : Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    child: Text('${index + 1}'),
                  ),
                  // 'name' dan 'totalScore' didapat langsung dari query DB
                  title: Text(entry['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Text(
                    '${entry['totalScore']} Poin',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.secondary),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}