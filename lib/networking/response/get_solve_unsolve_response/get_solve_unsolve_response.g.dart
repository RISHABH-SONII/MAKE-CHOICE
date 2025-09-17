// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_solve_unsolve_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SolveUnSolveResponse _$SolveUnSolveResponseFromJson(
        Map<String, dynamic> json) =>
    SolveUnSolveResponse(
      issues: (json['issues'] as List<dynamic>?)
          ?.map((e) => SolveUnSolveIssues.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SolveUnSolveResponseToJson(
        SolveUnSolveResponse instance) =>
    <String, dynamic>{
      'issues': instance.issues,
    };

SolveUnSolveIssues _$SolveUnSolveIssuesFromJson(Map<String, dynamic> json) =>
    SolveUnSolveIssues(
      is_solved: json['is_solved'] as bool?,
      issue_id: json['issue_id'] as String?,
      issue_name: json['issue_name'] as String?,
    );

Map<String, dynamic> _$SolveUnSolveIssuesToJson(SolveUnSolveIssues instance) =>
    <String, dynamic>{
      'is_solved': instance.is_solved,
      'issue_id': instance.issue_id,
      'issue_name': instance.issue_name,
    };
