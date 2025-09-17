import 'package:json_annotation/json_annotation.dart';

part 'leave_team_response.g.dart';

@JsonSerializable()
class GetLeaveTeamResponse {
  List<String>? details;
  String? message;

  GetLeaveTeamResponse({this.details, this.message});
  factory GetLeaveTeamResponse.fromJson(Map<String, dynamic> json) => _$GetLeaveTeamResponseFromJson(json);
  Map<String, dynamic> toJson() => _$GetLeaveTeamResponseToJson(this);
}
