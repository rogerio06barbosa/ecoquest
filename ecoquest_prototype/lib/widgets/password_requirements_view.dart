import 'package:flutter/material.dart';

class PasswordRequirementsView extends StatelessWidget {
  final String password;
  final bool valid;
  final bool match;
  // final bool Function(String) validator;

  const PasswordRequirementsView({
    super.key, 
    required this.password, 
    required this.valid,
    required this.match,
    // required this.validator
  });

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox(height: 16);

    if (valid && !match) {
      return Column(
        children: [
          SizedBox(height: 12),
          _buildRule('Valid', true),
          SizedBox(height: 16),
        ],
      );
    }

    if (valid && match) {
      return SizedBox(height: 16);
    }

    return Column(
      children: [
        SizedBox(height: 12),
        _buildRule('Minimum 8 characters', password.length >= 8),
        _buildRule('One uppercase letter', RegExp(r'[A-Z]').hasMatch(password)),
        _buildRule('One lowercase letter', RegExp(r'[a-z]').hasMatch(password)),
        _buildRule('One number', RegExp(r'[0-9]').hasMatch(password)),
        _buildRule('One special character', RegExp(r'[^A-Za-z0-9]').hasMatch(password)),
        SizedBox(height: 16),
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