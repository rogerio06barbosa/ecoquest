import 'package:flutter/material.dart';
import '../widgets/ai_status_card.dart';

class AiDashboardScreen extends StatefulWidget {
  const AiDashboardScreen({super.key});

  @override
  State<AiDashboardScreen> createState() => _AiDashboardScreenState();
}

class _AiDashboardScreenState extends State<AiDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Dashboard"),
        centerTitle: true,
        backgroundColor: const Color(0xFF58ED62),
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: const [
            AiStatusCard(),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
