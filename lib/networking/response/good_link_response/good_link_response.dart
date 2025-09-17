import 'package:json_annotation/json_annotation.dart';

part 'good_link_response.g.dart';

@JsonSerializable()
class GoodLinkResponse {
  List<GoodLinks>? good_links;
  List<IssueCards>? issue_cards;
  List<Testimonials>? testimonials;

  GoodLinkResponse({this.good_links, this.issue_cards, this.testimonials});
  factory GoodLinkResponse.fromJson(Map<String, dynamic> json) => _$GoodLinkResponseFromJson(json);
  Map<String, dynamic> toJson() => _$GoodLinkResponseToJson(this);
}

@JsonSerializable()
class GoodLinks {
  String? description;
  int? id;
  String? thumbnail;
  String? url;

  GoodLinks({this.description, this.id, this.thumbnail, this.url});
  factory GoodLinks.fromJson(Map<String, dynamic> json) => _$GoodLinksFromJson(json);
  Map<String, dynamic> toJson() => _$GoodLinksToJson(this);
}

@JsonSerializable()
class IssueCards {
  String? description;
  String? title;
  String? image;

  IssueCards({this.description, this.title, this.image});
  factory IssueCards.fromJson(Map<String, dynamic> json) => _$IssueCardsFromJson(json);
  Map<String, dynamic> toJson() => _$IssueCardsToJson(this);
}

@JsonSerializable()
class Testimonials {
  String? content;
  String? date;
  int? id;
  bool? is_shown;
  int? member;

  Testimonials({this.content, this.date, this.id, this.is_shown, this.member});
  factory Testimonials.fromJson(Map<String, dynamic> json) => _$TestimonialsFromJson(json);
  Map<String, dynamic> toJson() => _$TestimonialsToJson(this);
}
