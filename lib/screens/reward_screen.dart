import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/firestore_service.dart';

class RewardScreen extends StatefulWidget {
  final int points;
  const RewardScreen({super.key, required this.points});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> {
  late ConfettiController _confettiController;
  String? _newAchievement;
  int _totalPoints = 0;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 4));
    _confettiController.play();
    _saveProgress();
  }

  Future<void> _saveProgress() async {
    try {
      await FirestoreService.addPoints(widget.points);
      final total = await FirestoreService.getTotalPoints();
      final achievement = await FirestoreService.checkMilestones(total);
      if (mounted) {
        setState(() {
          _totalPoints = total;
          _newAchievement = achievement;
        });
      }
    } catch (_) {
      // Silently fail if not logged in
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.amber[50],
      body: Stack(
        alignment: Alignment.center,
        children: [
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.emoji_events, size: 120, color: Colors.amber)
                        .animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                    const SizedBox(height: 20),
                    const Text(
                      'Achievement Unlocked!',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.orange),
                    ).animate().fadeIn(delay: 300.ms),
                    const SizedBox(height: 10),
                    Text(
                      'You earned ${widget.points} points!',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.black87),
                    ).animate().fadeIn(delay: 500.ms),
                    if (_totalPoints > 0) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Total: $_totalPoints points',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ).animate().fadeIn(delay: 700.ms),
                    ],
                    if (_newAchievement != null) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.amber, width: 2),
                        ),
                        child: Column(
                          children: [
                            const Text('🎉 New Badge!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(_newAchievement!, style: const TextStyle(fontSize: 20)),
                          ],
                        ),
                      ).animate().fadeIn(delay: 800.ms).scale(),
                    ],
                    const SizedBox(height: 40),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      child: const Text('Continue Adventure', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.2),
                  ],
                ),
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
