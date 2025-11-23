import 'package:fitness_ai_diary/models/exercise_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'diary_entry_model.g.dart';

@JsonSerializable()
class DiaryEntryModel {
  final String id;
  final DateTime date;
  final List<ExerciseModel> body;
  final String? notes;

  const DiaryEntryModel({
    required this.id,
    required this.date,
    required this.body,
    this.notes,
  });

  factory DiaryEntryModel.fromJson(Map<String, dynamic> json) =>
      _$DiaryEntryModelFromJson(json);
}
