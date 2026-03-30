import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Usage Tracker',
      theme: ThemeData(primaryColor: Colors.blue, useMaterial3: true),
      home: const UsageDashboard(),
    );
  }
}

class UsageDashboard extends StatelessWidget {
  const UsageDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Usage Monitoring')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Card(
              child: ListTile(
                leading: Icon(Icons.timer, color: Colors.blue),
                title: Text("Today's time: 1h 25min"),
                subtitle: Text("Sessions: 6"),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Weekly Activity",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Expanded(
              child: Center(child: Text("[ Gráfico Semanal ]")),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const ValueKey('view_report_button'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DetailedReport(),
                    ),
                  );
                },
                child: const Text('View detailed report'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailedReport extends StatelessWidget {
  const DetailedReport({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Usage Report')),
      body: const Center(child: Text('Detailed Session Data')),
    );
  }
}