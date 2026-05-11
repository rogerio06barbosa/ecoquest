import 'package:flutter/material.dart';
import '/widgets/form_build_rule.dart';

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
    if (password.isEmpty || confirmPassword.isEmpty) {
      return const SizedBox(height: 16);
    }

    if (!valid) return const SizedBox(height: 16);

    if (match) {
      return Column(
        children: [
          SizedBox(height: 12),
          BuildRule(text: 'Valid', satisfied: true),
          SizedBox(height: 16),
        ],
      );
    }

    return Column(
      children: [
        SizedBox(height: 12),
        BuildRule(text: 'The passwords don\'t match', satisfied: false),
        SizedBox(height: 16),
      ],
    );
  }
}
