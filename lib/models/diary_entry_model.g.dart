// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_entry_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DiaryEntryModel _$DiaryEntryModelFromJson(Map<String, dynamic> json) =>
    DiaryEntryModel(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      body: (json['body'] as List<dynamic>)
          .map((e) => ExerciseModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$DiaryEntryModelToJson(DiaryEntryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'date': instance.date.toIso8601String(),
      'body': instance.body,
      'notes': instance.notes,
    };
