import 'package:flutter/material.dart';

import 'core/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

// Nama MyApp dipertahankan agar kompatibel dengan widget_test.dart bawaan Flutter.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => const ShafarahApp();
}
