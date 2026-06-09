import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddComplaintPage extends StatefulWidget {
  const AddComplaintPage({super.key});

  @override
  State<AddComplaintPage> createState() => _AddComplaintPageState();
}

class _AddComplaintPageState extends State<AddComplaintPage> {
  final titleController = TextEditingController();
  final descController = TextEditingController();

  bool isLoading = false;

  Future<void> submitComplaint() async {
    if (titleController.text.trim().isEmpty ||
        descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('complaints').add({
        'title': titleController.text.trim(),
        'description': descController.text.trim(),

        // 🔥 FIXED: consistent fields
        'userId': 'user_demo',
        'status': 'pending',
        'category': 'General',

        // 🔥 FIXED: use createdAt everywhere
        'createdAt': FieldValue.serverTimestamp(),
      });

      titleController.clear();
      descController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complaint submitted")),
      );

      Navigator.pop(context); // 🔥 IMPORTANT: go back after submit
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Complaint")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: isLoading ? null : submitComplaint,
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text("Submit"),
            )
          ],
        ),
      ),
    );
  }
}