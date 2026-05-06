class Doctor {
  final String id;
  final String name;
  final String specialty;
  final String hospital;
  final double rating;
  final int reviews;
  final int experienceYears;
  final double fee; // consultation fee in PKR
  final bool isVerified;
  final bool isOnline;
  final bool isActive; // admin can deactivate doctors
  final String? imageAsset; // local asset path (null for admin-added doctors)
  final String about;
  final List<String> availableDays;
  final List<String> availableTimeSlots;
  final String location; // city / area
  final String email; // doctor login email

  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.hospital,
    required this.rating,
    required this.reviews,
    required this.experienceYears,
    required this.fee,
    this.isVerified = true,
    this.isOnline = false,
    this.isActive = true,
    this.imageAsset,
    required this.about,
    required this.availableDays,
    required this.availableTimeSlots,
    required this.location,
    this.email = '',
  });

  // ── Full copyWith ────────────────────────────────────────────────────────────
  Doctor copyWith({
    String? id,
    String? name,
    String? specialty,
    String? hospital,
    double? rating,
    int? reviews,
    int? experienceYears,
    double? fee,
    bool? isVerified,
    bool? isOnline,
    bool? isActive,
    String? imageAsset,
    bool clearImageAsset = false,
    String? about,
    List<String>? availableDays,
    List<String>? availableTimeSlots,
    String? location,
    String? email,
  }) =>
      Doctor(
        id: id ?? this.id,
        name: name ?? this.name,
        specialty: specialty ?? this.specialty,
        hospital: hospital ?? this.hospital,
        rating: rating ?? this.rating,
        reviews: reviews ?? this.reviews,
        experienceYears: experienceYears ?? this.experienceYears,
        fee: fee ?? this.fee,
        isVerified: isVerified ?? this.isVerified,
        isOnline: isOnline ?? this.isOnline,
        isActive: isActive ?? this.isActive,
        imageAsset: clearImageAsset ? null : (imageAsset ?? this.imageAsset),
        about: about ?? this.about,
        availableDays: availableDays ?? this.availableDays,
        availableTimeSlots: availableTimeSlots ?? this.availableTimeSlots,
        location: location ?? this.location,
        email: email ?? this.email,
      );

  // ── JSON serialization ───────────────────────────────────────────────────────
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'specialty': specialty,
        'hospital': hospital,
        'rating': rating,
        'reviews': reviews,
        'experienceYears': experienceYears,
        'fee': fee,
        'isVerified': isVerified,
        'isOnline': isOnline,
        'isActive': isActive,
        'imageAsset': imageAsset,
        'about': about,
        'availableDays': availableDays,
        'availableTimeSlots': availableTimeSlots,
        'location': location,
        'email': email,
      };

  factory Doctor.fromJson(Map<String, dynamic> json) => Doctor(
        id: json['id'] as String,
        name: json['name'] as String,
        specialty: json['specialty'] as String,
        hospital: json['hospital'] as String,
        rating: (json['rating'] as num).toDouble(),
        reviews: json['reviews'] as int,
        experienceYears: json['experienceYears'] as int,
        fee: (json['fee'] as num).toDouble(),
        isVerified: json['isVerified'] as bool? ?? true,
        isOnline: json['isOnline'] as bool? ?? false,
        isActive: json['isActive'] as bool? ?? true,
        imageAsset: json['imageAsset'] as String?,
        about: json['about'] as String,
        availableDays: List<String>.from(json['availableDays'] as List),
        availableTimeSlots:
            List<String>.from(json['availableTimeSlots'] as List),
        location: json['location'] as String,
        email: json['email'] as String? ?? '',
      );
}
