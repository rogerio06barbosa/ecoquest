import 'package:flutter/material.dart';

class AppGuideModal extends StatelessWidget {
  const AppGuideModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome, size: 50, color: Color(0xFF58ED62)),
          const SizedBox(height: 16),
          const SizedBox(height: 12),
          const Text(
            'Do you want to see a App Guide?',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Not now'),
                ),
              ),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/app-guide');
                  },
                  child: const Text('Ver Guia'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
