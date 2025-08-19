import 'package:flutter/material.dart';

class PostFoundItemScreen extends StatelessWidget {
  const PostFoundItemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Report Found Item")),
      body: const Center(
        child: Text(
          "Post Found Item Screen 📝",
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
