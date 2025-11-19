import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/services/auth_service.dart';
import 'package:uts_kuis_interaktif/services/database_helper.dart';

class DosenRegisterPage extends StatefulWidget {
  const DosenRegisterPage({super.key});

  @override
  State<DosenRegisterPage> createState() => _DosenRegisterPageState();
}

class _DosenRegisterPageState extends State<DosenRegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController(); // Tambahkan controller
  final _formKey = GlobalKey<FormState>();

  // --- DIPERBAIKI: Ubah menjadi async ---
  void _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // 1. Buat pengguna baru
    final newUser = User( // DIPERBAIKI: Panggil constructor 'User'
      id: 'd${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      role: UserRole.dosen, // DIPERBAIKI: Gunakan 'UserRole'
    );

    // 2. Simpan ke database SQLite
    await DatabaseHelper().insertUser(newUser);

    // 3. Langsung loginkan pengguna
    AuthService().currentUser = newUser;

    if (!mounted) return;
    // 4. Navigasi ke dashboard
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/dosen-dashboard',
          (route) => false,
      arguments: newUser,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrasi Dosen')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text('Buat Akun Dosen', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 32),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama Lengkap', prefixIcon: Icon(Icons.person)),
                validator: (value) => (value == null || value.isEmpty) ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email)),
                keyboardType: TextInputType.emailAddress,
                validator: (value) => (value == null || !value.contains('@')) ? 'Email tidak valid' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController, // Tambahkan controller
                decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock)),
                obscureText: true,
                validator: (value) => (value == null || value.length < 6) ? 'Password minimal 6 karakter' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'NIDN atau NIP (Opsional)', prefixIcon: Icon(Icons.badge)),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _register,
                child: const Text('Daftar Sekarang'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}