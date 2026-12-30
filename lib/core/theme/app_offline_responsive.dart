// lib/core/theme/app_offline_responsive.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// main() mein Firebase.initializeApp() ke foran baad call karein.
void enableOfflineCache() {
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
}

/// MaterialApp(builder: responsiveBuilder, ...)
/// Bari screens par width limit, aur system font size had se bahar nahi jata.
Widget responsiveBuilder(BuildContext context, Widget? child) {
  return MediaQuery.withClampedTextScaling(
    minScaleFactor: 0.9,
    maxScaleFactor: 1.3,
    child: ColoredBox(
      color: const Color(0xFFF6F9FF),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    ),
  );
}