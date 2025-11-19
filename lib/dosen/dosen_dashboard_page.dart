import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/services/auth_service.dart';
import 'package:uts_kuis_interaktif/services/database_helper.dart';

class DosenDashboardPage extends StatefulWidget {
  const DosenDashboardPage({super.key});

  @override
  State<DosenDashboardPage> createState() => _DosenDashboardPageState();
}

class _DosenDashboardPageState extends State<DosenDashboardPage> {
  late User user;
  late Future<List<Quiz>> _myQuizzesFuture;
  final dbHelper = DatabaseHelper();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    user = ModalRoute.of(context)!.settings.arguments as User;
    _loadQuizzes();
  }

  void _loadQuizzes() {
    setState(() {
      _myQuizzesFuture = dbHelper.getQuizzesByDosen(user.id);
    });
  }

  void _deleteQuiz(Quiz quizToDelete) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text('Apakah Anda yakin ingin menghapus kuis "${quizToDelete.title}"? Data hasil kuis juga akan terhapus.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Hapus'),
              onPressed: () async {
                await dbHelper.deleteQuiz(quizToDelete.id);
                _loadQuizzes(); // Muat ulang daftar kuis
                if (!mounted) return;
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Kuis berhasil dihapus!'), backgroundColor: Colors.green),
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
            Text('Selamat Datang, ${user.name}!', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.red[800])),
            const SizedBox(height: 8),
            const Text('Kelola kuis dan pantau progres mahasiswa Anda.', style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Riwayat Kuis Dibuat', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red[800])),
                ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.pushNamed(context, '/dosen/create-quiz');
                    _loadQuizzes();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Buat Baru'),
                )
              ],
            ),
            const Divider(height: 20),
            FutureBuilder<List<Quiz>>(
              future: _myQuizzesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text('Anda belum membuat kuis apapun.'),
                    ),
                  );
                }

                final myQuizzes = snapshot.data!;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: myQuizzes.length,
                  itemBuilder: (context, index) {
                    final quiz = myQuizzes[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(quiz.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${quiz.questions.length} Soal, ${quiz.durationInMinutes} Menit'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit_outlined, color: Colors.blue[700]),
                              onPressed: () async {
                                await Navigator.pushNamed(
                                  context,
                                  '/dosen/create-quiz',
                                  arguments: quiz,
                                );
                                _loadQuizzes();
                              },
                              tooltip: 'Edit Kuis',
                            ),
                            IconButton(
                              icon: Icon(Icons.delete_outline, color: Colors.red[700]),
                              onPressed: () => _deleteQuiz(quiz),
                              tooltip: 'Hapus Kuis',
                            ),
                          ],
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
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}