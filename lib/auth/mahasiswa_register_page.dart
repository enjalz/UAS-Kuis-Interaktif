import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/data/dummy_data.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/services/auth_service.dart';

class MahasiswaRegisterPage extends StatefulWidget {
  const MahasiswaRegisterPage({super.key});

  @override
  State<MahasiswaRegisterPage> createState() => _MahasiswaRegisterPageState();
}

class _MahasiswaRegisterPageState extends State<MahasiswaRegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _register() {
    // Validasi input
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Buat objek pengguna baru
    final newUser = User(
      id: 'm${dummyUsers.length + 1}', // ID Sederhana
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      role: UserRole.mahasiswa,
    );

    // Simulasikan penyimpanan & login
    dummyUsers.add(newUser);
    AuthService().currentUser = newUser;

    // Navigasi ke dashboard DENGAN MENGIRIM DATA PENGGUNA BARU
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/mahasiswa-dashboard',
          (route) => false,
      arguments: newUser,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrasi Mahasiswa')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Buat Akun Mahasiswa Baru',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 30),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                validator: (value) => (value == null || value.isEmpty) ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (value) => (value == null || !value.contains('@')) ? 'Masukkan email yang valid' : null,
              ),
              const SizedBox(height: 20),
              const TextField(
                  obscureText: true,
                  decoration: InputDecoration(labelText: 'Password')),
              const SizedBox(height: 20),
              const TextField(
                  decoration: InputDecoration(labelText: 'Kelas (misal: "SI A")')),
              const SizedBox(height: 30),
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