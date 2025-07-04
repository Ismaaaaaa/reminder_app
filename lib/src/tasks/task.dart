class Task {
  late int id;
  late String title;
  late String? description;
  late double progressValue;
  late DateTime date;

  Task({
    required this.id,
    required this.title,
    required this.progressValue,
    required this.date,
    this.description,
  });
}
