import 'package:flutter/material.dart';

class MoodCheckerScreen extends StatelessWidget {
  const MoodCheckerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final moods = ["😊", "😐", "😔", "😡", "😭"];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mood Checker"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("How are you feeling today?",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Wrap(
              spacing: 20,
              children: moods.map((mood) {
                return GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text("You selected: $mood"),
                      duration: const Duration(seconds: 1),
                    ));
                  },
                  child: Text(
                    mood,
                    style: const TextStyle(fontSize: 40),
                  ),
                );
              }).toList(),
            )
          ],
        ),
      ),
    );
  }
}
