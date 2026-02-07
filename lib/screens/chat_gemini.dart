import 'package:flutter/material.dart';
import 'package:quotesapp/services/gemini_services.dart';

class ChatGeminiScreen extends StatefulWidget {
  final Function(String) onAddTask;
  const ChatGeminiScreen({super.key, required this.onAddTask});

  @override
  State<ChatGeminiScreen> createState() => _ChatGeminiScreenState();
}

class _ChatGeminiScreenState extends State<ChatGeminiScreen> {
  final TextEditingController _chatController = TextEditingController();
  bool isDevMode = true;
  List<Map<String, dynamic>> messages =
      []; //dynamic lets u add how many ever keys u want no null safety tho
  bool isLoading = false;

  //List<String> aiTasks = [];
  //int selectedTaskIndex = -1;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    messages.add({
      "role": "ai",
      "text": "Hey there.. tell me what you feel",
      "type": "text",
    });
  }

  Future<String> getMockReply(String userText) async {
    await Future.delayed(const Duration(seconds: 1));

    if (userText.toLowerCase().contains("tired")) {
      return """
1. Take a 10 minute power nap
2. Drink water
3. Do light stretching
4. List tomorrow’s top task
5. Sleep early tonight
""";
    }

    if (userText.toLowerCase().contains("anxious")) {
      return """
1. Take 5 deep breaths
2. Write down worries
3. Tidy your room
4. Do a 5-minute walk
5. Listen to calm music
""";
    }

    return """
1. Organize your tasks
2. Pick one small win
3. Start a 5-minute timer
4. Remove distractions
5. Reward yourself
""";
  }

  Future<void> sendMessage() async {
    final prompt;
    final text = _chatController.text.trim();
    if (text.isEmpty || isLoading) return;

    setState(() {
      messages.add({"role": "user", "text": text, "type": "text"});
      messages.add({"role": "ai", "text": "Thinking… 🤔"});
      isLoading = true;
      _chatController.clear();
    });
    prompt =
        """
    You are a helpful productivity assistant.
    

The user is feeling: "$text"

Based on this mood:
- Generate EXACTLY 5 simple, practical tasks
- Tasks should be small and doable
- Number them from 1 to 5
- No extra explanation
  return only in the format:
  1. Task one
  2. task two
  3. task three
  4. task four
  5. task five

""";

    try {
      final reply = isDevMode
          ? await getMockReply(text)
          : await GeminiService.sendMessage(prompt);

      if (!mounted) return;

      setState(() {
        // remove the last "Thinking…" message SAFELY
        if (messages.isNotEmpty && messages.last["text"] == "Thinking… 🤔") {
          messages.removeLast();
        }

        final tasks = extractTasks(reply);
        messages.add({
          "role": "ai",
          "type": "tasks",
          "tasks": tasks,
          "selectedIndex": -1,
        });

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        if (messages.isNotEmpty && messages.last["text"] == "Thinking… 🤔") {
          messages.removeLast();
        }

        messages.add({
          "role": "ai",
          "text": "Sorry 😅 something went wrong. Try again.",
        });
        isLoading = false;
      });
    }
  }

  List<String> extractTasks(String geminiText) {
    return geminiText
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map((line) => line.replaceFirst(RegExp(r'^\d+\.\s*'), ''))
        .toList();
  }

  Widget _buildTaskMessage(Map<String, dynamic> msg) {
    final List<String> tasks = List<String>.from(msg["tasks"]);
    final int selectedIndex = msg["selectedIndex"];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "pick one task",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        ...List.generate(tasks.length, (index) {
          //like a for loop i<tasks.length
          return RadioListTile<int>(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              tasks[index],
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            value: index,
            groupValue: selectedIndex,
            onChanged: (value) {
              setState(() {
                msg["selectedIndex"] = value;
              });
            },
          );
        }),
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton(
            onPressed: selectedIndex == -1
                ? null
                : () {
                    final task = tasks[selectedIndex];
                    widget.onAddTask(task);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Added: $task"),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
            child: const Text("add"),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Feeling Stuck?")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isUser = msg["role"] == "user";

                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isUser
                            ? Colors.blueAccent
                            : Colors.grey.shade300,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                          bottomRight: Radius.circular(isUser ? 0 : 12),
                          bottomLeft: Radius.circular(isUser ? 12 : 0),
                        ),
                      ),
                      child: msg["type"] == "tasks"
                          ? _buildTaskMessage(msg)
                          : Text(
                              msg["text"]!,
                              style: TextStyle(
                                color: isUser ? Colors.white : Colors.black,
                              ),
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(),
            ),

          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => sendMessage(),
                    decoration: const InputDecoration(
                      hintText: "Tell me how you feel..",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: isLoading ? null : sendMessage,
                  icon: Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
