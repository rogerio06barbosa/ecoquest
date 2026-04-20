import 'package:flutter/material.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key}); 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        children: [
          _buildStep(context, "Welcome to EcoQuest", "Your sustainable journey starts here"),
          _buildStep(context, "Preserve Nature", "Complete challenges and earn points"),
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
              child: const Text("Press to start!"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(BuildContext context, String title, String sub) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 20),
        Text(sub),
      ],
    );
  }
}