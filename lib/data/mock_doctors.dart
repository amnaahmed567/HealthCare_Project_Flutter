import '../models/doctor.dart';

/// All doctors — password for every doctor is: Doctor@1234
final List<Doctor> kMockDoctors = [
  const Doctor(
    id: 'd1',
    name: 'Dr. Ayesha Khan',
    specialty: 'Cardiologist',
    hospital: 'City Heart Center',
    rating: 4.8,
    reviews: 312,
    experienceYears: 11,
    fee: 2500,
    isVerified: true,
    isOnline: true,
    imageAsset: 'assets/images/doctor1.png',
    email: 'ayesha.khan@healthcare.app',
    about:
        'Dr. Ayesha Khan is a board-certified cardiologist with over 11 years of experience treating '
        'complex heart conditions. She specialises in interventional cardiology, heart failure management, '
        'and preventive cardiology. She believes in patient-first care and transparent communication.',
    availableDays: ['Monday', 'Tuesday', 'Thursday', 'Saturday'],
    availableTimeSlots: [
      '9:00 AM', '10:00 AM', '11:00 AM',
      '2:00 PM', '3:00 PM', '4:00 PM',
    ],
    location: 'Lahore',
  ),
  const Doctor(
    id: 'd2',
    name: 'Dr. Hamza Ali',
    specialty: 'Dermatologist',
    hospital: 'Skin & Care Clinic',
    rating: 4.7,
    reviews: 221,
    experienceYears: 9,
    fee: 2000,
    isVerified: true,
    isOnline: false,
    imageAsset: 'assets/images/doctor2.png',
    email: 'hamza.ali@healthcare.app',
    about:
        'Dr. Hamza Ali is a leading dermatologist known for his expertise in cosmetic dermatology, '
        'acne treatments, and skin cancer screening. He uses the latest laser and aesthetic technology '
        'to deliver outstanding results.',
    availableDays: ['Monday', 'Wednesday', 'Friday'],
    availableTimeSlots: [
      '10:00 AM', '11:00 AM', '12:00 PM',
      '3:00 PM', '4:00 PM', '5:00 PM',
    ],
    location: 'Karachi',
  ),
  const Doctor(
    id: 'd3',
    name: 'Dr. Maria Ahmed',
    specialty: 'Pediatrician',
    hospital: 'Children\'s Hospital',
    rating: 4.9,
    reviews: 401,
    experienceYears: 13,
    fee: 1800,
    isVerified: true,
    isOnline: true,
    imageAsset: 'assets/images/doctor3.png',
    email: 'maria.ahmed@healthcare.app',
    about:
        'Dr. Maria Ahmed is a highly acclaimed pediatrician with 13 years of experience. She is '
        'passionate about child health, growth monitoring, and vaccination programs. Her gentle approach '
        'makes children feel at ease during consultations.',
    availableDays: ['Tuesday', 'Wednesday', 'Thursday', 'Saturday'],
    availableTimeSlots: [
      '9:00 AM', '10:00 AM', '11:30 AM',
      '2:00 PM', '3:30 PM',
    ],
    location: 'Islamabad',
  ),
  const Doctor(
    id: 'd4',
    name: 'Dr. Usman Raza',
    specialty: 'Orthopedic',
    hospital: 'OrthoCare Institute',
    rating: 4.6,
    reviews: 188,
    experienceYears: 10,
    fee: 3000,
    isVerified: true,
    isOnline: false,
    email: 'usman.raza@healthcare.app',
    about:
        'Dr. Usman Raza specialises in joint replacement surgery, sports injuries, and spinal disorders. '
        'He has performed over 500 successful joint replacement surgeries and is a fellow of the Pakistan '
        'Orthopaedic Association.',
    availableDays: ['Monday', 'Tuesday', 'Friday'],
    availableTimeSlots: [
      '8:00 AM', '9:00 AM', '10:00 AM',
      '1:00 PM', '2:00 PM',
    ],
    location: 'Lahore',
  ),
  const Doctor(
    id: 'd5',
    name: 'Dr. Sana Iqbal',
    specialty: 'General Physician',
    hospital: 'Community Health Hub',
    rating: 4.5,
    reviews: 146,
    experienceYears: 7,
    fee: 1200,
    isVerified: true,
    isOnline: true,
    email: 'sana.iqbal@healthcare.app',
    about:
        'Dr. Sana Iqbal is a general physician dedicated to holistic patient care. She provides '
        'comprehensive primary care including chronic disease management, health check-ups, '
        'and preventive medicine consultations.',
    availableDays: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'],
    availableTimeSlots: [
      '9:00 AM', '10:00 AM', '11:00 AM', '12:00 PM',
      '2:00 PM', '3:00 PM', '4:00 PM', '5:00 PM',
    ],
    location: 'Karachi',
  ),
  const Doctor(
    id: 'd6',
    name: 'Dr. Bilal Mirza',
    specialty: 'Neurologist',
    hospital: 'NeuroHealth Center',
    rating: 4.7,
    reviews: 274,
    experienceYears: 14,
    fee: 3500,
    isVerified: true,
    isOnline: false,
    email: 'bilal.mirza@healthcare.app',
    about:
        'Dr. Bilal Mirza is an experienced neurologist treating conditions such as migraine, epilepsy, '
        'stroke, and Parkinson\'s disease. He holds a fellowship from the Royal College of Physicians '
        'and has published extensively in international neurology journals.',
    availableDays: ['Tuesday', 'Thursday', 'Saturday'],
    availableTimeSlots: [
      '10:00 AM', '11:00 AM',
      '2:00 PM', '3:00 PM', '4:00 PM',
    ],
    location: 'Islamabad',
  ),
  const Doctor(
    id: 'd7',
    name: 'Dr. Farah Noor',
    specialty: 'Gynecologist',
    hospital: 'Women\'s Health Clinic',
    rating: 4.9,
    reviews: 523,
    experienceYears: 16,
    fee: 2800,
    isVerified: true,
    isOnline: true,
    email: 'farah.noor@healthcare.app',
    about:
        'Dr. Farah Noor is a renowned gynecologist and obstetrician with 16 years of experience. '
        'She specialises in high-risk pregnancies, PCOS management, and minimally invasive '
        'gynaecological surgeries. She is committed to empowering women\'s health.',
    availableDays: ['Monday', 'Wednesday', 'Friday', 'Saturday'],
    availableTimeSlots: [
      '9:00 AM', '10:00 AM', '11:00 AM',
      '3:00 PM', '4:00 PM',
    ],
    location: 'Karachi',
  ),
  const Doctor(
    id: 'd8',
    name: 'Dr. Tariq Hassan',
    specialty: 'Psychiatrist',
    hospital: 'Mind & Wellness Clinic',
    rating: 4.8,
    reviews: 195,
    experienceYears: 12,
    fee: 3200,
    isVerified: true,
    isOnline: true,
    email: 'tariq.hassan@healthcare.app',
    about:
        'Dr. Tariq Hassan is a certified psychiatrist with expertise in anxiety, depression, PTSD, '
        'ADHD, and mood disorders. He combines evidence-based pharmacotherapy with CBT to deliver '
        'personalised mental health care in a safe, confidential environment.',
    availableDays: ['Monday', 'Tuesday', 'Thursday', 'Friday'],
    availableTimeSlots: [
      '10:00 AM', '11:00 AM', '12:00 PM',
      '4:00 PM', '5:00 PM',
    ],
    location: 'Lahore',
  ),
  const Doctor(
    id: 'd9',
    name: 'Dr. Asma Riaz',
    specialty: 'Nutritionist',
    hospital: 'HealthFirst Clinic',
    rating: 4.6,
    reviews: 132,
    experienceYears: 8,
    fee: 1500,
    isVerified: true,
    isOnline: true,
    email: 'asma.riaz@healthcare.app',
    about:
        'Dr. Asma Riaz is a clinical nutritionist who creates personalised diet plans for weight '
        'management, diabetes, cardiovascular conditions, and sports performance. She believes '
        'food is medicine and helps patients build sustainable healthy habits.',
    availableDays: ['Monday', 'Wednesday', 'Saturday'],
    availableTimeSlots: [
      '9:00 AM', '10:30 AM', '12:00 PM',
      '3:00 PM', '4:30 PM',
    ],
    location: 'Islamabad',
  ),
  const Doctor(
    id: 'd10',
    name: 'Dr. Zubair Sheikh',
    specialty: 'ENT Specialist',
    hospital: 'ENT & Head-Neck Hospital',
    rating: 4.7,
    reviews: 167,
    experienceYears: 11,
    fee: 2200,
    isVerified: true,
    isOnline: false,
    email: 'zubair.sheikh@healthcare.app',
    about:
        'Dr. Zubair Sheikh is a senior ENT specialist treating ear, nose, and throat disorders '
        'including hearing loss, sinusitis, tonsillitis, and voice disorders. He performs '
        'advanced endoscopic sinus surgeries and cochlear implant procedures.',
    availableDays: ['Tuesday', 'Wednesday', 'Thursday', 'Friday'],
    availableTimeSlots: [
      '9:00 AM', '10:00 AM', '11:00 AM',
      '2:30 PM', '3:30 PM',
    ],
    location: 'Lahore',
  ),
];

/// All unique specialties from mock data — used for filter chips.
final List<String> kSpecialties = [
  'All',
  'Cardiologist',
  'Dermatologist',
  'Pediatrician',
  'Orthopedic',
  'General Physician',
  'Neurologist',
  'Gynecologist',
  'Psychiatrist',
  'Nutritionist',
  'ENT Specialist',
];

/// Default password for all doctors (used by doctor login portal).
const kDoctorDefaultPassword = 'Doctor@1234';
