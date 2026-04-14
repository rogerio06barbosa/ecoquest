import 'package:flutter/material.dart';
import 'eco_task_page.dart';

void main() {
  runApp(const EcoTaskApp());
}

class EcoTaskApp extends StatelessWidget {
  const EcoTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eco Task App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 76, 142, 175)),
        useMaterial3: true,
      ),
      home: const EcoTaskPage(),
    );
  }
}
