import 'package:json_annotation/json_annotation.dart';

part 'test_result_response.g.dart';

@JsonSerializable()
class TestResultResponse {
  int? member_id;
  String? mood;
  String? personality_code;
  String? personality_name;
  int? result_id;
  String? test_date;

  TestResultResponse({this.member_id, this.mood, this.personality_code, this.personality_name, this.result_id, this.test_date});
  factory TestResultResponse.fromJson(Map<String, dynamic> json) => _$TestResultResponseFromJson(json);
  Map<String, dynamic> toJson() => _$TestResultResponseToJson(this);
}
