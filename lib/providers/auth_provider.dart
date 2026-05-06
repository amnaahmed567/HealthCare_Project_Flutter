import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

// ── Auth State ────────────────────────────────────────────────────────────────

class AuthState {
  final bool isLoggedIn;
  final bool isLoading;
  final String? error;
  final UserProfile? user;

  const AuthState({
    this.isLoggedIn = false,
    this.isLoading = false,
    this.error,
    this.user,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    bool? isLoading,
    String? error,
    UserProfile? user,
    bool clearError = false,
    bool clearUser = false,
  }) =>
      AuthState(
        isLoggedIn: isLoggedIn ?? this.isLoggedIn,
        isLoading: isLoading ?? this.isLoading,
        error: clearError ? null : (error ?? this.error),
        user: clearUser ? null : (user ?? this.user),
      );
}

// ── Auth Notifier ─────────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  /// Load persisted session on app start.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('user_email');
    final savedName = prefs.getString('user_name') ?? 'User';
    final loggedIn = prefs.getBool('user_logged_in') ?? false;

    if (loggedIn && savedEmail != null) {
      state = state.copyWith(
        isLoggedIn: true,
        user: UserProfile(
          id: 'local_user',
          name: savedName,
          email: savedEmail,
          bloodGroup: prefs.getString('blood_group') ?? 'A+',
          weightKg: prefs.getDouble('weight_kg') ?? 70.0,
          heartRateBpm: prefs.getInt('heart_rate') ?? 72,
          age: prefs.getInt('age') ?? 25,
          gender: prefs.getString('gender') ?? 'Male',
          phone: prefs.getString('phone') ?? '',
          photoPath: prefs.getString('photo_path'),
        ),
      );
    }
  }

  /// Mock sign-in — accepts any valid email + min-6-char password.
  /// When Firebase is connected: replace body with
  ///   FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password)
  Future<void> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    await Future.delayed(const Duration(milliseconds: 800)); // simulate network

    if (!email.contains('@') || password.length < 6) {
      state = state.copyWith(
        isLoading: false,
        error: 'Invalid credentials.',
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name') ?? email.split('@').first;

    await prefs.setBool('user_logged_in', true);
    await prefs.setString('user_email', email);
    await prefs.setString('user_name', name);

    state = state.copyWith(
      isLoggedIn: true,
      isLoading: false,
      user: UserProfile(
        id: 'local_user',
        name: name,
        email: email,
      ),
    );
  }

  /// Mock sign-up — creates a local account.
  /// When Firebase is connected: replace body with
  ///   FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password)
  ///   then write user doc to Firestore.
  Future<void> signUp(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    await Future.delayed(const Duration(milliseconds: 800));

    if (name.isEmpty || !email.contains('@') || password.length < 6) {
      state = state.copyWith(
        isLoading: false,
        error: 'Please fill all fields correctly.',
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('user_logged_in', true);
    await prefs.setString('user_email', email);
    await prefs.setString('user_name', name);

    state = state.copyWith(
      isLoggedIn: true,
      isLoading: false,
      user: UserProfile(id: 'local_user', name: name, email: email),
    );
  }

  /// Sign out — clears session.
  /// When Firebase is connected: also call FirebaseAuth.instance.signOut()
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('user_logged_in', false);
    await prefs.remove('user_email');
    state = const AuthState();
  }

  /// Update profile fields in memory + SharedPreferences.
  Future<void> updateProfile({
    String? name,
    String? bloodGroup,
    double? weightKg,
    int? heartRateBpm,
    int? age,
    String? gender,
    String? phone,
    String? photoPath,
    bool clearPhoto = false,
  }) async {
    final current = state.user;
    if (current == null) return;

    final updated = current.copyWith(
      name: name,
      bloodGroup: bloodGroup,
      weightKg: weightKg,
      heartRateBpm: heartRateBpm,
      age: age,
      gender: gender,
      phone: phone,
      photoPath: photoPath,
      clearPhoto: clearPhoto,
    );

    final prefs = await SharedPreferences.getInstance();
    if (name != null) await prefs.setString('user_name', name);
    if (bloodGroup != null) await prefs.setString('blood_group', bloodGroup);
    if (weightKg != null) await prefs.setDouble('weight_kg', weightKg);
    if (heartRateBpm != null) await prefs.setInt('heart_rate', heartRateBpm);
    if (age != null) await prefs.setInt('age', age);
    if (gender != null) await prefs.setString('gender', gender);
    if (phone != null) await prefs.setString('phone', phone);
    if (clearPhoto) {
      await prefs.remove('photo_path');
    } else if (photoPath != null) {
      await prefs.setString('photo_path', photoPath);
    }

    state = state.copyWith(user: updated);
  }

  void toggleSavedDoctor(String doctorId) {
    final user = state.user;
    if (user == null) return;
    final saved = Set<String>.from(user.savedDoctorIds);
    if (saved.contains(doctorId)) {
      saved.remove(doctorId);
    } else {
      saved.add(doctorId);
    }
    state = state.copyWith(user: user.copyWith(savedDoctorIds: saved));
  }

  bool isDoctorSaved(String doctorId) =>
      state.user?.savedDoctorIds.contains(doctorId) ?? false;
}

// ── Provider ──────────────────────────────────────────────────────────────────

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
