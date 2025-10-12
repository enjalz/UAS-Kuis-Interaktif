import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/services/auth_service.dart';

class MahasiswaLoginPage extends StatefulWidget {
  const MahasiswaLoginPage({super.key});

  @override
  State<MahasiswaLoginPage> createState() => _MahasiswaLoginPageState();
}

class _MahasiswaLoginPageState extends State<MahasiswaLoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _login() {
    // 1. Panggil AuthService untuk mencari user berdasarkan email
    final user = AuthService().login(_emailController.text.trim());

    // 2. Periksa apakah user ditemukan DAN perannya adalah mahasiswa
    if (user != null && user.role == UserRole.mahasiswa) {
      // 3. Jika berhasil, pindah ke dashboard DENGAN MENGIRIM DATA PENGGUNA
      Navigator.pushReplacementNamed(
        context,
        '/mahasiswa-dashboard',
        arguments: user,
      );
    } else {
      // 4. Jika gagal, tampilkan pesan error
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email tidak ditemukan atau bukan akun Mahasiswa.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login Mahasiswa')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Selamat Datang!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Gunakan email untar stu.untar.ac.id',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _login,
              child: const Text('Masuk'),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/mahasiswa-register'),
              child: const Text('Belum punya akun? Daftar di sini.'),
            ),
          ],
        ),
      ),
    );
  }
}