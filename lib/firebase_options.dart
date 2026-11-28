import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Paste the Android app values from Firebase here, or leave the placeholders.
///
/// If these stay as REPLACE_ME, the app still starts. It uses Firebase
/// automatically when `android/app/google-services.json` is present, and
/// otherwise keeps accounts and bookings on the phone (demo mode).
class DefaultFirebaseOptions {
  static bool get isConfigured {
    return !android.apiKey.startsWith('REPLACE') &&
        !android.appId.startsWith('REPLACE') &&
        !android.messagingSenderId.startsWith('REPLACE') &&
        !android.projectId.startsWith('REPLACE');
  }

  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError('UrbanHub Firebase options are set up for Android.');
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    storageBucket: 'REPLACE_ME.appspot.com',
  );
}
