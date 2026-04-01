import 'package:json_annotation/json_annotation.dart';

part 'approve_request_response.g.dart';

@JsonSerializable()
class ApproveDataResponse {
  int? id;
  int? member_1_id;
  int? member_2_id;
  String? sendBy;
  String? sendOn;
  String? sendTo;

  ApproveDataResponse({this.id, this.sendBy, this.sendOn, this.sendTo, this.member_1_id, this.member_2_id});
  factory ApproveDataResponse.fromJson(Map<String, dynamic> json) => _$ApproveDataResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ApproveDataResponseToJson(this);
}
