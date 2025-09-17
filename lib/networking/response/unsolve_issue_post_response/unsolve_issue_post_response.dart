import 'package:json_annotation/json_annotation.dart';

part 'unsolve_issue_post_response.g.dart';

@JsonSerializable()
class UnSolveIssuePostResponse {
  String? message;

  UnSolveIssuePostResponse({this.message});
  factory UnSolveIssuePostResponse.fromJson(Map<String, dynamic> json) => _$UnSolveIssuePostResponseFromJson(json);
  Map<String, dynamic> toJson() => _$UnSolveIssuePostResponseToJson(this);
}
