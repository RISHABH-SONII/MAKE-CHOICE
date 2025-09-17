import 'package:json_annotation/json_annotation.dart';

part 'send_requ_response.g.dart';

@JsonSerializable()
class SendRequestResponse {
  String? message;
  String? status;

  SendRequestResponse({this.message, this.status});

  factory SendRequestResponse.fromJson(Map<String, dynamic> json) => _$SendRequestResponseFromJson(json);
  Map<String, dynamic> toJson() => _$SendRequestResponseToJson(this);
}
