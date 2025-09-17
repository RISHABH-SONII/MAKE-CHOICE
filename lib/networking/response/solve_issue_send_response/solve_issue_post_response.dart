import 'package:json_annotation/json_annotation.dart';

part 'solve_issue_post_response.g.dart';

@JsonSerializable()
class SolveIssuePostResponse {
  String? message;

  SolveIssuePostResponse({this.message});
  factory SolveIssuePostResponse.fromJson(Map<String, dynamic> json) => _$SolveIssuePostResponseFromJson(json);
  Map<String, dynamic> toJson() => _$SolveIssuePostResponseToJson(this);
}
