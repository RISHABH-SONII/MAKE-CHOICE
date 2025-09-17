import 'package:json_annotation/json_annotation.dart';

part 'all_ans_of_ques_response.g.dart';

@JsonSerializable()
class AllAnswerOfQueResponse {
  PostForAllAns? post;

  AllAnswerOfQueResponse({this.post});
  factory AllAnswerOfQueResponse.fromJson(Map<String, dynamic> json) => _$AllAnswerOfQueResponseFromJson(json);
  Map<String, dynamic> toJson() => _$AllAnswerOfQueResponseToJson(this);
}

@JsonSerializable()
class PostForAllAns {
  List<AllAnswersQuestion>? answers;
  int? author_id;
  String? author_name;
  String? content;
  String? created_at;
  int? id;
  String? issue_id;
  int? personality_id;

  PostForAllAns({this.answers, this.author_id, this.author_name, this.content, this.created_at, this.id, this.issue_id, this.personality_id});
  factory PostForAllAns.fromJson(Map<String, dynamic> json) => _$PostForAllAnsFromJson(json);
  Map<String, dynamic> toJson() => _$PostForAllAnsToJson(this);
}

@JsonSerializable()
class AllAnswersQuestion {
  String? answered_on;
  String? author;
  String? author_image;
  String? content;
  int? reaction_count;
  int? dislike_count;
  int? id;

  AllAnswersQuestion({this.answered_on, this.author, this.author_image, this.content, this.reaction_count, this.dislike_count, this.id});
  factory AllAnswersQuestion.fromJson(Map<String, dynamic> json) => _$AllAnswersQuestionFromJson(json);
  Map<String, dynamic> toJson() => _$AllAnswersQuestionToJson(this);
}
