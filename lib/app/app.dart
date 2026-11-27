import 'package:flutter/material.dart';
import 'package:volleyball_finder/app/router.dart';
import 'package:volleyball_finder/app/theme.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';

class VolleyballFinderApp extends StatelessWidget {
  const VolleyballFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
