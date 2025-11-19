import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';

class AddQuestionPage extends StatefulWidget {
  final QuestionType questionType;
  final Question? questionToEdit; // Tambahkan parameter ini untuk edit

  const AddQuestionPage({
    super.key,
    required this.questionType,
    this.questionToEdit, // Opsional
  });

  @override
  State<AddQuestionPage> createState() => _AddQuestionPageState();
}

class _AddQuestionPageState extends State<AddQuestionPage> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  // Siapkan 4 controller untuk opsi
  final List<TextEditingController> _optionControllers = List.generate(4, (_) => TextEditingController());
  int _correctOptionIndex = -1;

  @override
  void initState() {
    super.initState();
    // Jika sedang mode EDIT, isi data dari soal lama
    if (widget.questionToEdit != null) {
      final q = widget.questionToEdit!;
      _questionController.text = q.text;

      if (q.type == QuestionType.multipleChoice || q.type == QuestionType.trueFalse) {
        // Cari jawaban yang benar
        _correctOptionIndex = q.options.indexWhere((opt) => opt.isCorrect);

        // Isi teks opsi
        for (int i = 0; i < q.options.length && i < _optionControllers.length; i++) {
          _optionControllers[i].text = q.options[i].text;
        }
      }
    }
  }

  void _saveQuestion() {
    if (!_formKey.currentState!.validate()) return;

    List<QuizOption> options = [];
    if (widget.questionType == QuestionType.multipleChoice) {
      if (_correctOptionIndex == -1) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih jawaban benar!'), backgroundColor: Colors.red));
        return;
      }
      for (int i = 0; i < _optionControllers.length; i++) {
        options.add(QuizOption(text: _optionControllers[i].text, isCorrect: i == _correctOptionIndex));
      }
    } else if (widget.questionType == QuestionType.trueFalse) {
      if (_correctOptionIndex == -1) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih jawaban benar!'), backgroundColor: Colors.red));
        return;
      }
      options.add(QuizOption(text: 'Benar', isCorrect: _correctOptionIndex == 0));
      options.add(QuizOption(text: 'Salah', isCorrect: _correctOptionIndex == 1));
    }

    // Gunakan ID lama jika edit, atau buat baru jika tambah
    final String qId = widget.questionToEdit?.id ?? 'p${DateTime.now().millisecondsSinceEpoch}';

    final newQuestion = Question(
      id: qId,
      // quizId dikosongkan dulu, nanti diisi di CreateQuizPage saat save semua
      quizId: null,
      text: _questionController.text,
      type: widget.questionType,
      options: options,
    );
    Navigator.pop(context, newQuestion);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.questionToEdit != null ? 'Edit Soal' : 'Tambah Soal'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _questionController,
                decoration: const InputDecoration(labelText: 'Teks Pertanyaan'),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 20),
              if (widget.questionType == QuestionType.multipleChoice)
                ..._buildMultipleChoiceOptions(),
              if (widget.questionType == QuestionType.trueFalse)
                ..._buildTrueFalseOptions(),
              if (widget.questionType == QuestionType.essay)
                const Text('Mahasiswa akan menjawab dengan isian bebas.', style: TextStyle(fontStyle: FontStyle.italic)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveQuestion,
                child: const Text('Simpan Pertanyaan'),
              )
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMultipleChoiceOptions() {
    return List.generate(4, (index) => Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: TextFormField(
          controller: _optionControllers[index],
          decoration: InputDecoration(labelText: 'Opsi ${index + 1}', border: InputBorder.none),
          validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
        ),
        leading: Radio<int>(
          value: index,
          groupValue: _correctOptionIndex,
          onChanged: (v) => setState(() => _correctOptionIndex = v!),
        ),
      ),
    ));
  }

  List<Widget> _buildTrueFalseOptions() {
    return [
      Card(child: RadioListTile<int>(title: const Text('Benar'), value: 0, groupValue: _correctOptionIndex, onChanged: (v) => setState(() => _correctOptionIndex = v!))),
      Card(child: RadioListTile<int>(title: const Text('Salah'), value: 1, groupValue: _correctOptionIndex, onChanged: (v) => setState(() => _correctOptionIndex = v!))),
    ];
  }
}