import 'package:flutter/material.dart';
import 'todo_screen.dart';

class CompletedScreen extends StatefulWidget {
  final List<ToDo> completedTodos;
  const CompletedScreen({super.key, required this.completedTodos});

  @override
  State<CompletedScreen> createState() => _CompletedScreenState();
}

class _CompletedScreenState extends State<CompletedScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Completed Tasks"), centerTitle: true),
      body: widget.completedTodos.isEmpty
          ? const Center(
              child: Text(
                "no completed tasks yet",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: widget.completedTodos.length,
              itemBuilder: (context, index) {
                final todo = widget.completedTodos[index];
                return ListTile(
                  leading: const Icon(Icons.check_circle),
                  title: Text(
                    todo.title,
                    style: const TextStyle(
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
