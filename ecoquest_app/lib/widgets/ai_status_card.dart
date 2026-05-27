import 'package:flutter/material.dart';
import '../models/services/ai_service.dart';
import 'dart:async';

class AiStatusCard extends StatefulWidget {
  const AiStatusCard({super.key});

  @override
  State<AiStatusCard> createState() => _AiStatusCardState();
}

class _AiStatusCardState extends State<AiStatusCard> {
  Timer? _timer;
  int? _lastLatency;
  bool? _lastConnectionStatus;
  String? _lastModelName;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 5), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ai = AIService();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<Map<String, dynamic>>(
          future: ai.checkStatus(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              _lastConnectionStatus = snapshot.data?['connected'];
              _lastLatency = snapshot.data?['latency'];
              _lastModelName = snapshot.data?['model'];
            }

            if (_lastLatency == null &&
                snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final bool isConnected = _lastConnectionStatus ?? false;
            final int latency = _lastLatency ?? 0;
            final String modelName = _lastModelName ?? 'Connecting...';

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: const Text(
                    "AI System Status",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ),
                const Divider(),
                _buildInfoRow("Model:", modelName),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Status:"),
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: isConnected ? Colors.green : Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(isConnected ? "Connected" : "Offline"),
                      ],
                    ),
                  ],
                ),
                _buildInfoRow("Ping:", "${latency}ms"),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
