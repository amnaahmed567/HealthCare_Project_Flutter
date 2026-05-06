class UserProfile {
  final String id;
  final String name;
  final String email;
  final String? photoPath; // local file path or null (uses avatar.jpeg asset)
  final String bloodGroup;
  final double weightKg;
  final int heartRateBpm;
  final int age;
  final String gender; // 'Male' | 'Female' | 'Other'
  final String phone;
  final Set<String> savedDoctorIds;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.photoPath,
    this.bloodGroup = 'A+',
    this.weightKg = 70,
    this.heartRateBpm = 72,
    this.age = 25,
    this.gender = 'Male',
    this.phone = '',
    this.savedDoctorIds = const {},
  });

  /// Percentage of profile fields filled (0.0 – 1.0).
  double get completionFraction {
    int filled = 0;
    if (name.isNotEmpty) filled++;
    if (email.isNotEmpty) filled++;
    if (phone.isNotEmpty) filled++;
    if (photoPath != null) filled++;
    if (bloodGroup.isNotEmpty) filled++;
    if (age > 0) filled++;
    if (gender.isNotEmpty) filled++;
    const total = 7;
    return filled / total;
  }

  int get completionPercent => (completionFraction * 100).round();

  UserProfile copyWith({
    String? name,
    String? email,
    String? photoPath,
    String? bloodGroup,
    double? weightKg,
    int? heartRateBpm,
    int? age,
    String? gender,
    String? phone,
    Set<String>? savedDoctorIds,
    bool clearPhoto = false,
  }) =>
      UserProfile(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
        bloodGroup: bloodGroup ?? this.bloodGroup,
        weightKg: weightKg ?? this.weightKg,
        heartRateBpm: heartRateBpm ?? this.heartRateBpm,
        age: age ?? this.age,
        gender: gender ?? this.gender,
        phone: phone ?? this.phone,
        savedDoctorIds: savedDoctorIds ?? this.savedDoctorIds,
      );
}
