import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uts_kuis_interaktif/models/quiz_models.dart';
import 'package:uts_kuis_interaktif/mahasiswa/quiz_result_page.dart';
import 'package:uts_kuis_interaktif/models/user_models.dart';
import 'package:uts_kuis_interaktif/models/quiz_result.dart';
import 'package:uts_kuis_interaktif/services/database_helper.dart';

class QuizTakingPage extends StatefulWidget {
  final Quiz quiz;
  final User user;
  const QuizTakingPage({super.key, required this.quiz, required this.user});

  @override
  State<QuizTakingPage> createState() => _QuizTakingPageState();
}

class _QuizTakingPageState extends State<QuizTakingPage> {
  int _currentQuestionIndex = 0;
  late Timer _timer;
  int _remainingSeconds = 0;
  final Map<String, dynamic> _userAnswers = {};
  int? _selectedOptionIndex;
  final _essayController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.quiz.durationInMinutes * 60;
    startTimer();
  }

  void startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _timer.cancel();
          _submitQuiz();
        }
      });
    });
  }

  void _saveCurrentAnswer() {
    final currentQuestion = widget.quiz.questions[_currentQuestionIndex];
    if (currentQuestion.type == QuestionType.essay) {
      _userAnswers[currentQuestion.id] = _essayController.text;
    } else {
      _userAnswers[currentQuestion.id] = _selectedOptionIndex;
    }
  }

  void _loadNextQuestionState() {
    final nextQuestion = widget.quiz.questions[_currentQuestionIndex];
    final previousAnswer = _userAnswers[nextQuestion.id];

    if (nextQuestion.type == QuestionType.essay) {
      _selectedOptionIndex = null;
      _essayController.text = previousAnswer ?? '';
    } else {
      _essayController.clear();
      _selectedOptionIndex = previousAnswer as int?;
    }
  }

  void _nextQuestion() {
    _saveCurrentAnswer();

    if (_currentQuestionIndex < widget.quiz.questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _loadNextQuestionState();
      });
    } else {
      _submitQuiz();
    }
  }

  void _submitQuiz() async {
    _timer.cancel();
    _saveCurrentAnswer();

    int score = 0;
    int totalObjectiveQuestions = 0;

    for (final question in widget.quiz.questions) {
      if (question.type == QuestionType.multipleChoice || question.type == QuestionType.trueFalse) {
        totalObjectiveQuestions++;
        final selectedOptionIdx = _userAnswers[question.id];
        if (selectedOptionIdx != null && selectedOptionIdx is int && selectedOptionIdx < question.options.length && question.options[selectedOptionIdx].isCorrect) {
          score++;
        }
      }
    }

    final newResult = QuizResult(
      quizSnapshot: widget.quiz,
      userId: widget.user.id,
      score: score,
      totalObjectiveQuestions: totalObjectiveQuestions,
      answers: Map<String, dynamic>.from(_userAnswers),
      completionTime: DateTime.now(),
    );
    await DatabaseHelper().insertResult(newResult);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => QuizResultPage( // Ini sekarang benar memanggil class Widget
          score: score,
          totalQuestions: totalObjectiveQuestions,
          user: widget.user,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _essayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = widget.quiz.questions[_currentQuestionIndex];
    String timerText = '${(_remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(_remainingSeconds % 60).toString().padLeft(2, '0')}';

    bool canProceed = (currentQuestion.type == QuestionType.essay && _essayController.text.isNotEmpty) ||
        (currentQuestion.type != QuestionType.essay && _selectedOptionIndex != null);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quiz.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / widget.quiz.questions.length,
            backgroundColor: Colors.grey[300],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pertanyaan ${_currentQuestionIndex + 1}/${widget.quiz.questions.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(timerText, style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: _remainingSeconds <= 10 ? Colors.red.shade700 : null
                )),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              currentQuestion.text,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _buildAnswerArea(currentQuestion),
            ),
            ElevatedButton(
              onPressed: canProceed ? _nextQuestion : null,
              child: Text(_currentQuestionIndex < widget.quiz.questions.length - 1
                  ? 'Berikutnya'
                  : 'Selesai'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerArea(Question question) {
    if (question.type == QuestionType.essay) {
      return TextField(
        controller: _essayController,
        maxLines: 8,
        decoration: const InputDecoration(
          hintText: 'Ketik jawaban Anda di sini...',
          border: OutlineInputBorder(),
        ),
        onChanged: (text) => setState(() {}),
      );
    }

    return ListView.builder(
      itemCount: question.options.length,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: RadioListTile<int>(
            title: Text(question.options[index].text),
            value: index,
            groupValue: _selectedOptionIndex,
            onChanged: (value) {
              setState(() {
                _selectedOptionIndex = value;
              });
            },
          ),
        );
      },
    );
  }
}