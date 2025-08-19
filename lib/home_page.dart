import 'package:flutter/material.dart';
import 'screens/post_lost_item_screen.dart';
import 'screens/lost_items_screen.dart';
import 'screens/post_found_item_screen.dart';
import 'screens/found_items_screen.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Report Lost
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PostLostItemScreen()),
                );
              },
              child: const Text('Report Lost'),
            ),
            const SizedBox(height: 20),

            // Report Found
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PostFoundItemScreen()),
                );
              },
              child: const Text('Report Found'),
            ),
            const SizedBox(height: 20),

            // Lost Items
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LostItemsScreen()),
                );
              },
              child: const Text('Lost Items'),
            ),
            const SizedBox(height: 20),

            // Found Items
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FoundItemsScreen()),
                );
              },
              child: const Text('Found Items'),
            ),
          ],
        ),
      ),
    );
  }
}
