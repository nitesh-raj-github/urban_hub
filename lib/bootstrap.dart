import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urban_hub/core/auth_gateway.dart';
import 'package:urban_hub/core/repository.dart';
import 'package:urban_hub/firebase_options.dart';

class AppConfig {
  const AppConfig({required this.firebase});

  final bool firebase;
}

class AppScope {
  const AppScope({
    required this.config,
    required this.repository,
    required this.auth,
  });

  final AppConfig config;
  final AppRepository repository;
  final AuthGateway auth;
}

Future<AppScope> bootstrap() async {
  final firebaseReady = await _connectFirebase();
  if (firebaseReady) {
    return AppScope(
      config: const AppConfig(firebase: true),
      repository: FirebaseRepository(),
      auth: FirebaseAuthGateway(),
    );
  }
  final prefs = await SharedPreferences.getInstance();
  return AppScope(
    config: const AppConfig(firebase: false),
    repository: DemoRepository(prefs),
    auth: await DemoAuthGateway.open(prefs),
  );
}

Future<bool> _connectFirebase() async {
  try {
    if (DefaultFirebaseOptions.isConfigured) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else {
      await Firebase.initializeApp();
    }
    return true;
  } catch (error) {
    debugPrint('Firebase is not configured yet. Using on-device demo data. $error');
    return false;
  }
}
