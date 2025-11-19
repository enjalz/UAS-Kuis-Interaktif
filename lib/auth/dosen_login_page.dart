import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/services/auth_service.dart';
import 'package:uts_kuis_interaktif/services/database_helper.dart'; // Import DB

class DosenLoginPage extends StatefulWidget {
  const DosenLoginPage({super.key});

  @override
  State<DosenLoginPage> createState() => _DosenLoginPageState();
}

class _DosenLoginPageState extends State<DosenLoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  final _dbHelper = DatabaseHelper(); // Tambahkan db helper

  // --- TAMBAHKAN DATA DOSEN DEFAULT (HANYA SEKALI) ---
  @override
  void initState() {
    super.initState();
    _addDefaultDosen();
  }

  void _addDefaultDosen() async {
    // Cek apakah dosen default sudah ada
    final existingDosen = await _dbHelper.getUserByEmail('novario@untar.ac.id');
    if (existingDosen == null) {
      // Jika belum, tambahkan
      await _dbHelper.insertUser(User(
          id: 'd1',
          name: 'Novario Jaya Perdana, S.Kom., M.T.',
          email: 'novario@untar.ac.id',
          role: UserRole.dosen
      ));
    }
  }
  // --------------------------------------------------

  // --- UBAH METHOD INI MENJADI ASYNC ---
  void _login() async {
    // 1. Tampilkan loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    // 2. Panggil AuthService dan TUNGGU (await) hasilnya
    final user = await _authService.login(_emailController.text.trim());

    if (!mounted) return;
    Navigator.pop(context); // Hilangkan loading

    // 3. Cek apakah user ada (tidak null) DAN perannya adalah Dosen
    if (user != null && user.role == UserRole.dosen) {
      // 4. Jika berhasil, kirim data pengguna ke dashboard
      Navigator.pushReplacementNamed(
        context,
        '/dosen-dashboard',
        arguments: user,
      );
    } else {
      // 5. Jika gagal, tampilkan pesan error
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email tidak ditemukan atau bukan akun Dosen.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login Dosen')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Login Dosen', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
            const Text('Gunakan: novario@untar.ac.id', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 32),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email)),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock)),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _login,
              child: const Text('Masuk'),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/dosen-register'),
              child: const Text('Belum punya akun? Daftar di sini.'),
            ),
          ],
        ),
      ),
    );
  }
}