import 'package:json_annotation/json_annotation.dart';

part 'send_concern_response.g.dart';

@JsonSerializable()
class SendConcernResponse {
  String? issue_id;
  String? message;

  SendConcernResponse({this.issue_id, this.message});
  factory SendConcernResponse.fromJson(Map<String, dynamic> json) => _$SendConcernResponseFromJson(json);
  Map<String, dynamic> toJson() => _$SendConcernResponseToJson(this);
}
