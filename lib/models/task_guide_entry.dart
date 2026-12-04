enum TaskGuideStatus { complete, active, locked }

class TaskGuideEntry {
  const TaskGuideEntry({
    required this.title,
    required this.description,
    required this.status,
  });

  final String title;
  final String description;
  final TaskGuideStatus status;
}
