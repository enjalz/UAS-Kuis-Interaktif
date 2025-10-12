import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/models/quiz_result.dart';

// --- PENGGUNA ---
List<User> dummyUsers = [
  User(id: 'd1', name: 'Novario Jaya Perdana, S.Kom., M.T.', email: 'novario@untar.ac.id', role: UserRole.dosen),
  User(id: 'm1', name: 'Angel Fransisca Wijaya', email: 'angel_825230065@stu.untar.ac.id', role: UserRole.mahasiswa),
  User(id: 'm2', name: 'Falindo', email: 'falindo@stu.untar.ac.id', role: UserRole.mahasiswa),
  User(id: 'm3', name: 'Brian Hao', email: 'brian@stu.untar.ac.id', role: UserRole.mahasiswa),
];

// --- KUIS ---
List<Quiz> dummyQuizzes = [
  Quiz(
    id: 'q1',
    title: 'Konsep Lanjutan Flutter',
    description: 'Kuis ini mencakup konsep widget, state, dan struktur proyek Flutter.',
    durationInMinutes: 2, // Durasi disesuaikan untuk 5 soal
    dosenId: 'd1',
    questions: [
      // Soal Benar/Salah (1 Soal)
      Question(
        id: 'q1p1',
        text: 'Perintah `setState()` hanya bisa digunakan di dalam `StatelessWidget`.',
        type: QuestionType.trueFalse,
        options: [
          QuizOption(text: 'Benar', isCorrect: false),
          QuizOption(text: 'Salah', isCorrect: true),
        ],
      ),
      // Soal Pilihan Ganda (3 Soal)
      Question(
        id: 'q1p2',
        text: 'Widget apa yang digunakan untuk menumpuk widget di atas satu sama lain?',
        type: QuestionType.multipleChoice,
        options: [
          QuizOption(text: 'Row', isCorrect: false),
          QuizOption(text: 'Column', isCorrect: false),
          QuizOption(text: 'Stack', isCorrect: true),
          QuizOption(text: 'ListView', isCorrect: false),
        ],
      ),
      Question(
        id: 'q1p3',
        text: 'Properti apa yang digunakan untuk menambahkan dekorasi seperti border atau warna pada `Container`?',
        type: QuestionType.multipleChoice,
        options: [
          QuizOption(text: 'decoration', isCorrect: true),
          QuizOption(text: 'child', isCorrect: false),
          QuizOption(text: 'style', isCorrect: false),
          QuizOption(text: 'padding', isCorrect: false),
        ],
      ),
      Question(
        id: 'q1p4',
        text: 'Manakah file utama tempat aplikasi Flutter mulai dieksekusi?',
        type: QuestionType.multipleChoice,
        options: [
          QuizOption(text: 'pubspec.yaml', isCorrect: false),
          QuizOption(text: 'main.dart', isCorrect: true),
          QuizOption(text: 'android/build.gradle', isCorrect: false),
          QuizOption(text: 'App.java', isCorrect: false),
        ],
      ),
      // Soal Esai (1 Soal)
      Question(
        id: 'q1p5',
        text: 'Jelaskan secara singkat fungsi utama dari file `pubspec.yaml` dalam sebuah proyek Flutter.',
        type: QuestionType.essay,
      ),
    ],
  ),
];

// --- HASIL KUIS ---
List<QuizResult> dummyResults = [
  // Hasil Kuis Falindo
  QuizResult(
    quizId: 'q1',
    userId: 'm2', // ID Falindo
    score: 3, // Falindo benar 3 dari 4 soal
    totalObjectiveQuestions: 4, // Total soal (1 TF + 3 PG)
    answers: {
      'q1p1': 1, // Benar (memilih 'Salah')
      'q1p2': 2, // Benar (memilih 'Stack')
      'q1p3': 0, // Benar (memilih 'decoration')
      'q1p4': 0, // Salah (memilih 'pubspec.yaml')
      'q1p5': 'File pubspec.yaml dipakai untuk mengatur dependensi dan aset aplikasi.',
    },
    completionTime: DateTime.now().subtract(const Duration(days: 2, hours: 3)),
  ),
  // Hasil Kuis Brian Hao
  QuizResult(
    quizId: 'q1',
    userId: 'm3', // ID Brian Hao
    score: 3, // Brian benar 3 dari 4 soal
    totalObjectiveQuestions: 4,
    answers: {
      'q1p1': 1, // Benar (memilih 'Salah')
      'q1p2': 2, // Benar (memilih 'Stack')
      'q1p3': 0, // Benar (memilih 'decoration')
      'q1p4': 0, // Salah (memilih 'pubspec.yaml')
      'q1p5': 'Fungsi utama pubspec.yaml adalah untuk manajemen package/dependensi eksternal, mendaftarkan aset seperti gambar dan font, serta mendefinisikan informasi dasar proyek.',
    },
    completionTime: DateTime.now().subtract(const Duration(days: 1, hours: 5)),
  )
];