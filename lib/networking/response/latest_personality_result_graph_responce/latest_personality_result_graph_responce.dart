class CompatibilityScore {
  final String? code1;
  final String? code2;
  final String? color;
  final String? monthYear;
  final String? person2;
  final int? score;

  CompatibilityScore({
    this.code1,
    this.code2,
    this.color,
    this.monthYear,
    this.person2,
    this.score,
  });

  factory CompatibilityScore.fromJson(Map<String, dynamic> json) {
    return CompatibilityScore(
      code1: json['code_1'] as String?,
      code2: json['code_2'] as String?,
      color: json['color'] as String?,
      monthYear: json['month_year'] as String?,
      person2: json['person_2'] as String?,
      score: json['score'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code_1': code1,
      'code_2': code2,
      'color': color,
      'month_year': monthYear,
      'person_2': person2,
      'score': score,
    };
  }
}

class LatestPersonalityResultGraphResponse {
  final List<CompatibilityScore>? compatibilityScores;
  final DateTime? dateTestTaken;
  final String? mood;
  final String? personality;

  LatestPersonalityResultGraphResponse({
    this.compatibilityScores,
    this.dateTestTaken,
    this.mood,
    this.personality,
  });

  factory LatestPersonalityResultGraphResponse.fromJson(Map<String, dynamic> json) {
    return LatestPersonalityResultGraphResponse(
      compatibilityScores: (json['compatibility_scores'] as List<dynamic>?)?.map((e) => CompatibilityScore.fromJson(e as Map<String, dynamic>)).toList(),
      dateTestTaken: json['date_test_taken'] != null ? DateTime.tryParse(json['date_test_taken']) : null,
      mood: json['mood'] as String?,
      personality: json['personality'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'compatibility_scores': compatibilityScores?.map((e) => e.toJson()).toList(),
      'date_test_taken': dateTestTaken?.toIso8601String(),
      'mood': mood,
      'personality': personality,
    };
  }
}
