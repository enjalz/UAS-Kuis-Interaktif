import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/services/database_helper.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? currentUser;
  final dbHelper = DatabaseHelper(); // Tambahkan instance DB Helper

  // --- DIPERBAIKI: Ubah menjadi async ---
  Future<User?> login(String email) async {
    try {
      // Cari pengguna di database SQLite
      currentUser = await dbHelper.getUserByEmail(email);
      return currentUser;
    } catch (e) {
      currentUser = null;
      return null;
    }
  }

  void logout() {
    currentUser = null;
  }
}