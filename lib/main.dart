import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_hub/app.dart';
import 'package:urban_hub/bootstrap.dart';
import 'package:urban_hub/core/controllers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final scope = await bootstrap();
  runApp(
    MultiProvider(
      providers: [
        Provider<AppConfig>.value(value: scope.config),
        Provider.value(value: scope.repository),
        ChangeNotifierProvider(create: (_) => AuthController(scope.auth)),
      ],
      child: const UrbanHubApp(),
    ),
  );
}
