import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'lesson_screen.dart';
// import 'quiz_screen.dart';
import 'chatbot_screen.dart';
import 'gk_screen.dart';
import 'math_screen.dart';
import 'login_screen.dart';
import 'computer_quiz_screen.dart';
import 'achievements_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedStandard = 5;
  int _totalPoints = 0;
  List<String> _achievements = [];
  String _displayName = 'Student';
  String _motivationText = 'Keep learning to earn points!';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = AuthService.currentUser;
      if (user != null) {
        await FirestoreService.initUserProfile(user);
        final data = await FirestoreService.getUserData();
        if (data != null && mounted) {
          setState(() {
            _selectedStandard = data['selectedStandard'] ?? 5;
            _totalPoints = data['totalPoints'] ?? 0;
            _displayName = data['displayName'] ?? user.displayName ?? 'Student';
            final achievementList = data['achievements'];
            if (achievementList is List) {
              _achievements = achievementList.map((e) => e.toString()).toList();
            }
            _motivationText = FirestoreService.getNextMilestoneMotivation(_totalPoints);
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _refreshPoints() async {
    try {
      final data = await FirestoreService.getUserData();
      if (data != null && mounted) {
        setState(() {
          _totalPoints = data['totalPoints'] ?? 0;
          final achievementList = data['achievements'];
          if (achievementList is List) {
            _achievements = achievementList.map((e) => e.toString()).toList();
          }
          _motivationText = FirestoreService.getNextMilestoneMotivation(_totalPoints);
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshPoints,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── HEADER ─────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hi, $_displayName! 👋',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          const Text('ThinkTank 🇮🇳', style: TextStyle(fontSize: 14, color: Colors.grey)),
                        ],
                      ),
                    ),
                    // Grade Selector
                    GestureDetector(
                      onTap: _showGradeSelector,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6E6FA), // Soft Lavender
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.school, color: Color(0xFF4A4A68), size: 18),
                            const SizedBox(width: 6),
                            Text('Class $_selectedStandard', style: const TextStyle(color: Color(0xFF4A4A68), fontWeight: FontWeight.bold, fontSize: 14)),
                            const Icon(Icons.arrow_drop_down, color: Color(0xFF4A4A68), size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Logout
                    GestureDetector(
                      onTap: _handleLogout,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.logout, color: Colors.red.shade400, size: 20),
                      ),
                    ),
                  ],
                ).animate().fadeIn(),

                const SizedBox(height: 20),

                // ─── POINTS & ACHIEVEMENTS BAR ──────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFFFA726), Color(0xFFFFD54F)]),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.stars, color: Colors.white, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$_totalPoints Points', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                            const SizedBox(height: 2),
                            Text('${_achievements.length} badges earned', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                              child: Text(_motivationText, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ),
                      if (_achievements.isNotEmpty)
                        GestureDetector(
                          onTap: _showAchievements,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(12)),
                            child: const Text('View', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                    ],
                  ),
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

                const SizedBox(height: 28),

                // ─── ASK A DOUBT ────────────────────
                _buildSectionTitle('🤖 Ask a Doubt'),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatBotScreen(standard: _selectedStandard))),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFFFFD1DC), Color(0xFFE6E6FA)]), // Blush Pink to Soft Lavender
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: const Color(0xFFFFD1DC).withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 6))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.05), shape: BoxShape.circle),
                          child: const Icon(Icons.chat_bubble_outline, color: Color(0xFF4A4A68), size: 28),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Have a Doubt?', style: TextStyle(color: Color(0xFF4A4A68), fontSize: 20, fontWeight: FontWeight.bold)),
                            SizedBox(height: 4),
                            Text('Ask our AI Tutor anything!', style: TextStyle(color: Color(0xFF6A6A8A), fontSize: 13)),
                          ]),
                        ),
                        const Icon(Icons.arrow_forward_ios, color: Color(0xFF4A4A68), size: 18),
                      ],
                    ),
                  ),
                ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.05),

                const SizedBox(height: 28),

                // ─── LEARNING MODULES (STAGGERED GRID) ──────────────────────────
                _buildSectionTitle('📚 Explore Topics'),
                const SizedBox(height: 16),
                StaggeredGrid.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: [
                    StaggeredGridTile.count(
                      crossAxisCellCount: 1,
                      mainAxisCellCount: 1.3,
                      child: _buildFeatureCard(
                        title: 'Story Lessons',
                        subtitle: 'Learn through stories & videos',
                        icon: Icons.auto_stories,
                        color: const Color(0xFFE65100),
                        onTap: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(topic: 'Incredible India for Class $_selectedStandard', standard: _selectedStandard)));
                          _refreshPoints();
                        },
                      ),
                    ),
                    StaggeredGridTile.count(
                      crossAxisCellCount: 1,
                      mainAxisCellCount: 1.0,
                      child: _buildFeatureCard(
                        title: 'GK Challenge',
                        subtitle: 'Science & History',
                        icon: Icons.public,
                        color: const Color(0xFF00897B),
                        onTap: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => GKScreen(standard: _selectedStandard)));
                          _refreshPoints();
                        },
                      ),
                    ),
                    StaggeredGridTile.count(
                      crossAxisCellCount: 1,
                      mainAxisCellCount: 1.2,
                      child: _buildFeatureCard(
                        title: 'Mathematics',
                        subtitle: 'Solve math problems',
                        icon: Icons.calculate,
                        color: const Color(0xFFD84315),
                        onTap: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => MathScreen(standard: _selectedStandard)));
                          _refreshPoints();
                        },
                      ),
                    ),
                    StaggeredGridTile.count(
                      crossAxisCellCount: 1,
                      mainAxisCellCount: 1.5,
                      child: _buildFeatureCard(
                        title: 'Computer Science',
                        subtitle: 'Tech knowledge',
                        icon: Icons.computer,
                        color: const Color(0xFF1565C0),
                        onTap: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => const ComputerQuizScreen()));
                          _refreshPoints();
                        },
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold));

  Widget _buildFeatureCard({required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ]),
      ),
    );
  }



  void _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign Out', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await AuthService.signOut();
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  void _showAchievements() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AchievementsScreen()),
    );
  }

  void _showGradeSelector() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
          const SizedBox(height: 20),
          const Text('Select Your Class', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('Choose your standard to get appropriate content', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          Wrap(spacing: 12, runSpacing: 12, children: List.generate(10, (index) {
            final std = index + 1;
            final isSelected = std == _selectedStandard;
            return GestureDetector(
              onTap: () {
                setState(() => _selectedStandard = std);
                FirestoreService.updateStandard(std);
                Navigator.pop(ctx);
              },
              child: Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFE6E6FA) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isSelected ? const Color(0xFFE6E6FA) : Colors.grey.shade300, width: 2),
                ),
                alignment: Alignment.center,
                child: Text('$std', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isSelected ? const Color(0xFF4A4A68) : Colors.black87)),
              ),
            );
          })),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }
}
