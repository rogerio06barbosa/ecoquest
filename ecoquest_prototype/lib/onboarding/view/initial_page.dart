import 'package:flutter/material.dart';

class InitialPage extends StatelessWidget {
  const InitialPage({super.key}); 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        children: [
          _buildStep(context, "Bem-vindo ao EcoQuest", "A tua jornada sustentável começa aqui."),
          _buildStep(context, "Preserva a Natureza", "Completa desafios e ganha pontos."),
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Começar agora!"),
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