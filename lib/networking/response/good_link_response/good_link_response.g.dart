// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'good_link_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GoodLinkResponse _$GoodLinkResponseFromJson(Map<String, dynamic> json) =>
    GoodLinkResponse(
      good_links: (json['good_links'] as List<dynamic>?)
          ?.map((e) => GoodLinks.fromJson(e as Map<String, dynamic>))
          .toList(),
      issue_cards: (json['issue_cards'] as List<dynamic>?)
          ?.map((e) => IssueCards.fromJson(e as Map<String, dynamic>))
          .toList(),
      testimonials: (json['testimonials'] as List<dynamic>?)
          ?.map((e) => Testimonials.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GoodLinkResponseToJson(GoodLinkResponse instance) =>
    <String, dynamic>{
      'good_links': instance.good_links,
      'issue_cards': instance.issue_cards,
      'testimonials': instance.testimonials,
    };

GoodLinks _$GoodLinksFromJson(Map<String, dynamic> json) => GoodLinks(
      description: json['description'] as String?,
      id: (json['id'] as num?)?.toInt(),
      thumbnail: json['thumbnail'] as String?,
      url: json['url'] as String?,
    );

Map<String, dynamic> _$GoodLinksToJson(GoodLinks instance) => <String, dynamic>{
      'description': instance.description,
      'id': instance.id,
      'thumbnail': instance.thumbnail,
      'url': instance.url,
    };

IssueCards _$IssueCardsFromJson(Map<String, dynamic> json) => IssueCards(
      description: json['description'] as String?,
      title: json['title'] as String?,
      image: json['image'] as String?,
    );

Map<String, dynamic> _$IssueCardsToJson(IssueCards instance) =>
    <String, dynamic>{
      'description': instance.description,
      'title': instance.title,
      'image': instance.image,
    };

Testimonials _$TestimonialsFromJson(Map<String, dynamic> json) => Testimonials(
      content: json['content'] as String?,
      date: json['date'] as String?,
      id: (json['id'] as num?)?.toInt(),
      is_shown: json['is_shown'] as bool?,
      member: (json['member'] as num?)?.toInt(),
    );

Map<String, dynamic> _$TestimonialsToJson(Testimonials instance) =>
    <String, dynamic>{
      'content': instance.content,
      'date': instance.date,
      'id': instance.id,
      'is_shown': instance.is_shown,
      'member': instance.member,
    };
