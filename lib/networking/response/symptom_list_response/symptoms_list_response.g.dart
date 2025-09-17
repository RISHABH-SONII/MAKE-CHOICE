// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'symptoms_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SymptomsListResponse _$SymptomsListResponseFromJson(
        Map<String, dynamic> json) =>
    SymptomsListResponse(
      canPost: json['canPost'] as bool?,
      issues: (json['issues'] as List<dynamic>?)
          ?.map((e) => Issues.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SymptomsListResponseToJson(
        SymptomsListResponse instance) =>
    <String, dynamic>{
      'canPost': instance.canPost,
      'issues': instance.issues,
    };

Issues _$IssuesFromJson(Map<String, dynamic> json) => Issues(
      id: json['id'] as String?,
      name: json['name'] as String?,
    );

Map<String, dynamic> _$IssuesToJson(Issues instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
    };
