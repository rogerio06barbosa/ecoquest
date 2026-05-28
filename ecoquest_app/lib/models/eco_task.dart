class EcoTask {
  final String id;
  final String title;
  final String description;
  final int points;
  bool isClaimed;
  final bool requiresVerification;
  String? proofUrl;

  EcoTask({
    required this.id,
    required this.title,
    required this.description,
    required this.points,
    this.isClaimed = false,
    this.requiresVerification = false,
    this.proofUrl,
  });

  factory EcoTask.fromFirestore(String id, Map<String, dynamic> data) {
    return EcoTask(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      points: (data['points'] ?? 0) as int,
      isClaimed: data['isClaimed'] ?? false,
      requiresVerification: data['requiresVerification'] ?? false,
      proofUrl: data['proofUrl'] as String?,
    );
  }
}
