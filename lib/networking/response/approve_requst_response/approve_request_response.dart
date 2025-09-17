import 'package:json_annotation/json_annotation.dart';

part 'approve_request_response.g.dart';

@JsonSerializable()
class ApproveDataResponse {
  int? id;
  String? sendBy;
  String? sendOn;
  String? sendTo;

  ApproveDataResponse({this.id, this.sendBy, this.sendOn, this.sendTo});
  factory ApproveDataResponse.fromJson(Map<String, dynamic> json) => _$ApproveDataResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ApproveDataResponseToJson(this);
}
