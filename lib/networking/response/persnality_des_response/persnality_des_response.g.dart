// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'persnality_des_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PersnalityDescriptionResponse _$PersnalityDescriptionResponseFromJson(
        Map<String, dynamic> json) =>
    PersnalityDescriptionResponse(
      Characteristics: (json['Characteristics'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      strengths: (json['strengths'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      type: json['type'] as String?,
      weaknesses: (json['weaknesses'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$PersnalityDescriptionResponseToJson(
        PersnalityDescriptionResponse instance) =>
    <String, dynamic>{
      'Characteristics': instance.Characteristics,
      'strengths': instance.strengths,
      'type': instance.type,
      'weaknesses': instance.weaknesses,
    };
