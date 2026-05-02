import 'package:flutter/material.dart';

class BuildRule extends StatelessWidget {
  final String text;
  final bool satisfied;
  // final bool Function(String) validator;

  const BuildRule({
    super.key,
    required this.text,
    required this.satisfied,
    // required this.validator
  });

  @override
  Widget build(BuildContext context) {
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
            style: TextStyle(
                fontSize: 12, color: satisfied ? Colors.green : Colors.red),
          ),
        ],
      ),
    );
  }
}
