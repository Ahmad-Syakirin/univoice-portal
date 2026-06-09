import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ✅ Updated Imports to match renamed files
import 'signup_page.dart';
import 'main_navigation.dart';
import 'staff_main_navigation.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // 🧠 State variables
  String? _selectedRole; // Holds 'Staff' or 'User'
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  // 🔐 The "Gatekeeper" Login Logic
  Future<void> _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError("Please fill in all fields.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Authenticate with Firebase
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // 2. Fetch User Data from Firestore
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!userDoc.exists) {
        throw "User record not found in database.";
      }

      String actualRole = userDoc['role']; // e.g., 'Staff' or 'User'

      // 3. Role Validation (Security Check)
      // Prevents a 'User' from logging into the 'Staff' portal and vice-versa
      if (actualRole != _selectedRole) {
        await FirebaseAuth.instance.signOut();
        throw "Unauthorized: You do not have $_selectedRole privileges.";
      }

      // 4. Navigate to the correct Dashboard
      if (!mounted) return;

      if (_selectedRole == 'Staff') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const StaffMainNavigation()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => MainNavigation(userId: userCredential.user!.uid)),
        );
      }
    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? "Authentication failed.");
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- HEADER SECTION ---
            Container(
              height: 300,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(80)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.school, size: 80, color: Colors.white),
                  SizedBox(height: 10),
                  Text("UniVoice", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  Text("Student & Staff Portal", style: TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(30.0),
              child: _selectedRole == null ? _buildRoleSelection() : _buildLoginForm(),
            ),
          ],
        ),
      ),
    );
  }

  // --- UI: ROLE SELECTION ---
  Widget _buildRoleSelection() {
    return Column(
      children: [
        const Text("Welcome Back!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
        const SizedBox(height: 10),
        const Text("Please select your role to continue", style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 40),
        _roleButton(
          title: "Student",
          icon: Icons.person,
          bgColor: const Color(0xFFF0F4F8),
          textColor: const Color(0xFF0D47A1),
          onTap: () => setState(() => _selectedRole = 'User'),
        ),
        const SizedBox(height: 20),
        _roleButton(
          title: "Staff", // Formerly Admin
          icon: Icons.badge_rounded,
          bgColor: const Color(0xFF0D47A1),
          textColor: Colors.white,
          onTap: () => setState(() => _selectedRole = 'Staff'),
        ),
      ],
    );
  }

  // --- UI: LOGIN FORM ---
  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(onPressed: () => setState(() => _selectedRole = null), icon: const Icon(Icons.arrow_back_ios, size: 20)),
            Text("Login as $_selectedRole", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
          ],
        ),
        const SizedBox(height: 30),
        TextField(
          controller: _emailController,
          decoration: _inputStyle("Email Address", Icons.email, const Color(0xFF0D47A1)),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: _inputStyle("Password", Icons.lock, const Color(0xFF0D47A1)),
        ),
        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D47A1), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
            onPressed: _isLoading ? null : _handleLogin,
            child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("SIGN IN", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
        if (_selectedRole == 'User') ...[
          const SizedBox(height: 20),
          Center(
            child: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpPage())),
              child: const Text("Don't have an account? Sign Up", style: TextStyle(color: Color(0xFF0D47A1), fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ],
    );
  }

  // --- Reusable UI Helpers ---
  Widget _roleButton({required String title, required IconData icon, required Color bgColor, required Color textColor, required VoidCallback onTap}) {
    return SizedBox(
      width: double.infinity,
      height: 75,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: bgColor, foregroundColor: textColor, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
        onPressed: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: 15),
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputStyle(String label, IconData icon, Color color) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: color),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: color, width: 2), borderRadius: BorderRadius.circular(15)),
    );
  }
}