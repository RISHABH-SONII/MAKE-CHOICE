// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'leave_team_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetLeaveTeamResponse _$GetLeaveTeamResponseFromJson(
        Map<String, dynamic> json) =>
    GetLeaveTeamResponse(
      details:
          (json['details'] as List<dynamic>?)?.map((e) => e as String).toList(),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$GetLeaveTeamResponseToJson(
        GetLeaveTeamResponse instance) =>
    <String, dynamic>{
      'details': instance.details,
      'message': instance.message,
    };
