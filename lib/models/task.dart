class Task {
  String title;
  String priority;
  String category;
  String? dueDate;
  String? dueTime;
  bool isCompleted;

  Task({
    required this.title,
    required this.priority,
    required this.category,
    this.dueDate,
    this.dueTime,
    this.isCompleted = false,
  });
}