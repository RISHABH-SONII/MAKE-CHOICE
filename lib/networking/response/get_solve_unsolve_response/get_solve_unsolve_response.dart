import 'package:json_annotation/json_annotation.dart';

part 'get_solve_unsolve_response.g.dart';

@JsonSerializable()
class SolveUnSolveResponse {
  List<SolveUnSolveIssues>? issues;

  SolveUnSolveResponse({this.issues});
  factory SolveUnSolveResponse.fromJson(Map<String, dynamic> json) => _$SolveUnSolveResponseFromJson(json);
  Map<String, dynamic> toJson() => _$SolveUnSolveResponseToJson(this);
}

@JsonSerializable()
class SolveUnSolveIssues {
  bool? is_solved;
  String? issue_id;
  String? issue_name;

  SolveUnSolveIssues({this.is_solved, this.issue_id, this.issue_name});
  factory SolveUnSolveIssues.fromJson(Map<String, dynamic> json) => _$SolveUnSolveIssuesFromJson(json);
  Map<String, dynamic> toJson() => _$SolveUnSolveIssuesToJson(this);
}
