import 'package:flutter/material.dart';

import 'core/preferences.dart';
import 'core/services.dart';
import 'features/inspection/presentation/inspection_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await Preferences.load();
  try {
    final services = await buildServices();
    runApp(
      InspectionApp(preferences: preferences, createReports: services.call),
    );
  } on Exception {
    runApp(InspectionApp(preferences: preferences));
  } on ArgumentError {
    runApp(InspectionApp(preferences: preferences));
  }
}
