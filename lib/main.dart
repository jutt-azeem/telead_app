import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_offline_responsive.dart'; // NEW
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  enableOfflineCache(); // NEW
  runApp(const ProviderScope(child: TeleadApp()));
}

class TeleadApp extends StatelessWidget {
  const TeleadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Telead',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: responsiveBuilder, // NEW
      home: const SplashScreen(),
    );
  }
}