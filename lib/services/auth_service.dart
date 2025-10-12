import 'package:uts_kuis_interaktif/data/dummy_data.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';

class AuthService {
  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? currentUser;

  User? login(String email) {
    try {
      currentUser = dummyUsers.firstWhere((user) => user.email == email);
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