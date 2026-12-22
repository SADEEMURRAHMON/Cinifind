/// Roles a profile can represent. Deliberately no catch-all "Other" —
/// every role maps to one of the ones the blueprint actually locked,
/// so directory search/filtering stays meaningful.
enum TalentRole { actor, cameraman, editor, director, musician }

TalentRole roleFromString(String value) {
  return TalentRole.values.firstWhere(
    (r) => r.name == value,
    orElse: () => TalentRole.actor,
  );
}

String roleLabel(TalentRole role) {
  switch (role) {
    case TalentRole.actor:
      return 'Actor';
    case TalentRole.cameraman:
      return 'Cameraman';
    case TalentRole.editor:
      return 'Editor';
    case TalentRole.director:
      return 'Director';
    case TalentRole.musician:
      return 'Musician';
  }
}

class Profile {
  final String id; // matches auth.users.id
  final String fullName;
  final int age;
  final String gender;
  final TalentRole role;
  final int experienceYears;
  final String city;
  final String locality;
  final List<String> skillTags;
  final String bio;
  final String? portfolioUrl;
  final String? videoUrl;
  final List<String> photoUrls;
  final double avgRating;
  final int completedBookings;
  final DateTime createdAt;

  Profile({
    required this.id,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.role,
    required this.experienceYears,
    required this.city,
    required this.locality,
    required this.skillTags,
    required this.bio,
    this.portfolioUrl,
    this.videoUrl,
    this.photoUrls = const [],
    this.avgRating = 0,
    this.completedBookings = 0,
    required this.createdAt,
  });

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] as String,
      fullName: map['full_name'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 0,
      gender: map['gender'] as String? ?? '',
      role: roleFromString(map['role'] as String? ?? 'actor'),
      experienceYears: (map['experience_years'] as num?)?.toInt() ?? 0,
      city: map['city'] as String? ?? '',
      locality: map['locality'] as String? ?? '',
      skillTags: (map['skill_tags'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      bio: map['bio'] as String? ?? '',
      portfolioUrl: map['portfolio_url'] as String?,
      videoUrl: map['video_url'] as String?,
      photoUrls: (map['photo_urls'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      avgRating: (map['avg_rating'] as num?)?.toDouble() ?? 0,
      completedBookings: (map['completed_bookings'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'id': id,
      'full_name': fullName,
      'age': age,
      'gender': gender,
      'role': role.name,
      'experience_years': experienceYears,
      'city': city,
      'locality': locality,
      'skill_tags': skillTags,
      'bio': bio,
      'portfolio_url': portfolioUrl,
      'video_url': videoUrl,
      'photo_urls': photoUrls,
    };
  }

  Profile copyWith({
    String? locality,
    List<String>? skillTags,
    String? portfolioUrl,
    String? videoUrl,
    List<String>? photoUrls,
  }) {
    return Profile(
      id: id,
      fullName: fullName,
      age: age,
      gender: gender,
      role: role,
      experienceYears: experienceYears,
      city: city,
      locality: locality ?? this.locality,
      skillTags: skillTags ?? this.skillTags,
      bio: bio,
      portfolioUrl: portfolioUrl ?? this.portfolioUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      photoUrls: photoUrls ?? this.photoUrls,
      avgRating: avgRating,
      completedBookings: completedBookings,
      createdAt: createdAt,
    );
  }
}
