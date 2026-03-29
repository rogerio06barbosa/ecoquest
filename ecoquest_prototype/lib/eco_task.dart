class EcoTask {
  final String id;
  final String title;
  final int points;
  bool isCompleted;

  EcoTask({
    required this.id,
    required this.title,
    required this.points,
    this.isCompleted = false,
  });
}
