import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../utils/notifications.dart';

class TaskDetailScreen extends StatefulWidget {
  final TaskModel task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descController = TextEditingController(text: widget.task.description);
    _selectedDate = widget.task.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  // Tarih seçici
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        // Eğer saat/dakika önceden seçildiyse onu koru
        final hour = _selectedDate?.hour ?? 9;
        final minute = _selectedDate?.minute ?? 0;
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          hour,
          minute,
        );
      });
    }
  }

  // Saat seçici
  Future<void> _pickTime() async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedDate != null
          ? TimeOfDay(hour: _selectedDate!.hour, minute: _selectedDate!.minute)
          : now,
    );
    if (picked != null) {
      setState(() {
        final date = _selectedDate ?? DateTime.now();
        _selectedDate = DateTime(
          date.year,
          date.month,
          date.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  void _saveTask() {
    widget.task.title = _titleController.text;
    widget.task.description = _descController.text;
    widget.task.dueDate = _selectedDate;
    widget.task.save();

    // Tarih seçildiyse notification planla
    if (_selectedDate != null && _selectedDate!.isAfter(DateTime.now())) {
      scheduleNotification(
        widget.task.key.hashCode,
        widget.task.title,
        _selectedDate!,
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Görev Detayı'),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _saveTask),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Başlık',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Açıklama',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  _selectedDate != null
                      ? 'Zaman: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year} '
                            '${_selectedDate!.hour.toString().padLeft(2, '0')}:${_selectedDate!.minute.toString().padLeft(2, '0')}'
                      : 'Tarih/Saat seçilmedi',
                  style: const TextStyle(fontSize: 16),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _pickDate,
                  child: const Text('Tarih Seç'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _pickTime,
                  child: const Text('Saat Seç'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
