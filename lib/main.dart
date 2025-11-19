import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/auth/dosen_login_page.dart';
import 'package:uts_kuis_interaktif/auth/dosen_register_page.dart';
import 'package:uts_kuis_interaktif/auth/mahasiswa_login_page.dart';
import 'package:uts_kuis_interaktif/auth/mahasiswa_register_page.dart';
import 'package:uts_kuis_interaktif/dosen/create_quiz_page.dart';
import 'package:uts_kuis_interaktif/dosen/dosen_dashboard_page.dart';
import 'package:uts_kuis_interaktif/dosen/quiz_statistics_page.dart';
import 'package:uts_kuis_interaktif/landing_page.dart';
import 'package:uts_kuis_interaktif/mahasiswa/book_reference_page.dart'; // Tambah Import
import 'package:uts_kuis_interaktif/mahasiswa/leaderboard_page.dart';
import 'package:uts_kuis_interaktif/mahasiswa/mahasiswa_dashboard_page.dart';
import 'package:uts_kuis_interaktif/mahasiswa/quiz_history_page.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/services/database_helper.dart';
import 'package:uts_kuis_interaktif/shared/quiz_detail_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper().database;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kuis Interaktif',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          primarySwatch: Colors.red,
          primaryColor: const Color(0xFFD32F2F),
          colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.red)
              .copyWith(
            secondary: const Color(0xFFFFC107),
            surface: const Color(0xFFF5F7FA),
          ),
          scaffoldBackgroundColor: const Color(0xFFF5F7FA),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFC62828),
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
              backgroundColor: const Color(0xFFD32F2F),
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
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            labelStyle: TextStyle(color: Colors.grey[800]),
            hintStyle: TextStyle(color: Colors.grey[500]),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade200, width: 1.0),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD32F2F), width: 1.5),
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade200, width: 1.0),
            ),

            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.0),
            ),

            // Border saat error dan fokus
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
          ),
          // ---------------------------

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
          case '/dosen-login':
            return MaterialPageRoute(builder: (_) => const DosenLoginPage());
          case '/dosen-register':
            return MaterialPageRoute(builder: (_) => const DosenRegisterPage());
          case '/mahasiswa-login':
            return MaterialPageRoute(builder: (_) => const MahasiswaLoginPage());
          case '/mahasiswa-register':
            return MaterialPageRoute(builder: (_) => const MahasiswaRegisterPage());

          case '/dosen-dashboard':
            if (args is User) {
              return MaterialPageRoute(builder: (_) => const DosenDashboardPage(), settings: settings);
            }
            break;

          case '/mahasiswa-dashboard':
            if (args is User) {
              return MaterialPageRoute(builder: (_) => const MahasiswaDashboardPage(), settings: settings);
            }
            break;

          case '/dosen/create-quiz':
            return MaterialPageRoute(builder: (_) => const CreateQuizPage(), settings: settings);

          case '/dosen/statistics':
            if (args is Quiz) {
              return MaterialPageRoute(builder: (_) => const QuizStatisticsPage(), settings: settings);
            }
            break;

          case '/mahasiswa/history':
            if (args is User) {
              return MaterialPageRoute(builder: (_) => const QuizHistoryPage(), settings: settings);
            }
            break;

          case '/mahasiswa/leaderboard':
            return MaterialPageRoute(builder: (_) => const LeaderboardPage());

          case '/mahasiswa/books':
            return MaterialPageRoute(builder: (_) => const BookReferencePage());

          case '/quiz/detail':
            if (args is Map<String, dynamic> && args.containsKey('result')) {
              return MaterialPageRoute(builder: (_) => const QuizDetailPage(), settings: settings);
            }
            break;

          default:
            return _errorRoute(settings.name);
        }
        return _errorRoute(settings.name);
      },
    );
  }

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