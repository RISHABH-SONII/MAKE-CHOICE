import 'package:json_annotation/json_annotation.dart';

part 'treatment_response.g.dart';

@JsonSerializable()
class TreatmentResponse {
  GenericTreatments? generic_treatments;
  MemberIssueTreatment? member_issue_treatment;
  VerifiedTreatments? verified_treatments;

  TreatmentResponse({this.generic_treatments, this.member_issue_treatment, this.verified_treatments});
  factory TreatmentResponse.fromJson(Map<String, dynamic> json) => _$TreatmentResponseFromJson(json);
  Map<String, dynamic> toJson() => _$TreatmentResponseToJson(this);
}

@JsonSerializable()
class GenericTreatments {
  List<Details>? details;
  List<String>? ids;

  GenericTreatments({this.details, this.ids});
  factory GenericTreatments.fromJson(Map<String, dynamic> json) => _$GenericTreatmentsFromJson(json);
  Map<String, dynamic> toJson() => _$GenericTreatmentsToJson(this);
}

@JsonSerializable()
class Details {
  String? detail;
  String? id;
  String? name;

  Details({this.detail, this.id, this.name});
  factory Details.fromJson(Map<String, dynamic> json) => _$DetailsFromJson(json);
  Map<String, dynamic> toJson() => _$DetailsToJson(this);
}

@JsonSerializable()
class MemberIssueTreatment {
  bool? is_solved;
  String? issue_id;
  String? issue_name;

  MemberIssueTreatment({this.is_solved, this.issue_id, this.issue_name});
  factory MemberIssueTreatment.fromJson(Map<String, dynamic> json) => _$MemberIssueTreatmentFromJson(json);
  Map<String, dynamic> toJson() => _$MemberIssueTreatmentToJson(this);
}

@JsonSerializable()
class VerifiedTreatments {
  List<dynamic>? details;
  List<dynamic>? ids;

  VerifiedTreatments({this.details, this.ids});
  factory VerifiedTreatments.fromJson(Map<String, dynamic> json) => _$VerifiedTreatmentsFromJson(json);
  Map<String, dynamic> toJson() => _$VerifiedTreatmentsToJson(this);
}
