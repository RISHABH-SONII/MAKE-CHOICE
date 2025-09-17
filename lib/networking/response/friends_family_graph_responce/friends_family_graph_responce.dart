// class FriendsFamilyGraphResponce {
//   final List<Compatibility> compatibilities;
//   final int? memberId;
//   final String? personalityCode;
//
//   FriendsFamilyGraphResponce({
//     required this.compatibilities,
//     this.memberId,
//     this.personalityCode,
//   });
//
//   factory FriendsFamilyGraphResponce.fromJson(Map<String, dynamic> json) {
//     return FriendsFamilyGraphResponce(
//       compatibilities: (json['compatibilities'] as List<dynamic>?)?.map((e) => Compatibility.fromJson(e)).toList() ?? [],
//       memberId: json['member_id'] as int?,
//       personalityCode: json['personality_code'] as String?,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'compatibilities': compatibilities.map((e) => e.toJson()).toList(),
//       'member_id': memberId,
//       'personality_code': personalityCode,
//     };
//   }
// }
//
// class Compatibility {
//   final String months;
//   final String value;
//
//   Compatibility({
//     required this.months,
//     required this.value,
//   });
//
//   factory Compatibility.fromJson(Map<String, dynamic> json) {
//     return Compatibility(
//       months: json['months']?.toString() ?? '',
//       value: json['value']?.toString() ?? '0',
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'months': months,
//       'value': value,
//     };
//   }
// }

class FriendsFamilyGraphResponce {
  final int? memberId;
  final String? personalityCode;
  final List<Compatibility>? compatibilities;

  FriendsFamilyGraphResponce({
    this.memberId,
    this.personalityCode,
    this.compatibilities,
  });

  factory FriendsFamilyGraphResponce.fromJson(Map<String, dynamic> json) {
    return FriendsFamilyGraphResponce(
      memberId: json['member_id'] as int?,
      personalityCode: json['personality_code'] as String?,
      compatibilities: (json['compatibilities'] as List<dynamic>?)?.map((e) => Compatibility.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'member_id': memberId,
        'personality_code': personalityCode,
        'compatibilities': compatibilities?.map((e) => e.toJson()).toList(),
      };
}

class Compatibility {
  final String? compatibilityColor;
  final int? compatibilityScore;
  final int? memberId;
  final String? monthYear;
  final String? name;
  final String? personalityCode;

  Compatibility({
    this.compatibilityColor,
    this.compatibilityScore,
    this.memberId,
    this.monthYear,
    this.name,
    this.personalityCode,
  });

  factory Compatibility.fromJson(Map<String, dynamic> json) {
    return Compatibility(
      compatibilityColor: json['compatibility_color'] as String?,
      compatibilityScore: json['compatibility_score'] as int?,
      memberId: json['member_id'] as int?,
      monthYear: json['month_year'] as String?,
      name: json['name'] as String?,
      personalityCode: json['personality_code'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'compatibility_color': compatibilityColor,
        'compatibility_score': compatibilityScore,
        'member_id': memberId,
        'month_year': monthYear,
        'name': name,
        'personality_code': personalityCode,
      };
}
