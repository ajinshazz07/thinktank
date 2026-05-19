import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String apiKey = 'AIzaSyBdX38cZd10BsSM2dFv1_feM8TG9yXS5yg';

  static GenerativeModel _getModel() {
    return GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
    );
  }

  /// Clean markdown code fences from Gemini response
  static String _cleanJson(String raw) {
    String cleaned = raw.trim();
    if (cleaned.startsWith('```json')) {
      cleaned = cleaned.replaceAll('```json', '');
      cleaned = cleaned.replaceAll('```', '');
      cleaned = cleaned.trim();
    } else if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceAll('```', '');
      cleaned = cleaned.trim();
    }
    return cleaned;
  }

  // ──────────────────────────────────────────────
  //  CHATBOT – Answer student doubts
  // ──────────────────────────────────────────────
  static Future<String> askDoubt(String question, int standard) async {
    final model = _getModel();

    final prompt = '''
You are a friendly and encouraging AI tutor for Indian students in Standard $standard.
The student has asked you a doubt. Answer clearly in simple language appropriate for a
Class $standard student. Use Indian curriculum context (CBSE / ICSE). Keep the answer
concise (under 200 words). If the question involves math, show step-by-step working.

Student's question: $question
''';

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text?.trim() ?? 'Sorry, I could not generate an answer. Please try again.';
    } catch (e) {
      throw Exception('Failed to get answer: $e');
    }
  }

  // ──────────────────────────────────────────────
  //  QUIZ – Generate grade-appropriate questions
  // ──────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> generateQuizQuestions(String topic, {int standard = 5}) async {
    final model = _getModel();

    final prompt = '''
Generate exactly 10 multiple-choice questions about "$topic" suitable for an Indian student
in Standard $standard (CBSE/ICSE level). Use Indian context wherever possible.
Return the output as a raw JSON array of objects.
Do not use markdown formatting like ```json. Just return the JSON array.
Each object must have:
- "question": a string
- "options": an array of exactly 4 string options
- "answer": the exact string of the correct option
''';

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final String responseText = response.text?.trim() ?? '[]';
      final jsonStr = _cleanJson(responseText);
      final List<dynamic> jsonList = jsonDecode(jsonStr);
      return jsonList.map((e) => e as Map<String, dynamic>).toList();
    } catch (e) {
      throw Exception('Failed to generate quiz: $e');
    }
  }

  // ──────────────────────────────────────────────
  //  LESSON – Story-driven lessons
  // ──────────────────────────────────────────────
  static Future<List<Map<String, String>>> generateLesson(String topic, {int standard = 5}) async {
    final model = _getModel();

    final prompt = '''
Generate a 5-step interactive story lesson about "$topic" for an Indian student in
Standard $standard (CBSE/ICSE level). Use Indian context and examples.
Return the output as a raw JSON array of objects.
Do not use markdown formatting like ```json. Just return the JSON array.
Each object must have:
- "title": string (short title for the step)
- "content": string (2-3 sentences explaining this part of the story)
- "character": string (a single relevant emoji)
''';

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final String responseText = response.text?.trim() ?? '[]';
      final jsonStr = _cleanJson(responseText);
      final List<dynamic> jsonList = jsonDecode(jsonStr);
      return jsonList.map((e) {
        return {
          'title': e['title'].toString(),
          'content': e['content'].toString(),
          'character': e['character'].toString(),
        };
      }).toList();
    } catch (e) {
      throw Exception('Failed to generate lesson: $e');
    }
  }

  // ──────────────────────────────────────────────
  //  GK – General Knowledge for Indian students
  // ──────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> generateGKQuestions(int standard) async {
    final model = _getModel();

    final prompt = '''
Generate exactly 10 General Knowledge multiple-choice questions suitable for an Indian
student in Standard $standard (CBSE/ICSE). Cover topics like Indian history, geography,
national symbols, famous Indian personalities, festivals, states & capitals, science facts.
Return the output as a raw JSON array of objects.
Do not use markdown formatting like ```json. Just return the JSON array.
Each object must have:
- "question": a string
- "options": an array of exactly 4 string options
- "answer": the exact string of the correct option
''';

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final String responseText = response.text?.trim() ?? '[]';
      final jsonStr = _cleanJson(responseText);
      final List<dynamic> jsonList = jsonDecode(jsonStr);
      return jsonList.map((e) => e as Map<String, dynamic>).toList();
    } catch (e) {
      throw Exception('Failed to generate GK questions: $e');
    }
  }

  // ──────────────────────────────────────────────
  //  MATH – Grade-appropriate math problems
  // ──────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> generateMathQuestions(int standard) async {
    final model = _getModel();

    final prompt = '''
Generate exactly 10 Mathematics multiple-choice questions suitable for an Indian student
in Standard $standard (CBSE/ICSE). Topics should match the grade level:
- Std 1-3: basic addition, subtraction, shapes, counting
- Std 4-5: multiplication, division, fractions, simple word problems
- Std 6-7: decimals, percentages, geometry, integers
- Std 8-10: algebra, linear equations, profit-loss, area/volume, trigonometry basics
Return the output as a raw JSON array of objects.
Do not use markdown formatting like ```json. Just return the JSON array.
Each object must have:
- "question": a string
- "options": an array of exactly 4 string options
- "answer": the exact string of the correct option
''';

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final String responseText = response.text?.trim() ?? '[]';
      final jsonStr = _cleanJson(responseText);
      final List<dynamic> jsonList = jsonDecode(jsonStr);
      return jsonList.map((e) => e as Map<String, dynamic>).toList();
    } catch (e) {
      throw Exception('Failed to generate math questions: $e');
    }
  }
}
