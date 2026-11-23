import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const DiziFilmApp());
}

class DiziFilmApp extends StatelessWidget {
  const DiziFilmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dizi & Film Öneri',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}