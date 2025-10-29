import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String category;

  @HiveField(2)
  bool isDone;

  @HiveField(3)
  String description; // yeni alan

  @HiveField(4)
  DateTime? dueDate; // yeni alan

  TaskModel({
    required this.title,
    required this.category,
    this.isDone = false,
    this.description = '',
    this.dueDate,
  });
}
