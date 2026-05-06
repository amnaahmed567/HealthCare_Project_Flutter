import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── Hardcoded admin credentials ───────────────────────────────────────────────
//
//  Username : admin
//  Password : Admin@1234
//
const kAdminUsername = 'admin';
const kAdminPassword = 'Admin@1234';

// ── Admin Auth State ──────────────────────────────────────────────────────────

class AdminAuthState {
  final bool isLoggedIn;
  final bool isLoading;
  final String? error;

  const AdminAuthState({
    this.isLoggedIn = false,
    this.isLoading = false,
    this.error,
  });

  AdminAuthState copyWith({
    bool? isLoggedIn,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) =>
      AdminAuthState(
        isLoggedIn: isLoggedIn ?? this.isLoggedIn,
        isLoading: isLoading ?? this.isLoading,
        error: clearError ? null : (error ?? this.error),
      );
}

// ── Admin Auth Notifier ───────────────────────────────────────────────────────

class AdminAuthNotifier extends StateNotifier<AdminAuthState> {
  AdminAuthNotifier() : super(const AdminAuthState());

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool('admin_logged_in') ?? false;
    if (loggedIn) state = state.copyWith(isLoggedIn: true);
  }

  Future<void> login(String username, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    await Future.delayed(const Duration(milliseconds: 500));

    if (username.trim() == kAdminUsername &&
        password.trim() == kAdminPassword) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('admin_logged_in', true);
      state = state.copyWith(isLoggedIn: true, isLoading: false);
    } else {
      state = state.copyWith(
        isLoading: false,
        error: 'Invalid username or password.',
      );
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('admin_logged_in', false);
    state = const AdminAuthState();
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

final adminAuthProvider =
    StateNotifierProvider<AdminAuthNotifier, AdminAuthState>(
  (ref) => AdminAuthNotifier(),
);
