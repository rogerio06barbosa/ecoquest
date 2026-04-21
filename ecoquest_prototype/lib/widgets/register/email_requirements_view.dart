import 'package:flutter/material.dart';
import '/widgets/form_build_rule.dart';

class EmailRequirementsView extends StatelessWidget {
  final String email;
  final bool valid;

  const EmailRequirementsView({
    super.key, 
    required this.email, 
    required this.valid,
  });

  @override
  Widget build(BuildContext context) {
    if (email.isEmpty) return const SizedBox(height: 16);
    if (valid) return const SizedBox(height: 16);

    return Column(
      children: [
        SizedBox(height: 12),
        BuildRule(text: 'Invalid format', satisfied: false),
        SizedBox(height: 16),
      ],
    );
  }
}