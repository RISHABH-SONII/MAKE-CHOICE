class UserProfile {
  final String name;
  final String avatarName;
  final String email;
  final String dob;
  final String gender;
  final String teamName;

  UserProfile({
    required this.name,
    required this.avatarName,
    required this.email,
    required this.dob,
    required this.gender,
    required this.teamName,
  });

  // Factory method to create a UserProfile from JSON (for API)
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] ?? '',
      avatarName: json['avatarName'] ?? '',
      email: json['email'] ?? '',
      dob: json['dob'] ?? '',
      gender: json['gender'] ?? '',
      teamName: json['teamName'] ?? '',
    );
  }
}