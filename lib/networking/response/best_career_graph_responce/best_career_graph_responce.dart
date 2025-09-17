class BestCareerGraphResponce {
  final List<Career>? bestCareers;

  BestCareerGraphResponce({this.bestCareers});

  factory BestCareerGraphResponce.fromJson(Map<String, dynamic> json) {
    return BestCareerGraphResponce(
      bestCareers: (json['best_careers'] as List<dynamic>?)?.map((item) => Career.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'best_careers': bestCareers?.map((item) => item.toJson()).toList(),
    };
  }
}

class Career {
  final String? career;
  final int? careerRank;

  Career({this.career, this.careerRank});

  factory Career.fromJson(Map<String, dynamic> json) {
    return Career(
      career: json['career'] as String?,
      careerRank: json['career_rank'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'career': career,
      'career_rank': careerRank,
    };
  }
}
