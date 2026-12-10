import 'package:flutter/material.dart';

import '../screens/splash_screen.dart';
import 'theme.dart';

class ShafarahApp extends StatefulWidget {
  const ShafarahApp({super.key});

  static ShafarahAppState of(BuildContext context) {
    final state = context.findAncestorStateOfType<ShafarahAppState>();
    assert(state != null, 'ShafarahAppState tidak ditemukan di widget tree.');
    return state!;
  }

  @override
  ShafarahAppState createState() => ShafarahAppState();
}

// State dibuat public karena diakses melalui ShafarahApp.of(context).
class ShafarahAppState extends State<ShafarahApp> {
  ThemeMode mode = ThemeMode.light;

  void setDark(bool value) {
    setState(() {
      mode = value ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SHAFARAH',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      home: const SplashScreen(),
    );
  }
}
