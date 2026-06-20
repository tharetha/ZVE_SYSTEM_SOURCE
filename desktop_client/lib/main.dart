import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(const ZVEDesktopApp());
}

class ZVEDesktopApp extends StatelessWidget {
  const ZVEDesktopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZVE Edge Node',
      theme: ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF0EA5E9),
        scaffoldBackgroundColor: const Color(0xFF0B0F19),
      ),
      home: const DashboardScreen(),
    );
  }
}
