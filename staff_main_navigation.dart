import 'package:flutter/material.dart';

// ✅ Updated to the renamed files
import 'staff_home_page.dart';
import 'staff_complaints.dart';
import 'staff_profile_page.dart';
import 'notifications_page.dart';

class StaffMainNavigation extends StatefulWidget {
  const StaffMainNavigation({super.key});

  @override
  State<StaffMainNavigation> createState() => _StaffMainNavigationState();
}

class _StaffMainNavigationState extends State<StaffMainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const StaffHomePage(),
    const StaffComplaintsPage(),
    const NotificationsPage(role: "Staff"), // Changed to Staff
    const StaffProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10)]),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF0D47A1),
          unselectedItemColor: Colors.blueGrey.withOpacity(0.4),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: "Dashboard"),
            BottomNavigationBarItem(icon: Icon(Icons.badge_rounded), label: "Manage"), // Changed to match Staff
            BottomNavigationBarItem(icon: Icon(Icons.notifications_rounded), label: "Alerts"),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Profile"),
          ],
        ),
      ),
    );
  }
}