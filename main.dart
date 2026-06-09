import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

// ✅ 1. Import your newly updated login page!
import 'login_page.dart';

// Import your other pages
import 'new_complaint_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const UniVoiceApp());
}

class UniVoiceApp extends StatelessWidget {
  const UniVoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UniVoice',
      theme: ThemeData(primarySwatch: Colors.blue),
      // ✅ 2. This will now look at your separate login_page.dart file
      home: const LoginPage(),
    );
  }
}

//////////////////////////////////////////////////////////
// SUBMIT PAGE (UNCHANGED UI)
// Note: You should eventually move this to its own file
// called 'submit_complaint_page.dart' to keep things clean!
//////////////////////////////////////////////////////////

class SubmitComplaintPage extends StatefulWidget {
  const SubmitComplaintPage({super.key});

  @override
  State<SubmitComplaintPage> createState() => _SubmitComplaintPageState();
}

class _SubmitComplaintPageState extends State<SubmitComplaintPage> {
  String? selectedCategory;
  final TextEditingController complaintController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Submit Complaint")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              hint: const Text("Select Category"),
              value: selectedCategory,
              items: ["Academic", "Administrative", "Facility"]
                  .map((category) => DropdownMenuItem(
                value: category,
                child: Text(category),
              ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value;
                });
              },
            ),
            const SizedBox(height: 20),

            TextField(
              controller: complaintController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: "Enter Complaint",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Complaint Submitted")),
                );
              },
              child: const Text("Submit"),
            )
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) =>  NewComplaintPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}