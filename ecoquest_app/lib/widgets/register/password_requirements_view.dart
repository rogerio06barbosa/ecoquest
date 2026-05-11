import 'package:flutter/material.dart';
import '/widgets/form_build_rule.dart';
// import 'package:ecoquest_prototype/views/widgets/password_rule.dart';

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
          BuildRule(text: 'Valid', satisfied: true),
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
        BuildRule(
            text: 'Minimum 8 characters', satisfied: password.length >= 8),
        BuildRule(
            text: 'One uppercase letter',
            satisfied: RegExp(r'[A-Z]').hasMatch(password)),
        BuildRule(
            text: 'One lowercase letter',
            satisfied: RegExp(r'[a-z]').hasMatch(password)),
        BuildRule(
            text: 'One number', satisfied: RegExp(r'[0-9]').hasMatch(password)),
        BuildRule(
            text: 'One special character',
            satisfied: RegExp(r'[^A-Za-z0-9]').hasMatch(password)),
        SizedBox(height: 16),
      ],
    );
  }
}
