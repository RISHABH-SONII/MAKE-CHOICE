// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'treatment_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TreatmentResponse _$TreatmentResponseFromJson(Map<String, dynamic> json) =>
    TreatmentResponse(
      generic_treatments: json['generic_treatments'] == null
          ? null
          : GenericTreatments.fromJson(
              json['generic_treatments'] as Map<String, dynamic>),
      member_issue_treatment: json['member_issue_treatment'] == null
          ? null
          : MemberIssueTreatment.fromJson(
              json['member_issue_treatment'] as Map<String, dynamic>),
      verified_treatments: json['verified_treatments'] == null
          ? null
          : VerifiedTreatments.fromJson(
              json['verified_treatments'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$TreatmentResponseToJson(TreatmentResponse instance) =>
    <String, dynamic>{
      'generic_treatments': instance.generic_treatments,
      'member_issue_treatment': instance.member_issue_treatment,
      'verified_treatments': instance.verified_treatments,
    };

GenericTreatments _$GenericTreatmentsFromJson(Map<String, dynamic> json) =>
    GenericTreatments(
      details: (json['details'] as List<dynamic>?)
          ?.map((e) => Details.fromJson(e as Map<String, dynamic>))
          .toList(),
      ids: (json['ids'] as List<dynamic>?)?.map((e) => e as String).toList(),
    );

Map<String, dynamic> _$GenericTreatmentsToJson(GenericTreatments instance) =>
    <String, dynamic>{
      'details': instance.details,
      'ids': instance.ids,
    };

Details _$DetailsFromJson(Map<String, dynamic> json) => Details(
      detail: json['detail'] as String?,
      id: json['id'] as String?,
      name: json['name'] as String?,
    );

Map<String, dynamic> _$DetailsToJson(Details instance) => <String, dynamic>{
      'detail': instance.detail,
      'id': instance.id,
      'name': instance.name,
    };

MemberIssueTreatment _$MemberIssueTreatmentFromJson(
        Map<String, dynamic> json) =>
    MemberIssueTreatment(
      is_solved: json['is_solved'] as bool?,
      issue_id: json['issue_id'] as String?,
      issue_name: json['issue_name'] as String?,
    );

Map<String, dynamic> _$MemberIssueTreatmentToJson(
        MemberIssueTreatment instance) =>
    <String, dynamic>{
      'is_solved': instance.is_solved,
      'issue_id': instance.issue_id,
      'issue_name': instance.issue_name,
    };

VerifiedTreatments _$VerifiedTreatmentsFromJson(Map<String, dynamic> json) =>
    VerifiedTreatments(
      details: json['details'] as List<dynamic>?,
      ids: json['ids'] as List<dynamic>?,
    );

Map<String, dynamic> _$VerifiedTreatmentsToJson(VerifiedTreatments instance) =>
    <String, dynamic>{
      'details': instance.details,
      'ids': instance.ids,
    };
