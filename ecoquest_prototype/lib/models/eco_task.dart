class EcoTask {
  final String id;
  final String title;
  final String description;
  final int points;
  bool isClaimed;

  EcoTask({
    required this.id,
    required this.title,
    required this.description,
    required this.points,
    this.isClaimed = false,
  });

  factory EcoTask.fromFirestore(String id, Map<String, dynamic> data) {
    return EcoTask(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      points: (data['points'] ?? 0) as int,
    );
  }
}
