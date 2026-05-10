import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for your Firebase project.
///
/// This replaces the need for `flutterfire configure` in this repo.
/// - Android uses `android/app/google-services.json`
/// - Web requires explicit options at runtime
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // Android options are read from google-services.json via the Gradle plugin.
        // Providing options here is optional; leaving it unset keeps behavior aligned
        // with the standard Android setup.
        throw UnsupportedError(
          'DefaultFirebaseOptions are not required for Android in this project. '
          'Make sure android/app/google-services.json is present.',
        );
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'Firebase is not configured for this platform. Use Android or Web.',
        );
    }
  }

  /// Web config must come from Firebase Console (Project settings → Your apps → Web).
  ///
  /// `google-services.json` is ANDROID-only and cannot be used to bootstrap Web.
  ///
  /// Paste your values here (from the `firebaseConfig` snippet).
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: _webApiKey,
    appId: _webAppId,
    messagingSenderId: _webMessagingSenderId,
    projectId: _webProjectId,
    authDomain: _webAuthDomain,
    storageBucket: _webStorageBucket,
  );

  // TODO: Fill these from Firebase Console → Project settings → Your apps → Web.
  // Example keys in the snippet: apiKey, authDomain, projectId, storageBucket,
  // messagingSenderId, appId.
  static const String _webApiKey = String.fromEnvironment('FIREBASE_WEB_API_KEY', defaultValue: '');
  static const String _webAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID', defaultValue: '');
  static const String _webMessagingSenderId = String.fromEnvironment('FIREBASE_WEB_MESSAGING_SENDER_ID', defaultValue: '');
  static const String _webProjectId = String.fromEnvironment('FIREBASE_WEB_PROJECT_ID', defaultValue: '');
  static const String _webAuthDomain = String.fromEnvironment('FIREBASE_WEB_AUTH_DOMAIN', defaultValue: '');
  static const String _webStorageBucket = String.fromEnvironment('FIREBASE_WEB_STORAGE_BUCKET', defaultValue: '');
}
