import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../firebase_options.dart';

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

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  Future<FirebaseAuth?> _ensureAuth() async {
    if (_firebaseReady) return FirebaseAuth.instance;

    try {
      if (kIsWeb) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } else {
        await Firebase.initializeApp();
      }
    } catch (e) {
      return null;
    }

    return _firebaseReady ? FirebaseAuth.instance : null;
  }

  String _firebaseNotConfiguredMessage({Object? initError}) {
    final platformHint = kIsWeb
        ? 'You are running on Web. Configure Firebase Web or run on Android.'
        : 'Make sure you are running on an Android build (not Windows/macOS/Linux) and that android/app/google-services.json matches your applicationId.';

    final errorSuffix = initError == null ? '' : '\n\nInit error: $initError';

    return 'Firebase is not configured for this build.\n\n'
        'Required:\n'
        '- Add android/app/google-services.json\n'
        '- Firebase Console → Authentication → enable Email/Password\n\n'
        '$platformHint'
        '$errorSuffix';
  }

  /// Load persisted session on app start.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    // Prefer Firebase session when configured.
    final firebaseUser = (_firebaseReady ? FirebaseAuth.instance : null)?.currentUser;
    if (firebaseUser != null) {
      final savedName = prefs.getString('user_name') ??
          (firebaseUser.displayName?.trim().isNotEmpty == true
              ? firebaseUser.displayName!.trim()
              : 'User');

      await prefs.setBool('user_logged_in', true);
      await prefs.setString('user_email', firebaseUser.email ?? '');
      await prefs.setString('user_name', savedName);

      state = state.copyWith(
        isLoggedIn: true,
        user: UserProfile(
          id: firebaseUser.uid,
          name: savedName,
          email: firebaseUser.email ?? '',
          bloodGroup: prefs.getString('blood_group') ?? 'A+',
          weightKg: prefs.getDouble('weight_kg') ?? 70.0,
          heartRateBpm: prefs.getInt('heart_rate') ?? 72,
          age: prefs.getInt('age') ?? 25,
          gender: prefs.getString('gender') ?? 'Male',
          phone: prefs.getString('phone') ?? '',
          photoPath: prefs.getString('photo_path'),
        ),
      );
      return;
    }
  }

  Future<void> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);

    FirebaseAuth? auth;
    Object? initError;
    try {
      auth = await _ensureAuth();
      if (auth == null) {
        state = state.copyWith(
          isLoading: false,
          error: _firebaseNotConfiguredMessage(),
        );
        return;
      }
    } catch (e) {
      initError = e;
      state = state.copyWith(
        isLoading: false,
        error: _firebaseNotConfiguredMessage(initError: initError),
      );
      return;
    }

    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        state = state.copyWith(isLoading: false, error: 'Sign in failed.');
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString('user_name') ??
          (user.displayName?.trim().isNotEmpty == true
              ? user.displayName!.trim()
              : email.trim().split('@').first);

      await prefs.setBool('user_logged_in', true);
      await prefs.setString('user_email', user.email ?? email.trim());
      await prefs.setString('user_name', name);

      state = state.copyWith(
        isLoggedIn: true,
        isLoading: false,
        user: UserProfile(id: user.uid, name: name, email: user.email ?? email.trim()),
      );
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _mapFirebaseAuthError(e),
      );
    } catch (_) {
      state = state.copyWith(isLoading: false, error: 'Sign in failed.');
    }
  }

  Future<void> signUp(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);

    FirebaseAuth? auth;
    Object? initError;
    try {
      auth = await _ensureAuth();
      if (auth == null) {
        state = state.copyWith(
          isLoading: false,
          error: _firebaseNotConfiguredMessage(),
        );
        return;
      }
    } catch (e) {
      initError = e;
      state = state.copyWith(
        isLoading: false,
        error: _firebaseNotConfiguredMessage(initError: initError),
      );
      return;
    }

    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        state = state.copyWith(isLoading: false, error: 'Sign up failed.');
        return;
      }

      final trimmedName = name.trim();
      if (trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('user_logged_in', true);
      await prefs.setString('user_email', user.email ?? email.trim());
      await prefs.setString('user_name', trimmedName.isEmpty ? 'User' : trimmedName);

      state = state.copyWith(
        isLoggedIn: true,
        isLoading: false,
        user: UserProfile(
          id: user.uid,
          name: trimmedName.isEmpty ? 'User' : trimmedName,
          email: user.email ?? email.trim(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _mapFirebaseAuthError(e),
      );
    } catch (_) {
      state = state.copyWith(isLoading: false, error: 'Sign up failed.');
    }
  }

  /// Sign out — clears session.
  Future<void> signOut() async {
    try {
      if (_firebaseReady) {
        await FirebaseAuth.instance.signOut();
      }
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('user_logged_in', false);
    await prefs.remove('user_email');
    state = const AuthState();
  }

  String _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'This email is already in use.';
      case 'weak-password':
        return 'Password is too weak (min 6 characters).';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return e.message ?? 'Authentication error.';
    }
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
