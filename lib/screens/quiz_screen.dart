import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
  int _score = 0;
  bool _isAnswered = false;
  String? _selectedAnswer;
  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _questions = [];

  final List<Map<String, dynamic>> _fallbackQuestions = [
    {'question': 'Which is the national animal of India?', 'options': ['Lion', 'Elephant', 'Tiger', 'Peacock'], 'answer': 'Tiger'},
    {'question': 'Which Indian festival is known as the festival of lights?', 'options': ['Holi', 'Diwali', 'Eid', 'Navratri'], 'answer': 'Diwali'},
    {'question': 'What is the capital of India?', 'options': ['Mumbai', 'Kolkata', 'New Delhi', 'Chennai'], 'answer': 'New Delhi'},
    {'question': 'Which monument is known as the symbol of love?', 'options': ['Red Fort', 'Qutub Minar', 'Taj Mahal', 'India Gate'], 'answer': 'Taj Mahal'},
    {'question': 'Who wrote the national anthem of India?', 'options': ['Bankim Chandra', 'Rabindranath Tagore', 'Mahatma Gandhi', 'Sarojini Naidu'], 'answer': 'Rabindranath Tagore'},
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
      if (!mounted) return;
      if (generated.isNotEmpty) {
        setState(() { _questions = generated; _isLoading = false; });
      } else {
        throw Exception('Empty response');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() { _questions = _fallbackQuestions; _isLoading = false; _errorMessage = e.toString(); });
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
        _score += 10;
        _confettiController.play();
      }
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      if (_currentQuestionIndex < _questions.length - 1) {
        setState(() { _currentQuestionIndex++; _isAnswered = false; _selectedAnswer = null; });
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => RewardScreen(points: _score)));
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
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Q ${_currentQuestionIndex + 1}/${_questions.length}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(20)),
                    child: Text('⭐ $_score pts', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ]),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 5))],
                  ),
                  child: Text(question['question'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                ).animate(key: ValueKey(_currentQuestionIndex)).fadeIn().slideY(begin: -0.1),
                const SizedBox(height: 30),
                ...List.generate((question['options'] as List).length, (index) {
                  final option = question['options'][index].toString();
                  final isCorrect = option == question['answer'];
                  final isSelected = option == _selectedAnswer;
                  Color bg() { if (!_isAnswered) return Colors.white; if (isCorrect) return Colors.green; if (isSelected && !isCorrect) return Colors.red; return Colors.white; }
                  Color fg() { if (!_isAnswered) return Colors.black87; if (isCorrect || (isSelected && !isCorrect)) return Colors.white; return Colors.black87; }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: InkWell(
                      onTap: () => _submitAnswer(option),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                        decoration: BoxDecoration(color: bg(), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade300)),
                        child: Row(children: [
                          Expanded(child: Text(option, style: TextStyle(fontSize: 18, color: fg(), fontWeight: FontWeight.w600))),
                          if (_isAnswered && isCorrect) const Icon(Icons.check_circle, color: Colors.white),
                          if (_isAnswered && isSelected && !isCorrect) const Icon(Icons.cancel, color: Colors.white),
                        ]),
                      ),
                    ),
                  ).animate(key: ValueKey('${_currentQuestionIndex}_$index')).fadeIn(delay: Duration(milliseconds: 100 * index));
                }),
                if (_errorMessage != null)
                  Padding(padding: const EdgeInsets.only(top: 20), child: Text('Using offline questions', style: const TextStyle(color: Colors.red, fontSize: 12), textAlign: TextAlign.center)),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(confettiController: _confettiController, blastDirectionality: BlastDirectionality.explosive, shouldLoop: false, colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple]),
        ),
      ],
    );
  }
}
