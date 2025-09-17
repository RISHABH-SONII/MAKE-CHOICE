// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'what_r_ur_symptoms_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WhatRYourSymptomsResponse _$WhatRYourSymptomsResponseFromJson(
        Map<String, dynamic> json) =>
    WhatRYourSymptomsResponse(
      symptoms: (json['symptoms'] as List<dynamic>?)
          ?.map((e) => Symptoms.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$WhatRYourSymptomsResponseToJson(
        WhatRYourSymptomsResponse instance) =>
    <String, dynamic>{
      'symptoms': instance.symptoms,
    };

Symptoms _$SymptomsFromJson(Map<String, dynamic> json) => Symptoms(
      id: json['id'] as String?,
      name: json['name'] as String?,
      isSelected: json['isSelected'] as bool? ?? false,
    );

Map<String, dynamic> _$SymptomsToJson(Symptoms instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'isSelected': instance.isSelected,
    };
