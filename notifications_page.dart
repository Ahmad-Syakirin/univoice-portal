import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Required to get the current user

class NotificationsPage extends StatelessWidget {
  final String role;

  // ✅ Default is User. Navigation now passes "Staff" instead of "Admin"
  const NotificationsPage({super.key, this.role = "User"});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    // ✅ Changed isAdmin to isStaff
    final bool isStaff = role == "Staff";

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        // ✅ Updated Title logic
        title: Text(isStaff ? "Staff Alerts" : "My Alerts",
            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: currentUser == null
          ? const Center(child: Text("Please log in to view notifications.", style: TextStyle(color: Colors.blueGrey)))
          : StreamBuilder<QuerySnapshot>(

        // 📡 SMART QUERY: Staff get all complaints to manage. Users get ONLY their own.
        stream: isStaff
            ? FirebaseFirestore.instance.collection('complaints').orderBy('createdAt', descending: true).snapshots()
            : FirebaseFirestore.instance.collection('complaints').where('userId', isEqualTo: currentUser.uid).snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF0D47A1)));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                  isStaff ? "No complaints yet. You're all caught up!" : "You haven't submitted any complaints yet.",
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 16)
              ),
            );
          }

          // 🔄 Local Sort for Users
          final docs = snapshot.data!.docs.toList();
          if (!isStaff) {
            docs.sort((a, b) {
              final dataA = a.data() as Map<String, dynamic>;
              final dataB = b.data() as Map<String, dynamic>;
              final Timestamp timeA = dataA['createdAt'] as Timestamp? ?? Timestamp.now();
              final Timestamp timeB = dataB['createdAt'] as Timestamp? ?? Timestamp.now();
              return timeB.compareTo(timeA); // Sort newest to oldest
            });
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final String title = data['title'] ?? 'No Title';
              final String description = data['description'] ?? 'No Description';
              final String status = data['status'] ?? 'pending';

              final bool isPending = status == 'pending';
              final bool isResolved = status == 'resolved';

              // 🎨 DYNAMIC UI BASED ON ROLE
              String displayTitle;
              String displaySubtitle;
              IconData icon;
              Color iconColor;

              if (isStaff) {
                displayTitle = isPending ? "Action Required: $title" : "Reviewed: $title";
                displaySubtitle = description;
                icon = isPending ? Icons.warning_rounded : Icons.check_circle_rounded;
                iconColor = isPending ? Colors.orange : (isResolved ? Colors.green : Colors.red);
              } else {
                displayTitle = title;
                displaySubtitle = "Status: ${status.toUpperCase()}\n$description";
                icon = isPending ? Icons.access_time_filled_rounded : (isResolved ? Icons.check_circle_rounded : Icons.cancel_rounded);
                iconColor = isPending ? Colors.orange : (isResolved ? Colors.green : Colors.red);
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: isPending ? Colors.white : Colors.blueGrey.shade50,
                  borderRadius: BorderRadius.circular(15),
                  border: isPending ? Border.all(color: Colors.blue.withOpacity(0.2), width: 1.5) : null,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: iconColor.withOpacity(0.1),
                    child: Icon(icon, color: iconColor),
                  ),
                  title: Text(
                      displayTitle,
                      style: TextStyle(
                          fontWeight: isPending ? FontWeight.bold : FontWeight.w600,
                          color: const Color(0xFF0D47A1)
                      )
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      displaySubtitle,
                      maxLines: isStaff ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.blueGrey),
                    ),
                  ),
                  trailing: isPending
                      ? const Icon(Icons.circle, color: Colors.blueAccent, size: 12)
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}