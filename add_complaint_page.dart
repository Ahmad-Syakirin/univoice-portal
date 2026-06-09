import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddComplaintPage extends StatefulWidget {
  final String userId;

  const AddComplaintPage({super.key, required this.userId});

  @override
  State<AddComplaintPage> createState() => _AddComplaintPageState();
}

class _AddComplaintPageState extends State<AddComplaintPage> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  String? selectedCampus;

  bool isLoading = false;

  Future<void> submitComplaint() async {
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();

    if (title.isEmpty || description.isEmpty || selectedCampus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields and select a campus")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('complaints').add({
        'title': title,
        'description': description,
        'campus': selectedCampus,
        'userId': widget.userId,
        'status': 'pending',
        'category': 'General',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complaint submitted")),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Complaint")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🏫 DYNAMIC CAMPUS DROPDOWN (Fetched from Firebase 'campus' table)
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('campus').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: "Select Campus (No data found)",
                      border: OutlineInputBorder(),
                    ),
                    items: const [],
                    onChanged: null,
                  );
                }

                List<DropdownMenuItem<String>> campusItems = [];
                for (var doc in snapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  final String campusName = data['name'] ?? 'Unknown Campus';

                  campusItems.add(
                    DropdownMenuItem(
                      value: campusName,
                      child: Text(campusName),
                    ),
                  );
                }

                return DropdownButtonFormField<String>(
                  value: selectedCampus,
                  decoration: const InputDecoration(
                    labelText: "Select Campus",
                    border: OutlineInputBorder(),
                  ),
                  items: campusItems,
                  onChanged: (value) {
                    setState(() {
                      selectedCampus = value;
                    });
                  },
                );
              },
            ),

            const SizedBox(height: 15),

            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Title",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: descriptionController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : submitComplaint,
                child: isLoading
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text("Submit"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}