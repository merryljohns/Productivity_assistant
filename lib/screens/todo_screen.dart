import 'package:flutter/material.dart';
import 'package:quotesapp/screens/auth_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quotesapp/screens/completed_tasks.dart';
import 'package:quotesapp/services/quote_service.dart';
import 'package:quotesapp/screens/chat_gemini.dart';

class ToDo {
  String title;
  bool isDone;
  DateTime? dueDate;
  ToDo({required this.title, this.dueDate, this.isDone = false});

  String toStorage() {
    return '$title|$isDone|${dueDate == null ? 'null' : dueDate!.toIso8601String()}';
  }

  static ToDo fromStorage(String value) {
    final parts = value.split('|');
    return ToDo(
      title: parts[0],
      isDone: parts[1] == 'true',
      dueDate: parts[2] == 'null' ? null : DateTime.parse(parts[2]),
    );
  }
}

class ToDoScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const ToDoScreen({super.key, required this.onToggleTheme});

  @override
  State<ToDoScreen> createState() => _ToDoScreenState();
}

class _ToDoScreenState extends State<ToDoScreen> {
  final TextEditingController _controller = TextEditingController();
  List<ToDo> todos = [];
  DateTime? selectedDate;
  String quote = "Loading motivation..";
  bool isLoadingQuote = true;

  @override
  void initState() {
    super.initState();
    loadTodos();
    loadQuote();
  }

  Future<void> saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final todoStrings = todos.map((t) => t.toStorage()).toList();
    await prefs.setStringList('todos', todoStrings);
  }

  Future<void> loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final storedTodos = prefs.getStringList('todos');
    if (storedTodos != null) {
      setState(() {
        todos = storedTodos.map((e) => ToDo.fromStorage(e)).toList();
      });
    }
  }

  void addToDo() async {
    if (_controller.text.isEmpty) return;
    if (selectedDate == null) {
      bool proceed = await showDateErrorDialog();
      if (!proceed) return;
    }
    setState(() {
      todos.add(ToDo(title: _controller.text, dueDate: selectedDate));
      _controller.clear();
      selectedDate = null;
    });
    saveTodos();
  }

  void addTask_Chatbot(String task) {
    setState(() {
      todos.add(ToDo(title: task));
    });
    saveTodos();
  }

  void toggleToDo(int index) {
    setState(() {
      todos[index].isDone = !todos[index].isDone;
    });
    saveTodos();
  }

  void deleteToDo(int index) {
    setState(() {
      todos.removeAt(index);
    });
    saveTodos();
  }

  List<ToDo> get completedTodos => todos.where((t) => t.isDone).toList();

  Future<bool> showDateErrorDialog() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return AlertDialog(
              title: const Text("No due date"),
              content: const Text(
                "No date selected. Are you sure you want to add this task without a due date?",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text("NO"),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text("YES"),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  Future<void> pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> loadQuote() async {
    setState(() => isLoadingQuote = true);
    try {
      final q = await QuoteService.fetchQuote();
      setState(() => quote = q);
    } catch (e) {
      setState(() => quote = "Failed to load quote. Try again!");
    } finally {
      setState(() => isLoadingQuote = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
        title: const Text("Productivity Assistant"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              padding: EdgeInsets.all(39),
              child: Text("Menu"),
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 202, 160, 228),
              ),
            ),
            ListTile(
              title: const Text("Completed Tasks"),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        CompletedScreen(completedTodos: completedTodos),
                  ),
                );
              },
            ),
            ListTile(
              title: const Text("Sign out"),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => AuthScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  isLoadingQuote
                      ? const CircularProgressIndicator()
                      : Text(
                          quote,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: loadQuote,
                    icon: const Icon(Icons.refresh),
                    label: const Text("new quote"),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(hintText: "Enter a task"),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: addToDo,
                  child: const Icon(Icons.add),
                ),
                IconButton(
                  onPressed: () => pickDate(context),
                  icon: const Icon(Icons.calendar_today),
                ),
              ],
            ),
            if (selectedDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  "Selected date: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 20),
            Expanded(
              child: todos.isEmpty
                  ? Center(
                      child: Text(
                        "No tasks yet😉",
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    )
                  : ListView.builder(
                      itemCount: todos.length,
                      itemBuilder: (context, index) {
                        final todo = todos[index];
                        return Dismissible(
                          key: Key(todo.title),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) => deleteToDo(index),
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            color: Colors.red,
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          child: Card(
                            elevation: 3,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            color: todo.isDone
                                ? Theme.of(context).colorScheme.onSurfaceVariant
                                : null,
                            child: ListTile(
                              leading: Checkbox(
                                value: todo.isDone,
                                onChanged: (_) => toggleToDo(index),
                              ),
                              title: Text(
                                todo.title,
                                style: TextStyle(
                                  decoration: todo.isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: todo.dueDate != null
                                  ? Text(
                                      "Due: ${todo.dueDate!.day}/${todo.dueDate!.month}/${todo.dueDate!.year}",
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    )
                                  : const Text(
                                      "no due date",
                                      style: TextStyle(color: Colors.grey),
                                    ),
                              trailing: IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => showEditTodoDialog(index),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ChatGeminiScreen(onAddTask: addTask_Chatbot),
                  ),
                );
              },
              child: const Text("Suggest more tasks?"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> showEditTodoDialog(int index) async {
    final todo = todos[index];
    final TextEditingController editController = TextEditingController(
      text: todo.title,
    );
    DateTime? selectedDate = todo.dueDate;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Edit Task"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: editController,
                    decoration: const InputDecoration(labelText: "Task name"),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        selectedDate == null
                            ? "no due date"
                            : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate ?? DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_today),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("CANCEL"),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      todo.title = editController.text;
                      todo.dueDate = selectedDate;
                    });
                    saveTodos();
                    Navigator.pop(context);
                  },
                  child: const Text("SAVE"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
