import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_hub/bootstrap.dart';
import 'package:urban_hub/core/controllers.dart';
import 'package:urban_hub/core/theme.dart';
import 'package:urban_hub/features/auth/auth_pages.dart';
import 'package:urban_hub/features/shell/main_shell.dart';

class UrbanHubApp extends StatelessWidget {
  const UrbanHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final uid = auth.user?.uid;
    return MaterialApp(
      key: ValueKey(uid ?? 'signed-out'),
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      builder: (context, child) {
        final page = child ?? const SizedBox.shrink();
        if (uid == null) return page;
        return ChangeNotifierProvider(
          create: (context) => SessionData(
            repository: context.read(),
            uid: uid,
          ),
          child: page,
        );
      },
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    if (auth.initializing) return const SplashPage();
    if (auth.user == null) return const AuthNavigator();
    return const MainShell();
  }
}

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cloud = context.watch<AppConfig>().firebase;
    return Scaffold(
      backgroundColor: AppColors.tealDark,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.hub_rounded, color: Colors.white, size: 52),
            const SizedBox(height: 12),
            const Text(
              AppInfo.name,
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              cloud ? 'Connecting to Firebase' : 'Opening your city desk',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
