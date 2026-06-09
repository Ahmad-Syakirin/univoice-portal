import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NewComplaintPage extends StatefulWidget {
  const NewComplaintPage({super.key});

  @override
  State<NewComplaintPage> createState() => _NewComplaintPageState();
}

class _NewComplaintPageState extends State<NewComplaintPage> {
  String? selectedCategory;
  String? selectedCampus;
  bool isAnonymous = false;
  bool isLoading = false;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  Future<void> submitComplaint() async {
    if (isLoading) return;

    if (selectedCategory == null ||
        selectedCampus == null ||
        titleController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields and select a campus")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final User? currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        throw Exception("No user logged in!");
      }

      await FirebaseFirestore.instance.collection('complaints').add({
        'title': titleController.text.trim(),
        'description': descriptionController.text.trim(),
        'category': selectedCategory,
        'campus': selectedCampus,
        'userId': currentUser.uid,
        'status': 'pending',
        'isAnonymous': isAnonymous,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complaint submitted successfully")),
      );

      setState(() {
        selectedCategory = null;
        selectedCampus = null;
        titleController.clear();
        descriptionController.clear();
        isAnonymous = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to submit complaint: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("New Complaint")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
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

              // 📁 CATEGORY DROPDOWN
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  labelText: "Select Category",
                  border: OutlineInputBorder(),
                ),
                items: ["Academic", "Administrative", "Facility"]
                    .map((cat) => DropdownMenuItem(
                  value: cat,
                  child: Text(cat),
                ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value;
                  });
                },
              ),

              const SizedBox(height: 15),

              // 📝 TITLE
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              // 📄 DESCRIPTION
              TextField(
                controller: descriptionController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              // 🕵️ ANONYMOUS SWITCH
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Submit Anonymously", style: TextStyle(fontSize: 16)),
                  Switch(
                    value: isAnonymous,
                    activeColor: const Color(0xFF0D47A1),
                    onChanged: (value) {
                      setState(() {
                        isAnonymous = value;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 🚀 SUBMIT BUTTON
              ElevatedButton(
                onPressed: isLoading ? null : submitComplaint,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D47A1),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Submit Complaint", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}