import 'package:json_annotation/json_annotation.dart';

part 'post_question_response.g.dart';

@JsonSerializable()
class PostQuestionResponse {
  String? message;
  int? post_id;
  String? redirect_url;

  PostQuestionResponse({this.message, this.post_id, this.redirect_url});
  factory PostQuestionResponse.fromJson(Map<String, dynamic> json) => _$PostQuestionResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PostQuestionResponseToJson(this);
}
