import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MiSuperApp());
}

class MiSuperApp extends StatelessWidget {
  const MiSuperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mi Super App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue.shade700),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
