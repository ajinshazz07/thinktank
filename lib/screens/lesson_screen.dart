import 'package:flutter/material.dart';
import '../services/gemini_service.dart';

class LessonScreen extends StatefulWidget {
  final String topic;
  final int standard;
  const LessonScreen({super.key, this.topic = 'Incredible India', this.standard = 5});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int _currentStep = 0;
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, String>> _storySteps = [];

  final List<Map<String, String>> _fallbackStorySteps = [
    {
      'title': 'The Great Himalayas',
      'content': 'Welcome to Incredible India! Our journey begins in the north, where the majestic Himalayan mountains stand tall. Did you know they are the highest mountain range in the world?',
      'character': '🏔️'
    },
    {
      'title': 'The Golden Desert',
      'content': 'Next, we travel west to the Thar Desert in Rajasthan. It\'s a land of golden sands, magnificent forts, and beautiful traditional music!',
      'character': '🐪'
    },
    {
      'title': 'The Mighty Rivers',
      'content': 'India is blessed with great rivers like the Ganga and Yamuna. These rivers have nurtured civilizations for thousands of years and provide water to millions.',
      'character': '🌊'
    },
    {
      'title': 'The Southern Peninsula',
      'content': 'Finally, we reach the south, surrounded by the Indian Ocean. It\'s famous for its lush green backwaters, ancient temples, and delicious spices. What an incredible land!',
      'character': '🌴'
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadLesson();
  }

  Future<void> _loadLesson() async {
    try {
      final generated = await GeminiService.generateLesson(widget.topic, standard: widget.standard);
      setState(() {
        _storySteps = generated;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _storySteps = _fallbackStorySteps;
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  void _nextStep() {
    if (_currentStep < _storySteps.length - 1) {
      setState(() {
        _currentStep++;
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _storySteps[_currentStep];
    
    return Scaffold(
      backgroundColor: Colors.deepOrange[800], // Warm Indian Theme
      appBar: AppBar(
        title: Text(widget.topic, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator(color: Colors.white))
        : SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                step['character']!,
                style: const TextStyle(fontSize: 100),
              ),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Text(
                      step['title']!,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      step['content']!,
                      style: const TextStyle(fontSize: 18, height: 1.5),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: _nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  _currentStep == _storySteps.length - 1 ? 'Finish Adventure' : 'Next Chapter',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(
                    'Note: Used fallback lesson.\nAPI Error: $_errorMessage',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
