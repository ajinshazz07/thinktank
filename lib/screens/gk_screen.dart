import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import '../services/gemini_service.dart';
import 'reward_screen.dart';

class GKScreen extends StatefulWidget {
  final int standard;
  const GKScreen({super.key, required this.standard});

  @override
  State<GKScreen> createState() => _GKScreenState();
}

class _GKScreenState extends State<GKScreen> {
  late ConfettiController _confettiController;
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isAnswered = false;
  String? _selectedAnswer;
  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _questions = [];

  final List<Map<String, dynamic>> _fallbackQuestions = [
    {
      'question': 'Which is the national bird of India?',
      'options': ['Parrot', 'Sparrow', 'Peacock', 'Eagle'],
      'answer': 'Peacock',
    },
    {
      'question': 'How many states are there in India?',
      'options': ['28', '29', '30', '31'],
      'answer': '28',
    },
    {
      'question': 'Which river is the longest in India?',
      'options': ['Yamuna', 'Ganga', 'Godavari', 'Brahmaputra'],
      'answer': 'Ganga',
    },
    {
      'question': 'Who is known as the Father of the Nation?',
      'options': ['Jawaharlal Nehru', 'Subhas Chandra Bose', 'Mahatma Gandhi', 'Sardar Patel'],
      'answer': 'Mahatma Gandhi',
    },
    {
      'question': 'Which is the smallest state in India by area?',
      'options': ['Sikkim', 'Goa', 'Tripura', 'Mizoram'],
      'answer': 'Goa',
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
      final generated = await GeminiService.generateGKQuestions(widget.standard);
      if (generated.isNotEmpty) {
        setState(() {
          _questions = generated;
          _isLoading = false;
        });
      } else {
        throw Exception('Empty response');
      }
    } catch (e) {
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
        _score += 10;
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
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => RewardScreen(points: _score)),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        title: Text('GK – Class ${widget.standard}'),
        backgroundColor: const Color(0xFF00897B),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Q ${_currentQuestionIndex + 1}/${_questions.length}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text('⭐ $_score pts', style: const TextStyle(fontWeight: FontWeight.bold)),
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
                            ],
                          ),
                          child: Text(
                            _questions[_currentQuestionIndex]['question'],
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 30),
                        ...List.generate(
                          (_questions[_currentQuestionIndex]['options'] as List).length,
                          (index) {
                            final option = _questions[_currentQuestionIndex]['options'][index];
                            final isCorrect = option == _questions[_currentQuestionIndex]['answer'];
                            final isSelected = option == _selectedAnswer;

                            Color bgColor() {
                              if (!_isAnswered) return Colors.white;
                              if (isCorrect) return Colors.green;
                              if (isSelected && !isCorrect) return Colors.red;
                              return Colors.white;
                            }

                            Color fgColor() {
                              if (!_isAnswered) return Colors.black87;
                              if (isCorrect || (isSelected && !isCorrect)) return Colors.white;
                              return Colors.black87;
                            }

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: InkWell(
                                onTap: () => _submitAnswer(option),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                                  decoration: BoxDecoration(
                                    color: bgColor(),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          option,
                                          style: TextStyle(fontSize: 17, color: fgColor(), fontWeight: FontWeight.w600),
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
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(
                              'Using offline questions',
                              style: TextStyle(color: Colors.grey[500], fontSize: 12),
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
            ),
    );
  }
}
