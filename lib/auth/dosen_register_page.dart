import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/widgets/custom_input_field.dart';
import 'package:uts_kuis_interaktif/widgets/action_button.dart';

class DosenRegisterPage extends StatelessWidget {
  const DosenRegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrasi Dosen')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ListView(
          children: [
            Text(
              'Daftar Akun Dosen Baru',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            const CustomInputField(
              labelText: 'Nama Lengkap',
              hintText: 'Masukkan nama lengkap Anda',
              icon: Icons.person,
            ),
            const SizedBox(height: 20),
            const CustomInputField(
              labelText: 'Email',
              hintText: 'Masukkan email Anda',
              icon: Icons.email,
            ),
            const SizedBox(height: 20),
            const CustomInputField(
              labelText: 'Password',
              hintText: 'Buat password Anda',
              icon: Icons.lock,
              obscureText: true,
            ),
            const SizedBox(height: 20),
            const CustomInputField(
              labelText: 'NIDN atau NIP (Opsional)',
              hintText: 'Masukkan NIDN atau NIP Anda',
              icon: Icons.badge,
            ),
            const SizedBox(height: 30),
            ActionButton(
              text: 'Daftar Sekarang',
              onPressed: () {
                // Logika registrasi di sini
                Navigator.pushReplacementNamed(context, '/dosen-dashboard');
              },
            ),
          ],
        ),
      ),
    );
  }
}