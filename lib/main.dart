import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const ThinkTankApp());
}

class ThinkTankApp extends StatelessWidget {
  const ThinkTankApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ThinkTank Edu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF), // A playful purple
          primary: const Color(0xFF6C63FF),
          secondary: const Color(0xFFFF6584), // A vibrant pink for accents
          surface: const Color(0xFFF0F4F8), // Soft background
        ),
        textTheme: GoogleFonts.nunitoTextTheme(Theme.of(context).textTheme),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
