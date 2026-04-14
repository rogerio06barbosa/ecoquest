import 'package:flutter/material.dart';
import 'package:ecoquest_prototype/onboarding/view/initial_page.dart';

bool showOnboarding = true;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoQuest',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green), 
      ),  
      home: showOnboarding ? const InitialPage() : const MyHomePage(title: 'EcoQuest')
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: 'Onboarding',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const InitialPage()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Welcome to EcoQuest!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text('Home'),
            const SizedBox(height: 32),
            // Help Button
            OutlinedButton.icon(
              icon: const Icon(Icons.help_outline),
              label: const Text('Watch onboarding'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const InitialPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
