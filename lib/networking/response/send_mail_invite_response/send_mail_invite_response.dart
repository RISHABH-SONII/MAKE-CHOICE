import 'package:json_annotation/json_annotation.dart';

part 'send_mail_invite_response.g.dart';

@JsonSerializable()
class SendMailInviteResponse {
  String? message;

  SendMailInviteResponse({this.message});
  factory SendMailInviteResponse.fromJson(Map<String, dynamic> json) => _$SendMailInviteResponseFromJson(json);
  Map<String, dynamic> toJson() => _$SendMailInviteResponseToJson(this);
}
