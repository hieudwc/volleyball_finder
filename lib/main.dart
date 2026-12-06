import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:volleyball_finder/app/app.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/config/app_config.dart';
import 'package:volleyball_finder/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!AppConfig.useFakeData) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  setupDependencies(useFakeData: AppConfig.useFakeData);
  runApp(const VolleyballFinderApp());
}
