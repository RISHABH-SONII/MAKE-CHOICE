import 'package:json_annotation/json_annotation.dart';

part 'sendByMe_req_response.g.dart';

@JsonSerializable()
class SendByMeResponse {
  int? id;
  String? sendOn;
  String? sendTo;

  SendByMeResponse({this.id, this.sendOn, this.sendTo});
  factory SendByMeResponse.fromJson(Map<String, dynamic> json) => _$SendByMeResponseFromJson(json);
  Map<String, dynamic> toJson() => _$SendByMeResponseToJson(this);
}
