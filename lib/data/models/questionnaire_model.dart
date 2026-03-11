import 'package:hive/hive.dart';

part 'questionnaire_model.g.dart';

@HiveType(typeId: 1)
class QuestionnaireModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final List<Question> questions;

  QuestionnaireModel({
    required this.id,
    required this.title,
    required this.description,
    required this.questions,
  });
}

@HiveType(typeId: 2)
class Question extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String text;

  @HiveField(2)
  final List<String> options;

  Question({
    required this.id,
    required this.text,
    required this.options,
  });
}

@HiveType(typeId: 3)
class Answer extends HiveObject {
  @HiveField(0)
  final String questionId;

  @HiveField(1)
  final String selectedOption;

  Answer({
    required this.questionId,
    required this.selectedOption,
  });
}
