class GkModel {
  final String question;
  final String answer;
  final int money;

  GkModel({
    required this.question,
    required this.answer,
    required this.money,
  });

  // Factory constructor to create a GkModel from JSON
  factory GkModel.fromJson(Map<String, dynamic> json) {
    return GkModel(
      question: json['question'] ?? '',
      answer: json['answer'] ?? '',
      money: json['money']?.toInt() ?? 0,
    );
  }

  // Method to convert a GkModel back to JSON
  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'answer': answer,
      'money': money,
    };
  }

  // Helper method to convert a list of JSON objects into a List of GkModels
  static List<GkModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => GkModel.fromJson(json)).toList();
  }
}