import 'package:json_annotation/json_annotation.dart';

part 'create_poll_response.g.dart';

@JsonSerializable()
class CreatePollResponse {
  String? message;
  Poll? poll;

  CreatePollResponse({this.message, this.poll});
  factory CreatePollResponse.fromJson(Map<String, dynamic> json) => _$CreatePollResponseFromJson(json);
  Map<String, dynamic> toJson() => _$CreatePollResponseToJson(this);
}

@JsonSerializable()
class Poll {
  String? category;
  String? choice_a;
  String? choice_b;
  String? created_by;
  String? description;
  int? id;
  String? title;

  Poll({this.category, this.choice_a, this.choice_b, this.created_by, this.description, this.id, this.title});
  factory Poll.fromJson(Map<String, dynamic> json) => _$PollFromJson(json);
  Map<String, dynamic> toJson() => _$PollToJson(this);
}
