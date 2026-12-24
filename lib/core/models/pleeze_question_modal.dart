class Question {
  final int questionNumber;
  final String questionText;
  final String category;
  final List<Option> options;

  Question({
    required this.questionNumber,
    required this.questionText,
    required this.category,
    required this.options,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      questionNumber: json['questionNumber'],
      questionText: json['questionText'],
      category: json['category'],
      options: (json['options'] as List)
          .map((e) => Option.fromJson(e))
          .toList(),
    );
  }
}

class Option {
  final String id;
  final String text;
  final String value;

  Option({required this.id, required this.text, required this.value});

  factory Option.fromJson(Map<String, dynamic> json) {
    return Option(id: json['id'], text: json['text'], value: json['value']);
  }
}
