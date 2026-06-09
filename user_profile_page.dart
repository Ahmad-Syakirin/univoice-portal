import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_page.dart'; // 👈 CRITICAL: Ensure this import matches your login file name

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // 📧 POPUP TO CHANGE EMAIL
  void _showChangeEmailDialog() {
    final TextEditingController emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Change Email", style: TextStyle(color: Color(0xFF0D47A1), fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Enter your new email address. You will need to verify it before it updates."),
            const SizedBox(height: 15),
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                hintText: "new.email@example.com",
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D47A1)),
            onPressed: () async {
              try {
                final newEmail = emailController.text.trim();
                if (newEmail.isEmpty) return;

                await currentUser!.verifyBeforeUpdateEmail(newEmail);

                if (!mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Verification email sent! Check your inbox."), backgroundColor: Colors.green)
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red)
                );
              }
            },
            child: const Text("Update", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) return const Center(child: Text("No user logged in"));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("My Profile", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        // Fetches the username from your Firestore 'users' collection
        future: FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          String username = "Student User";
          if (snapshot.hasData && snapshot.data!.exists) {
            username = snapshot.data!['username'] ?? "User";
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // 👤 AVATAR
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Color(0xFF1976D2),
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 25),

                // 📋 INFO CARDS
                _infoTile(Icons.badge, "Username", username),
                _infoTile(Icons.email, "Email Address", currentUser!.email ?? "N/A"),

                const SizedBox(height: 30),

                // ✏️ ACTION BUTTONS
                _actionButton(
                  "Change Email Address",
                  Icons.edit,
                  _showChangeEmailDialog,
                  Colors.white,
                  const Color(0xFF0D47A1),
                ),

                const SizedBox(height: 15),

                // 🚪 LOG OUT BUTTON (FULLY FIXED)
                _actionButton(
                  "Log Out",
                  Icons.logout,
                      () async {
                    // Sign out from Firebase
                    await FirebaseAuth.instance.signOut();

                    if (!mounted) return;

                    // Clear the entire navigation stack and jump to LoginPage
                    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const LoginPage()),
                          (route) => false,
                    );
                  },
                  Colors.redAccent,
                  Colors.white,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // 🏗️ HELPER WIDGET: Information Card
  Widget _infoTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0D47A1)),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  // 🏗️ HELPER WIDGET: Button Style
  Widget _actionButton(String label, IconData icon, VoidCallback onTap, Color bgColor, Color textColor) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: textColor),
        label: Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: textColor.withOpacity(0.2)),
          ),
        ),
      ),
    );
  }
}