import 'package:json_annotation/json_annotation.dart';

part 'get_post_question_response.g.dart';

@JsonSerializable()
class GetPostQuestionResponse {
  Post? post;

  GetPostQuestionResponse({this.post});
  factory GetPostQuestionResponse.fromJson(Map<String, dynamic> json) => _$GetPostQuestionResponseFromJson(json);
  Map<String, dynamic> toJson() => _$GetPostQuestionResponseToJson(this);
}

@JsonSerializable()
class Post {
  List<Answers>? answers;
  int? author_id;
  String? author_name;
  String? content;
  String? created_at;
  int? id;
  String? issue_id;
  int? personality_id;

  Post({this.answers, this.author_id, this.author_name, this.content, this.created_at, this.id, this.issue_id, this.personality_id});

  factory Post.fromJson(Map<String, dynamic> json) => _$PostFromJson(json);
  Map<String, dynamic> toJson() => _$PostToJson(this);
}

@JsonSerializable()
class Answers {
  String? answered_on;
  String? author;
  String? content;

  Answers({this.answered_on, this.author, this.content});
  factory Answers.fromJson(Map<String, dynamic> json) => _$AnswersFromJson(json);
  Map<String, dynamic> toJson() => _$AnswersToJson(this);
}
