import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MiSuperApp());
}

class MiSuperApp extends StatefulWidget {
  const MiSuperApp({super.key});

  static _MiSuperAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MiSuperAppState>();

  @override
  State<MiSuperApp> createState() => _MiSuperAppState();
}

class _MiSuperAppState extends State<MiSuperApp> {
  ThemeMode _modoTema = ThemeMode.dark;

  void cambiarTema() {
    setState(() {
      _modoTema = _modoTema == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Dev Studio',
      debugShowCheckedModeBanner: false,
      themeMode: _modoTema,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue.shade700, brightness: Brightness.light),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue.shade400, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
