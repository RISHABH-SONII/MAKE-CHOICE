// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_compatibility.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CompatibilityResponse _$CompatibilityResponseFromJson(
        Map<String, dynamic> json) =>
    CompatibilityResponse(
      dates:
          (json['dates'] as List<dynamic>?)?.map((e) => e as String).toList(),
      name: json['name'] as String?,
      scores: json['scores'] as List<dynamic>?,
      testTaken: json['testTaken'] as bool?,
      users: json['users'] as List<dynamic>?,
    );

Map<String, dynamic> _$CompatibilityResponseToJson(
        CompatibilityResponse instance) =>
    <String, dynamic>{
      'dates': instance.dates,
      'name': instance.name,
      'scores': instance.scores,
      'testTaken': instance.testTaken,
      'users': instance.users,
    };
