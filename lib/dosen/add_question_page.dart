import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';

class AddQuestionPage extends StatefulWidget {
  final QuestionType questionType;
  const AddQuestionPage({super.key, required this.questionType});

  @override
  State<AddQuestionPage> createState() => _AddQuestionPageState();
}

class _AddQuestionPageState extends State<AddQuestionPage> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = List.generate(4, (_) => TextEditingController());
  int _correctOptionIndex = -1;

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

    final newQuestion = Question(
      id: 'p${DateTime.now().millisecondsSinceEpoch}',
      text: _questionController.text,
      type: widget.questionType,
      options: options,
    );
    Navigator.pop(context, newQuestion);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Tambah Soal ${widget.questionType.name}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _questionController,
                decoration: const InputDecoration(labelText: 'Teks Pertanyaan'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 20),
              if (widget.questionType == QuestionType.multipleChoice)
                ..._buildMultipleChoiceOptions(),
              if (widget.questionType == QuestionType.trueFalse)
                ..._buildTrueFalseOptions(),
              if (widget.questionType == QuestionType.essay)
                const Text('Mahasiswa akan menjawab dengan isian bebas.'),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _saveQuestion, child: const Text('Simpan Pertanyaan'))
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMultipleChoiceOptions() {
    return List.generate(4, (index) => Card(
      child: ListTile(
        leading: Radio<int>(value: index, groupValue: _correctOptionIndex, onChanged: (v) => setState(() => _correctOptionIndex = v!)),
        title: TextFormField(
          controller: _optionControllers[index],
          decoration: InputDecoration(labelText: 'Opsi ${index + 1}', border: InputBorder.none),
          validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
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