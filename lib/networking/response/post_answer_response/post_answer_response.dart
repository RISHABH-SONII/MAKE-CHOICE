import 'package:json_annotation/json_annotation.dart';

part 'post_answer_response.g.dart';

@JsonSerializable()
class PostAnswerResponse {
  int? answer_id;
  String? message;
  int? post_id;

  PostAnswerResponse({this.answer_id, this.message, this.post_id});
  factory PostAnswerResponse.fromJson(Map<String, dynamic> json) => _$PostAnswerResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PostAnswerResponseToJson(this);
}
