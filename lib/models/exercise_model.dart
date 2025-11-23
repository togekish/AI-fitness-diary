import 'package:json_annotation/json_annotation.dart';

part 'exercise_model.g.dart';

@JsonSerializable()
class ExerciseModel {
  final String name;
  final int sets;
  final int reps;
  final int weight;

  const ExerciseModel({
    required this.name,
    required this.sets,
    required this.reps,
    required this.weight,
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json) =>
      _$ExerciseModelFromJson(json);
}
