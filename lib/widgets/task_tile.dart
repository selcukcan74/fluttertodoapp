import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';
import '../screens/task_detail_screen.dart';

class TaskTile extends StatelessWidget {
  final TaskModel task;
  final int index;

  const TaskTile({super.key, required this.task, required this.index});

  @override
  Widget build(BuildContext context) {
    final Box<TaskModel> taskBox = Hive.box<TaskModel>('tasks');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Slidable(
        key: ValueKey(task.title),
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          children: [
            SlidableAction(
              onPressed: (context) => taskBox.deleteAt(index),
              backgroundColor: Colors.redAccent,
              icon: Icons.delete,
              label: 'Sil',
            ),
          ],
        ),
        child: GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ListTile(
              leading: Checkbox(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                activeColor: Colors.deepPurple,
                value: task.isDone,
                onChanged: (value) {
                  task.isDone = value!;
                  task.save();
                },
              ),
              title: Text(
                task.title,
                style: TextStyle(
                  decoration: task.isDone ? TextDecoration.lineThrough : null,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: task.dueDate != null
                  ? Text(
                      'Tarih: ${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}',
                    )
                  : Text(task.category),
            ),
          ),
        ),
      ),
    );
  }
}
