import 'package:flutter/material.dart';

class QuizListCard extends StatelessWidget {
  final String title;
  final String dosen;
  final String info;
  final bool isCompleted; // --- PARAMETER BARU ---
  final VoidCallback onTap;

  const QuizListCard({
    super.key,
    required this.title,
    required this.dosen,
    required this.info,
    this.isCompleted = false, // Defaultnya false
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      // Ubah warna kartu jika sudah selesai
      color: isCompleted ? Colors.grey[200] : Colors.white,
      margin: const EdgeInsets.only(bottom: 15),
      elevation: isCompleted ? 1 : 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: isCompleted ? null : onTap, // Nonaktifkan tap jika sudah selesai
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  // Ubah warna teks jika sudah selesai
                  color: isCompleted ? Colors.grey[600] : Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.person_outline, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 5),
                  Text(
                    'Dosen: $dosen',
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 5),
                  Text(
                    info,
                    style: TextStyle(fontSize: 14, color: isCompleted ? Colors.grey[700] : Colors.red[700], fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.bottomRight,
                // --- TAMPILAN DINAMIS BERDASARKAN STATUS ---
                child: isCompleted
                    ? Chip(
                  avatar: Icon(Icons.check_circle, color: Colors.green[700]),
                  label: Text('Sudah Dikerjakan', style: TextStyle(color: Colors.green[800])),
                  backgroundColor: Colors.green[100],
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                )
                    : Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Kerjakan Sekarang',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}