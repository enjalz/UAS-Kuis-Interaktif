import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/auth/dosen_login_page.dart';
import 'package:uts_kuis_interaktif/auth/dosen_register_page.dart';
import 'package:uts_kuis_interaktif/auth/mahasiswa_login_page.dart';
import 'package:uts_kuis_interaktif/auth/mahasiswa_register_page.dart';
import 'package:uts_kuis_interaktif/dosen/create_quiz_page.dart';
import 'package:uts_kuis_interaktif/dosen/dosen_dashboard_page.dart';
import 'package:uts_kuis_interaktif/dosen/quiz_statistics_page.dart';
import 'package:uts_kuis_interaktif/landing_page.dart';
import 'package:uts_kuis_interaktif/mahasiswa/leaderboard_page.dart';
import 'package:uts_kuis_interaktif/mahasiswa/mahasiswa_dashboard_page.dart';
import 'package:uts_kuis_interaktif/mahasiswa/quiz_history_page.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/shared/quiz_detail_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kuis Interaktif',
      debugShowCheckedModeBanner: false, // Menghilangkan banner debug
      theme: ThemeData(
          primarySwatch: Colors.red,
          primaryColor: const Color(0xFFD32F2F), // Merah yang lebih pekat
          colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.red)
              .copyWith(
            secondary: const Color(0xFFFFC107), // Amber sebagai aksen
            background: const Color(0xFFF5F7FA),
          ),
          scaffoldBackgroundColor: const Color(0xFFF5F7FA),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFC62828), // Merah gelap untuk AppBar
            foregroundColor: Colors.white,
            elevation: 2,
            centerTitle: true,
            titleTextStyle: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F), // Warna tombol utama
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            labelStyle: TextStyle(color: Colors.grey[800]),
            hintStyle: TextStyle(color: Colors.grey[500]),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD32F2F), width: 2),
            ),
          ),
          cardTheme: CardThemeData(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: Colors.white,
          ),
          textTheme: const TextTheme(
            headlineMedium: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF333333)),
            titleLarge: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF333333)),
          )
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final args = settings.arguments;

        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const LandingPage());

        // --- Rute Autentikasi ---
          case '/dosen-login':
            return MaterialPageRoute(builder: (_) => const DosenLoginPage());
          case '/dosen-register':
            return MaterialPageRoute(builder: (_) => const DosenRegisterPage());
          case '/mahasiswa-login':
            return MaterialPageRoute(builder: (_) => const MahasiswaLoginPage());
          case '/mahasiswa-register':
            return MaterialPageRoute(builder: (_) => const MahasiswaRegisterPage());

        // --- Rute Dashboard (dengan validasi argumen) ---
          case '/dosen-dashboard':
            if (args is User) {
              return MaterialPageRoute(
                builder: (_) => const DosenDashboardPage(),
                settings: settings, // Meneruskan argumen
              );
            }
            return _errorRoute(settings.name);

          case '/mahasiswa-dashboard':
            if (args is User) {
              return MaterialPageRoute(
                builder: (_) => const MahasiswaDashboardPage(),
                settings: settings, // Meneruskan argumen
              );
            }
            return _errorRoute(settings.name);

        // --- Rute Fitur Dosen ---
          case '/dosen/create-quiz':
            return MaterialPageRoute(builder: (_) => const CreateQuizPage());
          case '/dosen/statistics':
            if (args is Quiz) {
              return MaterialPageRoute(builder: (_) => const QuizStatisticsPage(), settings: settings);
            }
            return _errorRoute(settings.name);

        // --- Rute Fitur Mahasiswa ---
          case '/mahasiswa/history':
            if (args is User) {
              return MaterialPageRoute(builder: (_) => const QuizHistoryPage(), settings: settings);
            }
            return _errorRoute(settings.name);
          case '/mahasiswa/leaderboard':
            return MaterialPageRoute(builder: (_) => const LeaderboardPage());

        // --- Rute Bersama (Shared) ---
          case '/quiz/detail':
            if (args is Map<String, dynamic>) {
              return MaterialPageRoute(builder: (_) => const QuizDetailPage(), settings: settings);
            }
            return _errorRoute(settings.name);

        // Rute default jika tidak ada yang cocok
          default:
            return _errorRoute(settings.name);
        }
      },
    );
  }

  // Helper method untuk membuat halaman error yang konsisten
  MaterialPageRoute _errorRoute(String? routeName) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Text(
            'Halaman tidak ditemukan atau argumen salah untuk rute: $routeName',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}