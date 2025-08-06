class TaskModel {
  final int? id;
  final String title;
  final String? description;
  final String date;
  final String? time;
  final DateTime? reminder;
  final bool isCompleted;

  TaskModel({
    this.id,
    required this.title,
    this.description,
    required this.date,
    this.time,
    this.reminder,
    this.isCompleted = false,
  });
}
