import 'package:flutter/material.dart';

class ManageClassesPage extends StatelessWidget {
  const ManageClassesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kelas'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.group_add, size: 80, color: Theme.of(context).primaryColor),
              const SizedBox(height: 20),
              Text(
                'Halaman Manajemen Kelas',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                'Dosen dapat membuat kelas, melihat daftar mahasiswa, dan mengundang mahasiswa.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  // TODO: Implementasi logika manajemen kelas
                  Navigator.pop(context); // Kembali ke dashboard
                },
                child: const Text('Tambah Kelas Baru'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}