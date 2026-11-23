import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dizi & Film Öneri'),
        centerTitle: false,
      ),
      body: const Center(
        child: Text(
          '1. Gün: Temel iskelet hazır.',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}