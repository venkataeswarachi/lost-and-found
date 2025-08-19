import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PostLostItemScreen extends StatefulWidget {
  const PostLostItemScreen({super.key});

  @override
  State<PostLostItemScreen> createState() => _PostLostItemScreenState();
}

class _PostLostItemScreenState extends State<PostLostItemScreen> {
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController contactDetailsController = TextEditingController();
  final TextEditingController contactAddressController = TextEditingController();

  File? _imageFile;
  Uint8List? _webImage;
  String? _uploadedImageUrl;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _webImage = bytes;
          _imageFile = null;
        });
      } else {
        setState(() {
          _imageFile = File(pickedFile.path);
          _webImage = null;
        });
      }
    }
  }

  Future<void> _submitForm() async {
    if ((_imageFile == null && _webImage == null) ||
        descriptionController.text.isEmpty ||
        locationController.text.isEmpty ||
        contactDetailsController.text.isEmpty ||
        contactAddressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please fill all fields and upload an image")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 🔐 Get current user
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("User not logged in.");
      }

      // 📤 Upload image to Firebase Storage
      final fileName = "lost_items/${user.uid}/${DateTime.now().millisecondsSinceEpoch}.jpg";
      final storageRef = FirebaseStorage.instance.ref().child(fileName);

      if (kIsWeb && _webImage != null) {
        await storageRef.putData(_webImage!);
      } else if (_imageFile != null) {
        await storageRef.putFile(_imageFile!);
      }

      final imageUrl = await storageRef.getDownloadURL();
      _uploadedImageUrl = imageUrl;

      // 📝 Save item details to Firestore
      await FirebaseFirestore.instance.collection("lost_items").add({
        "userId": user.uid,
        "description": descriptionController.text.trim(),
        "location": locationController.text.trim(),
        "contactDetails": contactDetailsController.text.trim(),
        "contactAddress": contactAddressController.text.trim(),
        "imageUrl": imageUrl,
        "timestamp": FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Lost Item Submitted Successfully")),
      );

      // Clear form
      descriptionController.clear();
      locationController.clear();
      contactDetailsController.clear();
      contactAddressController.clear();
      setState(() {
        _imageFile = null;
        _webImage = null;
        _uploadedImageUrl = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error: $e")),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Report Lost Item")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: _webImage != null
                    ? Image.memory(_webImage!, fit: BoxFit.cover)
                    : _imageFile != null
                        ? Image.file(_imageFile!, fit: BoxFit.cover)
                        : const Center(child: Text("📷 Tap to Upload Image")),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: "Lost Location",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: contactDetailsController,
              decoration: const InputDecoration(
                labelText: "Contact Details (Phone/Email)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: contactAddressController,
              decoration: const InputDecoration(
                labelText: "Contact Address",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 30),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton.icon(
                    onPressed: _submitForm,
                    icon: const Icon(Icons.send),
                    label: const Text("Submit Lost Item"),
                  ),
          ],
        ),
      ),
    );
  }
}
