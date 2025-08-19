import 'package:flutter/material.dart';

class FoundItemsScreen extends StatelessWidget {
  const FoundItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Found Items")),
      body: const Center(
        child: Text(
          "List of Found Items 🔍",
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
