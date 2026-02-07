import 'package:flutter/material.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

class MoodChatScreen extends StatefulWidget {
  const MoodChatScreen({super.key});

  @override
  State<MoodChatScreen> createState() => _MoodChatScreenState();
}

class _MoodChatScreenState extends State<MoodChatScreen> {
  final TextEditingController _controller = TextEditingController();

  List<ChatMessage> messages = [
    ChatMessage(text: "Hey, how are you feeling right now?", isUser: false),
  ];
  String getSuggestionFromMood(String mood) {
    mood = mood.toLowerCase();
    if (mood.contains("lazy") || mood.contains("tired")) {
      return "that okay lets do one tiny task";
    }
    if (mood.contains("stressed")) {
      return "take a deep breath, maybe a small break?";
    }
    if (mood.contains("motivated")) {
      return "Nice! 🚀 Add a task and crush it today.";
    }
    if (mood.contains("sad")) {
      return "Be kind to yourself 💙 Maybe something gentle?";
    }

    return "How about picking the easiest task from your list?";
  }

  void sendMessage() {
    final userText = _controller.text.trim();
    if (userText.isEmpty) return;

    setState(() {
      messages.add(ChatMessage(text: userText, isUser: true));
      messages.add(
        ChatMessage(text: getSuggestionFromMood(userText), isUser: false),
      );
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mood Assistent")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                return Align(
                  alignment: msg.isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: msg.isUser
                          ? Colors.blue.shade200
                          : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(msg.text),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Type your mood..",
                    ),
                  ),
                ),
                IconButton(onPressed: sendMessage, icon: Icon(Icons.send)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
