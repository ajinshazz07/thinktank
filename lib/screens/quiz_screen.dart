import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'reward_screen.dart';
import '../services/gemini_service.dart';

class QuizScreen extends StatefulWidget {
  final String topic;
  final int standard;
  const QuizScreen({super.key, this.topic = 'Indian History', this.standard = 5});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late ConfettiController _confettiController;
  int _currentQuestionIndex = 0;
  int _score = 0; // Each correct is 10 points
  bool _isAnswered = false;
  String? _selectedAnswer;
  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _questions = [];

  final List<Map<String, dynamic>> _fallbackQuestions = [
    {
      'question': 'Which is the national animal of India?',
      'options': ['Lion', 'Elephant', 'Tiger', 'Peacock'],
      'answer': 'Tiger',
    },
    {
      'question': 'Which Indian festival is known as the festival of lights?',
      'options': ['Holi', 'Diwali', 'Eid', 'Navratri'],
      'answer': 'Diwali',
    },
    {
      'question': 'What is the capital of India?',
      'options': ['Mumbai', 'Kolkata', 'New Delhi', 'Chennai'],
      'answer': 'New Delhi',
    },
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final generated = await GeminiService.generateQuizQuestions(widget.topic, standard: widget.standard);
      setState(() {
        _questions = generated;
        _isLoading = false;
      });
    } catch (e) {
      // Fallback to defaults
      setState(() {
        _questions = _fallbackQuestions;
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _submitAnswer(String answer) {
    if (_isAnswered) return;

    setState(() {
      _selectedAnswer = answer;
      _isAnswered = true;
      if (answer == _questions[_currentQuestionIndex]['answer']) {
        _score += 10; // 10 points per correct answer
        _confettiController.play();
      }
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      if (_currentQuestionIndex < _questions.length - 1) {
        setState(() {
          _currentQuestionIndex++;
          _isAnswered = false;
          _selectedAnswer = null;
        });
      } else {
        // Go to reward page instead of dialog
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => RewardScreen(points: _score)),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text('${widget.topic} Quiz'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: (_isLoading || _questions.isEmpty)
        ? const Center(child: CircularProgressIndicator())
        : _buildQuizBody(),
    );
  }

  Widget _buildQuizBody() {
    final question = _questions[_currentQuestionIndex];

    return Stack(
      children: [
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Question ${_currentQuestionIndex + 1}/${_questions.length}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    Text(
                      'Points: $_score',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      )
                    ]
                  ),
                  child: Text(
                    question['question'],
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 40),
                ...List.generate(
                  (question['options'] as List).length,
                  (index) {
                    final option = question['options'][index];
                    final isCorrect = option == question['answer'];
                    final isSelected = option == _selectedAnswer;

                    Color getButtonColor() {
                      if (!_isAnswered) return Colors.white;
                      if (isCorrect) return Colors.green;
                      if (isSelected && !isCorrect) return Colors.red;
                      return Colors.white;
                    }

                    Color getTextColor() {
                      if (!_isAnswered) return Colors.black87;
                      if (isCorrect || (isSelected && !isCorrect)) return Colors.white;
                      return Colors.black87;
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: InkWell(
                        onTap: () => _submitAnswer(option),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                          decoration: BoxDecoration(
                            color: getButtonColor(),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  option,
                                  style: TextStyle(fontSize: 18, color: getTextColor(), fontWeight: FontWeight.w600),
                                ),
                              ),
                              if (_isAnswered && isCorrect)
                                const Icon(Icons.check_circle, color: Colors.white),
                              if (_isAnswered && isSelected && !isCorrect)
                                const Icon(Icons.cancel, color: Colors.white),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Text(
                      'Note: Used fallback questions.\nAPI Error: $_errorMessage',
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
          ),
        ),
      ],
    );
  }
}
