import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/models/quiz_result.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'quiz_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      // --- TAMBAHKAN INI: Aktifkan Foreign Keys ---
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        role TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE quizzes(
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        durationInMinutes INTEGER NOT NULL,
        dosenId TEXT NOT NULL,
        FOREIGN KEY (dosenId) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE questions(
        id TEXT PRIMARY KEY,
        quizId TEXT NOT NULL,
        text TEXT NOT NULL,
        type TEXT NOT NULL,
        options TEXT,
        FOREIGN KEY (quizId) REFERENCES quizzes(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE results(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        quizSnapshot TEXT NOT NULL,
        quizId TEXT NOT NULL,
        userId TEXT NOT NULL,
        score INTEGER NOT NULL,
        totalObjectiveQuestions INTEGER NOT NULL,
        answers TEXT NOT NULL,
        completionTime TEXT NOT NULL,
        FOREIGN KEY (quizId) REFERENCES quizzes(id) ON DELETE CASCADE,
        FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');
  }

  // --- User Methods ---
  Future<void> insertUser(User user) async {
    final db = await database;
    await db.insert('users', user.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (maps.isNotEmpty) return User.fromMap(maps.first);
    return null;
  }

  Future<User?> getUserById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return User.fromMap(maps.first);
    return null;
  }

  // --- Quiz Methods ---
  Future<void> insertQuizWithQuestions(Quiz quiz) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('quizzes', quiz.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      for (var question in quiz.questions) {
        await txn.insert('questions', question.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<void> updateQuizWithQuestions(Quiz quiz) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update('quizzes', quiz.toMap(), where: 'id = ?', whereArgs: [quiz.id]);
      // Hapus pertanyaan lama dan masukkan yang baru
      await txn.delete('questions', where: 'quizId = ?', whereArgs: [quiz.id]);
      for (var question in quiz.questions) {
        await txn.insert('questions', question.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<void> deleteQuiz(String quizId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('quizzes', where: 'id = ?', whereArgs: [quizId]);
      await txn.delete('questions', where: 'quizId = ?', whereArgs: [quizId]);
    });
  }

  Future<List<Quiz>> getQuizzesByDosen(String dosenId) async {
    final db = await database;
    final List<Map<String, dynamic>> quizMaps = await db.query('quizzes', where: 'dosenId = ?', whereArgs: [dosenId]);
    List<Quiz> quizzes = [];
    for (var quizMap in quizMaps) {
      final List<Map<String, dynamic>> questionMaps = await db.query('questions', where: 'quizId = ?', whereArgs: [quizMap['id']]);
      List<Question> questions = questionMaps.map((q) => Question.fromMap(q)).toList();
      quizzes.add(Quiz.fromMap(quizMap, questions));
    }
    return quizzes;
  }

  Future<List<Quiz>> getAllQuizzes() async {
    final db = await database;
    final List<Map<String, dynamic>> quizMaps = await db.query('quizzes');
    List<Quiz> quizzes = [];
    for (var quizMap in quizMaps) {
      final List<Map<String, dynamic>> questionMaps = await db.query('questions', where: 'quizId = ?', whereArgs: [quizMap['id']]);
      List<Question> questions = questionMaps.map((q) => Question.fromMap(q)).toList();
      quizzes.add(Quiz.fromMap(quizMap, questions));
    }
    return quizzes;
  }

  Future<Quiz?> getQuizById(String quizId) async {
    final db = await database;
    final List<Map<String, dynamic>> quizMaps = await db.query('quizzes', where: 'id = ?', whereArgs: [quizId]);
    if (quizMaps.isEmpty) return null;
    final quizMap = quizMaps.first;
    final List<Map<String, dynamic>> questionMaps = await db.query('questions', where: 'quizId = ?', whereArgs: [quizMap['id']]);
    List<Question> questions = questionMaps.map((q) => Question.fromMap(q)).toList();
    return Quiz.fromMap(quizMap, questions);
  }

  // --- Result Methods ---
  Future<void> insertResult(QuizResult result) async {
    final db = await database;
    await db.insert('results', result.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<QuizResult>> getResultsForUser(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('results', where: 'userId = ?', whereArgs: [userId], orderBy: 'completionTime DESC');
    return maps.map((map) => QuizResult.fromMap(map)).toList();
  }

  Future<List<QuizResult>> getResultsForQuiz(String quizId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('results', where: 'quizId = ?', whereArgs: [quizId]);
    return maps.map((map) => QuizResult.fromMap(map)).toList();
  }

  Future<List<Map<String, dynamic>>> getLeaderboard() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT U.name, SUM(R.score) AS totalScore
      FROM results R
      JOIN users U ON R.userId = U.id
      GROUP BY U.name
      ORDER BY totalScore DESC
     ''');
  }

  Future<Set<String>> getCompletedQuizIds(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('results', where: 'userId = ?', whereArgs: [userId], columns: ['quizId']);
    return maps.map((map) => map['quizId'] as String).toSet();
  }
}