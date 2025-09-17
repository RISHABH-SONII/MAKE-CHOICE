import 'package:json_annotation/json_annotation.dart';

part 'edit_poll_response.g.dart';

@JsonSerializable()
class EditPollResponse {
  String? message;
  EditPoll? poll;

  EditPollResponse({this.message, this.poll});
  factory EditPollResponse.fromJson(Map<String, dynamic> json) => _$EditPollResponseFromJson(json);
  Map<String, dynamic> toJson() => _$EditPollResponseToJson(this);
}

@JsonSerializable()
class EditPoll {
  String? category;
  String? choice_a;
  String? choice_b;
  String? description;
  int? id;
  String? image;
  String? title;
  dynamic? updated_at;

  EditPoll({this.category, this.choice_a, this.choice_b, this.description, this.id, this.image, this.title, this.updated_at});
  factory EditPoll.fromJson(Map<String, dynamic> json) => _$EditPollFromJson(json);
  Map<String, dynamic> toJson() => _$EditPollToJson(this);
}
