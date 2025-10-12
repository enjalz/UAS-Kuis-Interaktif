import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/data/dummy_data.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/dosen/add_question_page.dart';
import 'package:uts_kuis_interaktif/services/auth_service.dart'; // Import AuthService

class CreateQuizPage extends StatefulWidget {
  const CreateQuizPage({super.key});

  @override
  State<CreateQuizPage> createState() => _CreateQuizPageState();
}

class _CreateQuizPageState extends State<CreateQuizPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();
  final List<Question> _questions = [];

  // --- FIX 1: Method to show question type selection dialog ---
  void _selectQuestionType() async {
    final selectedType = await showDialog<QuestionType>(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: const Text('Pilih Tipe Pertanyaan'),
          children: <Widget>[
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context, QuestionType.multipleChoice);
              },
              child: const Text('Pilihan Ganda'),
            ),
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context, QuestionType.trueFalse);
              },
              child: const Text('Benar / Salah'),
            ),
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context, QuestionType.essay);
              },
              child: const Text('Esai'),
            ),
          ],
        );
      },
    );

    if (selectedType != null) {
      _addQuestion(selectedType);
    }
  }

  void _addQuestion(QuestionType type) async {
    final newQuestion = await Navigator.push<Question>(
      context,
      MaterialPageRoute(
        builder: (context) => AddQuestionPage(questionType: type), // Pass the selected type
      ),
    );

    if (newQuestion != null) {
      setState(() {
        _questions.add(newQuestion);
      });
    }
  }

  void _saveQuiz() {
    if (_formKey.currentState!.validate() && _questions.isNotEmpty) {
      // --- FIX 2 & 3: Get current user ID and use it ---
      final currentUser = AuthService().currentUser;
      if (currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Tidak dapat menemukan pengguna!'), backgroundColor: Colors.red),
        );
        return;
      }

      final newQuiz = Quiz(
        id: 'q${DateTime.now().millisecondsSinceEpoch}', // More unique ID
        title: _titleController.text,
        description: _descriptionController.text,
        durationInMinutes: int.parse(_durationController.text),
        dosenId: currentUser.id, // Use the logged-in user's ID
        questions: _questions,
      );

      dummyQuizzes.add(newQuiz);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kuis berhasil disimpan!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } else if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kuis harus memiliki minimal satu pertanyaan!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Kuis Baru'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveQuiz,
            tooltip: 'Simpan Kuis',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Judul Kuis'),
                validator: (value) =>
                value!.isEmpty ? 'Judul tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Deskripsi Kuis'),
                validator: (value) =>
                value!.isEmpty ? 'Deskripsi tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _durationController,
                decoration:
                const InputDecoration(labelText: 'Durasi (dalam menit)'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Durasi tidak boleh kosong';
                  if (int.tryParse(value) == null) return 'Masukkan angka yang valid';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pertanyaan (${_questions.length})',
                      style: Theme.of(context).textTheme.titleLarge),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah'),
                    onPressed: _selectQuestionType, // Call the dialog method
                  ),
                ],
              ),
              const Divider(height: 20),
              _questions.isEmpty
                  ? const Center(
                  child: Text('Belum ada pertanyaan yang ditambahkan.'))
                  : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _questions.length,
                itemBuilder: (context, index) {
                  final question = _questions[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(child: Text('${index + 1}')),
                      title: Text(question.text, maxLines: 1, overflow: TextOverflow.ellipsis,),
                      subtitle: Text('Tipe: ${question.type.name}'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}