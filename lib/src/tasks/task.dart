class Task {
  late String? id;
  late String title;
  late String? description;
  late double progressValue;
  late DateTime dueDate;
  late DateTime creationDate;

  Task({
    this.id,
    required this.title,
    required this.dueDate,
    required this.creationDate,
    this.description,
  });
}
