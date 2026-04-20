import 'package:flutter/material.dart';

class ConfirmPasswordView extends StatelessWidget {
  final String password;
  final String confirmPassword;
  final bool valid;
  final bool match;
  // final bool Function(String) validator;

  const ConfirmPasswordView({
    super.key, 
    required this.password, 
    required this.confirmPassword, 
    required this.valid,
    required this.match,
    // required this.validator
  });

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty || confirmPassword.isEmpty) return const SizedBox(height: 16);

    if (!valid) return const SizedBox(height: 16);

    if (match) {
      return Column(
        children: [
          SizedBox(height: 12),
          _buildRule('Valid', true),
          SizedBox(height: 16),
        ],
      );
    }

    return Column(
      children: [
        SizedBox(height: 12),
        _buildRule('The passwords don\'t match', false),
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