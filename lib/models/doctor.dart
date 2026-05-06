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
  final String? imageAsset; // local asset path
  final String about;
  final List<String> availableDays;
  final List<String> availableTimeSlots;
  final String location; // city / area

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
    this.imageAsset,
    required this.about,
    required this.availableDays,
    required this.availableTimeSlots,
    required this.location,
  });

  Doctor copyWith({bool? isOnline}) => Doctor(
        id: id,
        name: name,
        specialty: specialty,
        hospital: hospital,
        rating: rating,
        reviews: reviews,
        experienceYears: experienceYears,
        fee: fee,
        isVerified: isVerified,
        isOnline: isOnline ?? this.isOnline,
        imageAsset: imageAsset,
        about: about,
        availableDays: availableDays,
        availableTimeSlots: availableTimeSlots,
        location: location,
      );
}
