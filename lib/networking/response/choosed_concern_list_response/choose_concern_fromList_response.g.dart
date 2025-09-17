// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'choose_concern_fromList_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetChooseSymptomListResponse _$GetChooseSymptomListResponseFromJson(
        Map<String, dynamic> json) =>
    GetChooseSymptomListResponse(
      category: json['category'] as String?,
      issues: (json['issues'] as List<dynamic>?)
          ?.map((e) => IssuesConcernList.fromJson(e as Map<String, dynamic>))
          .toList(),
      issues_name_list: (json['issues_name_list'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      latest_issue_id: json['latest_issue_id'] as String?,
    );

Map<String, dynamic> _$GetChooseSymptomListResponseToJson(
        GetChooseSymptomListResponse instance) =>
    <String, dynamic>{
      'category': instance.category,
      'issues': instance.issues,
      'issues_name_list': instance.issues_name_list,
      'latest_issue_id': instance.latest_issue_id,
    };

IssuesConcernList _$IssuesConcernListFromJson(Map<String, dynamic> json) =>
    IssuesConcernList(
      id: json['id'] as String?,
      name: json['name'] as String?,
    );

Map<String, dynamic> _$IssuesConcernListToJson(IssuesConcernList instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
    };
