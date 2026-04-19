import 'package:flutter/material.dart';

class PasswordRequirementsView extends StatelessWidget {
  final String password;
  // final bool Function(String) validator;

  const PasswordRequirementsView({
    super.key, 
    required this.password, 
    // required this.validator
  });

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        _buildRule('Mínimo 8 caracteres', password.length >= 8),
        _buildRule('Uma letra maiúscula', RegExp(r'[A-Z]').hasMatch(password)),
        _buildRule('Uma letra minúscula', RegExp(r'[a-z]').hasMatch(password)),
        _buildRule('Um número', RegExp(r'[0-9]').hasMatch(password)),
        _buildRule('Um caractere especial', RegExp(r'[^A-Za-z0-9]').hasMatch(password)),
      ],
    );
  }

  Widget _buildRule(String text, bool satisfied) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            satisfied ? Icons.check_circle : Icons.cancel,
            size: 16,
            color: satisfied ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(fontSize: 12, color: satisfied ? Colors.green : Colors.red),
          ),
        ],
      ),
    );
  }
}