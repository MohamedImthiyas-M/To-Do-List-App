import 'package:flutter/material.dart';

void main() {
  runApp(const TodoListApp());
}

/// Data model representing a single to-do task, kept separate from widgets.
class TodoItem {
  final int id;
  final String title;
  bool isDone;

  TodoItem({
    required this.id,
    required this.title,
    this.isDone = false,
  });
}

/// Root widget configuring the Material 3 theme and initial screen.
class TodoListApp extends StatelessWidget {
  const TodoListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF6D28D9),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const TodoPage(),
    );
  }
}

/// Interactive single-screen To-Do List using ListView.builder and Dismissible.
class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final List<TodoItem> _todos = [];
  final TextEditingController _taskController = TextEditingController();
  int _nextId = 1;

  int get _remainingCount => _todos.where((task) => !task.isDone).length;
  int get _completedCount => _todos.where((task) => task.isDone).length;

  void _addTask() {
    final text = _taskController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _todos.insert(
        0,
        TodoItem(
          id: _nextId++,
          title: text,
        ),
      );
    });
    _taskController.clear();
  }

  void _toggleTask(TodoItem task, bool? value) {
    setState(() {
      task.isDone = value ?? false;
    });
  }

  void _deleteTask(int index) {
    final removedTask = _todos[index];
    setState(() {
      _todos.removeAt(index);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${removedTask.title}"'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              final safeIndex = index.clamp(0, _todos.length);
              _todos.insert(safeIndex, removedTask);
            });
          },
        ),
      ),
    );
  }

  void _clearCompleted() {
    setState(() {
      _todos.removeWhere((task) => task.isDone);
    });
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Text(
          'To-Do ($_remainingCount left)',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        surfaceTintColor: Colors.transparent,
        elevation: 0.5,
        actions: [
          if (_completedCount > 0)
            IconButton(
              tooltip: 'Clear completed',
              icon: const Icon(Icons.cleaning_services_outlined),
              onPressed: _clearCompleted,
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              children: [
                // Input bar for adding new tasks
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0D0F172A),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _taskController,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _addTask(),
                          decoration: const InputDecoration(
                            hintText: 'Add a new task...',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: _addTask,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6D28D9),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Summary bar when tasks exist
                if (_todos.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$_remainingCount remaining · $_completedCount completed',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const Text(
                          'Swipe left or right to delete',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Task list or friendly empty state
                Expanded(
                  child: _todos.isEmpty
                      ? const _EmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          itemCount: _todos.length,
                          itemBuilder: (context, index) {
                            final task = _todos[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Dismissible(
                                key: ValueKey(task.id),
                                onDismissed: (_) => _deleteTask(index),
                                background: const _DeleteBackground(
                                  alignment: Alignment.centerLeft,
                                ),
                                secondaryBackground: const _DeleteBackground(
                                  alignment: Alignment.centerRight,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: task.isDone
                                        ? const Color(0xFFF8FAFC)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: task.isDone
                                          ? const Color(0xFFE2E8F0)
                                          : const Color(0xFFDDD6FE),
                                    ),
                                  ),
                                  child: CheckboxListTile(
                                    value: task.isDone,
                                    onChanged: (value) =>
                                        _toggleTask(task, value),
                                    activeColor: const Color(0xFF6D28D9),
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    title: Text(
                                      task.title,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: task.isDone
                                            ? FontWeight.w400
                                            : FontWeight.w500,
                                        color: task.isDone
                                            ? const Color(0xFF94A3B8)
                                            : const Color(0xFF0F172A),
                                        decoration: task.isDone
                                            ? TextDecoration.lineThrough
                                            : TextDecoration.none,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Red background revealed behind a task card while swiping to delete.
class _DeleteBackground extends StatelessWidget {
  final Alignment alignment;

  const _DeleteBackground({required this.alignment});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(
        Icons.delete_outline,
        color: Colors.white,
        size: 24,
      ),
    );
  }
}

/// Friendly placeholder shown when the to-do list has no items.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFEDE9FE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.task_alt,
                size: 44,
                color: Color(0xFF6D28D9),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Nothing to do yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Type a task above and tap Add to get started.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
