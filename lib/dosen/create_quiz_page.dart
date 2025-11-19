import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/dosen/add_question_page.dart';
import 'package:uts_kuis_interaktif/services/auth_service.dart';
import 'package:uts_kuis_interaktif/services/database_helper.dart';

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
  List<Question> _questions = [];

  Quiz? _existingQuiz;
  bool _isEditing = false;
  bool _isInit = true; // --- VARIABEL BARU: Penanda inisialisasi ---

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // --- PERBAIKAN: Cek _isInit agar data tidak di-reset saat keyboard muncul ---
    if (_isInit) {
      final arguments = ModalRoute.of(context)?.settings.arguments;
      if (arguments != null && arguments is Quiz) {
        _existingQuiz = arguments;
        _isEditing = true;
        _titleController.text = _existingQuiz!.title;
        _descriptionController.text = _existingQuiz!.description;
        _durationController.text = _existingQuiz!.durationInMinutes.toString();
        // Buat salinan list agar tidak mengubah referensi asli langsung
        _questions = List<Question>.from(_existingQuiz!.questions);
      }
      _isInit = false; // Tandai sudah diinisialisasi
    }
  }

  void _selectQuestionType() async {
    final selectedType = await showDialog<QuestionType>(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: const Text('Pilih Tipe Pertanyaan'),
          children: <Widget>[
            SimpleDialogOption(onPressed: () => Navigator.pop(context, QuestionType.multipleChoice), child: const Text('Pilihan Ganda')),
            SimpleDialogOption(onPressed: () => Navigator.pop(context, QuestionType.trueFalse), child: const Text('Benar / Salah')),
            SimpleDialogOption(onPressed: () => Navigator.pop(context, QuestionType.essay), child: const Text('Esai')),
          ],
        );
      },
    );

    if (selectedType != null) {
      _addOrEditQuestion(type: selectedType);
    }
  }

  void _addOrEditQuestion({required QuestionType type, Question? questionToEdit, int? index}) async {
    final result = await Navigator.push<Question>(
      context,
      MaterialPageRoute(
        builder: (context) => AddQuestionPage(
          questionType: type,
          questionToEdit: questionToEdit,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        if (index != null) {
          _questions[index] = result;
        } else {
          _questions.add(result);
        }
      });
    }
  }

  void _deleteQuestion(int index) {
    setState(() {
      _questions.removeAt(index);
    });
  }

  void _saveQuiz() async {
    if (_formKey.currentState!.validate() && _questions.isNotEmpty) {
      final currentUser = AuthService().currentUser;
      if (currentUser == null) { return; }

      final String quizId = _isEditing ? _existingQuiz!.id : 'q${DateTime.now().millisecondsSinceEpoch}';

      // Update quizId di setiap pertanyaan sebelum disimpan
      final List<Question> finalQuestions = _questions.map((q) => Question(
        id: q.id,
        quizId: quizId,
        text: q.text,
        type: q.type,
        options: q.options,
      )).toList();

      final quiz = Quiz(
        id: quizId,
        title: _titleController.text,
        description: _descriptionController.text,
        durationInMinutes: int.parse(_durationController.text),
        dosenId: currentUser.id,
        questions: finalQuestions,
      );

      try {
        if (_isEditing) {
          await DatabaseHelper().updateQuizWithQuestions(quiz);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kuis diperbarui!'), backgroundColor: Colors.blue));
        } else {
          await DatabaseHelper().insertQuizWithQuestions(quiz);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kuis disimpan!'), backgroundColor: Colors.green));
        }
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e'), backgroundColor: Colors.red));
      }

    } else if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Minimal harus ada 1 pertanyaan!'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Kuis' : 'Buat Kuis Baru'),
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
                validator: (value) => value!.isEmpty ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                validator: (value) => value!.isEmpty ? 'Deskripsi wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _durationController,
                decoration: const InputDecoration(labelText: 'Durasi (menit)'),
                keyboardType: TextInputType.number,
                validator: (value) => (value!.isEmpty || int.tryParse(value) == null) ? 'Masukkan angka valid' : null,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Daftar Pertanyaan (${_questions.length})', style: Theme.of(context).textTheme.titleLarge),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah'),
                    onPressed: _selectQuestionType,
                  ),
                ],
              ),
              const Divider(height: 20),
              _questions.isEmpty
                  ? const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('Belum ada pertanyaan.')))
                  : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _questions.length,
                itemBuilder: (context, index) {
                  final question = _questions[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.red.shade100,
                        child: Text('${index + 1}', style: TextStyle(color: Colors.red[800], fontWeight: FontWeight.bold)),
                      ),
                      title: Text(question.text, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(question.type.name.toUpperCase(), style: const TextStyle(fontSize: 12)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteQuestion(index),
                      ),
                      onTap: () {
                        _addOrEditQuestion(
                            type: question.type,
                            questionToEdit: question,
                            index: index
                        );
                      },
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