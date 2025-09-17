// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_team_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeamListResponse _$TeamListResponseFromJson(Map<String, dynamic> json) =>
    TeamListResponse(
      companies: (json['companies'] as List<dynamic>?)
          ?.map((e) => Companies.fromJson(e as Map<String, dynamic>))
          .toList(),
      userId: (json['userId'] as num?)?.toInt(),
      userName: json['userName'] as String?,
    );

Map<String, dynamic> _$TeamListResponseToJson(TeamListResponse instance) =>
    <String, dynamic>{
      'companies': instance.companies,
      'userId': instance.userId,
      'userName': instance.userName,
    };

Companies _$CompaniesFromJson(Map<String, dynamic> json) => Companies(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
    );

Map<String, dynamic> _$CompaniesToJson(Companies instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
    };
