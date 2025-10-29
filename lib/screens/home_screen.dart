import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';
import '../widgets/task_tile.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDark;

  const HomeScreen({
    super.key,
    required this.toggleTheme,
    required this.isDark,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Box<TaskModel> taskBox = Hive.box<TaskModel>('tasks');
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  String selectedCategory = 'Genel';
  String filterCategory = 'Tümü';
  final List<String> categories = ['Genel', 'İş', 'Kişisel', 'Alışveriş'];
  final List<String> filterOptions = [
    'Tümü',
    'Genel',
    'İş',
    'Kişisel',
    'Alışveriş',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _addTask() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text('Yeni Görev Ekle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Görev Başlığı',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                items: categories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _titleController.clear();
                Navigator.pop(context);
              },
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_titleController.text.isNotEmpty) {
                  taskBox.add(
                    TaskModel(
                      title: _titleController.text,
                      category: selectedCategory,
                    ),
                  );
                  _titleController.clear();
                  Navigator.pop(context);
                }
              },
              child: const Text('Ekle'),
            ),
          ],
        );
      },
    );
  }

  List<TaskModel> _filteredTasks() {
    final search = _searchController.text.toLowerCase();
    final all = taskBox.values.toList();

    // Kategori filtrele
    final filtered = (filterCategory == 'Tümü')
        ? all
        : all.where((t) => t.category == filterCategory).toList();

    // Arama filtrele
    final searched = search.isEmpty
        ? filtered
        : filtered
              .where((t) => t.title.toLowerCase().contains(search))
              .toList();

    // Tarihe göre sıralama (null olanlar en sona)
    searched.sort((a, b) {
      if (a.dueDate == null && b.dueDate == null) return 0;
      if (a.dueDate == null) return 1;
      if (b.dueDate == null) return -1;
      return a.dueDate!.compareTo(b.dueDate!);
    });

    return searched;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTask,
        label: const Text('Yeni Görev'),
        icon: const Icon(Icons.add),
      ),
      appBar: AppBar(
        title: const Text('Görevlerim'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // search
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Görev ara...',
                filled: true,
                fillColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest.withOpacity(0.12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // category chips
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: filterOptions.length,
                itemBuilder: (context, index) {
                  final cat = filterOptions[index];
                  final isSelected = filterCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (_) => setState(() => filterCategory = cat),
                      selectedColor: Colors.deepPurple.shade300,
                      backgroundColor: Colors.grey.shade300,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // animated switch between empty / list
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: taskBox.listenable(),
                builder: (context, Box<TaskModel> box, _) {
                  final tasks = _filteredTasks();

                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: tasks.isEmpty
                        ? const Center(
                            key: ValueKey('empty'),
                            child: Text(
                              'Görev bulunamadı',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.separated(
                            key: const ValueKey('list'),
                            itemCount: tasks.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 6),
                            itemBuilder: (context, index) {
                              final task = tasks[index];
                              // box.values.toList().indexOf(task) kullanımı yavaş olabilir ama küçük listeler için sorun çıkarmaz.
                              final realIndex = box.values.toList().indexOf(
                                task,
                              );
                              return TaskTile(task: task, index: realIndex);
                            },
                          ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
