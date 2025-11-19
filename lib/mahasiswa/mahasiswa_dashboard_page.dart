import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/mahasiswa/quiz_taking_page.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/services/api_service.dart';
import 'package:uts_kuis_interaktif/services/auth_service.dart';
import 'package:uts_kuis_interaktif/services/database_helper.dart';
import 'package:uts_kuis_interaktif/widgets/dashboard_card.dart';
import 'package:uts_kuis_interaktif/widgets/quiz_list_card.dart';

class MahasiswaDashboardPage extends StatefulWidget {
  const MahasiswaDashboardPage({super.key});

  @override
  State<MahasiswaDashboardPage> createState() => _MahasiswaDashboardPageState();
}

class _MahasiswaDashboardPageState extends State<MahasiswaDashboardPage> {
  late User user;
  late Future<List<Quiz>> _quizzesFuture;
  late Future<Set<String>> _completedQuizIdsFuture;
  late Future<String> _quoteFuture;
  final dbHelper = DatabaseHelper();
  final apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _quoteFuture = apiService.getQuoteOfTheDay();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    user = ModalRoute.of(context)!.settings.arguments as User;
    _loadData();
  }

  void _loadData() {
    setState(() {
      _quizzesFuture = dbHelper.getAllQuizzes();
      _completedQuizIdsFuture = dbHelper.getCompletedQuizIds(user.id);
    });
  }

  void _refreshQuote() {
    setState(() {
      _quoteFuture = apiService.getQuoteOfTheDay();
    });
  }

  Widget _buildQuoteCard() {
    // ... (Kode _buildQuoteCard tetap sama seperti sebelumnya)
    return FutureBuilder<String>(
      future: _quoteFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Card(
            color: Colors.amber.shade50,
            child: const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return Card(
            color: Colors.red.shade50,
            child: ListTile(
              title: const Text('Gagal memuat kutipan.', style: TextStyle(color: Colors.red)),
              trailing: IconButton(
                icon: const Icon(Icons.refresh, color: Colors.red),
                onPressed: _refreshQuote,
              ),
            ),
          );
        }
        return Card(
          color: Colors.amber.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Kutipan Hari Ini', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber.shade900)),
                    InkWell(
                      onTap: _refreshQuote,
                      child: Icon(Icons.refresh, size: 18, color: Colors.amber.shade900),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Text(snapshot.data!, style: const TextStyle(fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
            Text('Halo, ${user.name}!', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.red[800])),
            const SizedBox(height: 8),
            const Text('Ayo kerjakan kuis dan tingkatkan pengetahuanmu.', style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 20),
            _buildQuoteCard(),
            const SizedBox(height: 30),
            Text('Kuis Aktif untuk Anda', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red[800])),
            const SizedBox(height: 15),

            FutureBuilder<Map<String, dynamic>>(
              future: _loadQuizAndCompletionData(),
              builder: (context, snapshot) {
                // ... (Kode FutureBuilder sama seperti sebelumnya)
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || (snapshot.data!['quizzes'] as List).isEmpty) {
                  return const Center(child: Text('Tidak ada kuis aktif saat ini.'));
                }

                final List<Quiz> quizzes = snapshot.data!['quizzes'];
                final Set<String> completedIds = snapshot.data!['completedIds'];
                final Map<String, User> dosenMap = snapshot.data!['dosenMap'];

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: quizzes.length,
                  itemBuilder: (context, index) {
                    final quiz = quizzes[index];
                    final dosenName = dosenMap[quiz.dosenId]?.name ?? 'N/A';
                    final bool isCompleted = completedIds.contains(quiz.id);

                    return QuizListCard(
                      title: quiz.title,
                      dosen: dosenName,
                      info: '${quiz.questions.length} Soal, ${quiz.durationInMinutes} Menit',
                      isCompleted: isCompleted,
                      onTap: () async {
                        await Navigator.push(context, MaterialPageRoute(
                          builder: (context) => QuizTakingPage(quiz: quiz, user: user),
                        ));
                        _loadData();
                      },
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 30),
            Text('Fitur Lainnya', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red[800])),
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
                  onTap: () => Navigator.pushNamed(context, '/mahasiswa/history', arguments: user),
                ),
                DashboardCard(
                  title: 'Leaderboard',
                  icon: Icons.leaderboard,
                  description: 'Lihat peringkatmu.',
                  color: Colors.red.shade100,
                  iconColor: Colors.red.shade700,
                  onTap: () => Navigator.pushNamed(context, '/mahasiswa/leaderboard'),
                ),

                DashboardCard(
                  title: 'Referensi Buku',
                  icon: Icons.menu_book,
                  description: 'Cari referensi buku kuliah.',
                  color: Colors.blue.shade100,
                  iconColor: Colors.blue.shade700,
                  onTap: () => Navigator.pushNamed(context, '/mahasiswa/books'),
                ),
                // ----------------------------------
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> _loadQuizAndCompletionData() async {
    final quizzes = await _quizzesFuture;
    final completedIds = await _completedQuizIdsFuture;

    Map<String, User> dosenMap = {};
    for (var quiz in quizzes) {
      if (!dosenMap.containsKey(quiz.dosenId)) {
        final dosen = await dbHelper.getUserById(quiz.dosenId);
        if (dosen != null) {
          dosenMap[quiz.dosenId] = dosen;
        }
      }
    }
    return {'quizzes': quizzes, 'completedIds': completedIds, 'dosenMap': dosenMap};
  }
}