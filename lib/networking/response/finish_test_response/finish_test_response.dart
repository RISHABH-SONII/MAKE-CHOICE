import 'package:json_annotation/json_annotation.dart';

part 'finish_test_response.g.dart';

@JsonSerializable()
class FinishTestResponse {
  bool? first_time;
  String? message;
  String? mood;
  String? personality_code;
  String? personality_name;
  int? result_id;

  FinishTestResponse({this.first_time, this.message, this.mood, this.personality_code, this.personality_name, this.result_id});
  factory FinishTestResponse.fromJson(Map<String, dynamic> json) => _$FinishTestResponseFromJson(json);
  Map<String, dynamic> toJson() => _$FinishTestResponseToJson(this);
}
