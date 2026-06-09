import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_complaint_page.dart';

class HomePage extends StatelessWidget {
  final String userId;
  const HomePage({super.key, required this.userId});

  // 🕒 UTC+8 MALAYSIA TIME FIX
  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return "Date Unknown";

    // Add 8 hours to convert UTC to MYT
    final DateTime d = timestamp.toDate().add(const Duration(hours: 8));

    final String amPm = d.hour >= 12 ? 'PM' : 'AM';
    int hour = d.hour > 12 ? d.hour - 12 : d.hour;
    if (hour == 0) hour = 12;
    final String minute = d.minute.toString().padLeft(2, '0');
    return "${d.day}/${d.month}/${d.year} at $hour:$minute $amPm";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: Column(
        children: [
          // --- HEADER SECTION ---
          Container(
            padding: const EdgeInsets.only(top: 60, left: 25, right: 25, bottom: 40),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(35),
                bottomRight: Radius.circular(35),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text("UniVoice", style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
                    Text("University Support Portal", style: TextStyle(color: Colors.white70, fontSize: 14)),
                  ],
                ),
                const CircleAvatar(radius: 25, backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white)),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Quick Actions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
                  const SizedBox(height: 15),

                  // ➕ NEW COMPLAINT BUTTON
                  _buildNewComplaintButton(context),

                  const SizedBox(height: 30),
                  const Text("Your Activity", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
                  const SizedBox(height: 15),

                  // 📊 STATS AND COMPLAINTS LIST
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('complaints')
                        .where('userId', isEqualTo: userId)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const Center(child: LinearProgressIndicator());

                      final docs = snapshot.data!.docs;
                      int activeCount = docs.where((d) => d['status'] == 'pending' || d['status'] == 'in progress').length;
                      int resolvedCount = docs.where((d) => d['status'] == 'resolved').length;

                      return Column(
                        children: [
                          Row(
                            children: [
                              _buildStatBox("Active", activeCount.toString(), Colors.blue),
                              const SizedBox(width: 15),
                              _buildStatBox("Resolved", resolvedCount.toString(), Colors.green),
                            ],
                          ),
                          const SizedBox(height: 30),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text("Recent Complaints", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
                          ),
                          const SizedBox(height: 15),

                          // 📜 THE LIST OF COMPLAINTS
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: docs.length,
                            itemBuilder: (context, index) {
                              final data = docs[index].data() as Map<String, dynamic>;
                              final String status = data['status'] ?? 'pending';
                              final String? staffName = data['resolvedBy']; // 👈 Staff name from Firestore

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                child: Padding(
                                  padding: const EdgeInsets.all(15),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(child: Text(data['title'] ?? 'No Title', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                                          _statusChip(status),
                                        ],
                                      ),
                                      const SizedBox(height: 10),

                                      // ✅ VISIBLE STAFF NAME (Only shows if resolved)
                                      if (status == 'resolved' && staffName != null)
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                          margin: const EdgeInsets.only(bottom: 12),
                                          decoration: BoxDecoration(
                                            color: Colors.green.withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: Colors.green.withOpacity(0.2)),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.badge_outlined, size: 16, color: Colors.green),
                                              const SizedBox(width: 8),
                                              Text(
                                                "Resolved by: $staffName",
                                                style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13),
                                              ),
                                            ],
                                          ),
                                        ),

                                      Text(data['description'] ?? '', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                                      const SizedBox(height: 15),

                                      // Metadata (Wraps to avoid 12px overflow)
                                      Wrap(
                                        spacing: 15,
                                        runSpacing: 5,
                                        children: [
                                          _iconText(Icons.location_on, data['campus'] ?? 'N/A'),
                                          _iconText(Icons.calendar_today, _formatDate(data['createdAt'])),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- UI COMPONENTS ---

  Widget _buildNewComplaintButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AddComplaintPage(userId: userId))),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Row(
          children: [
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.add_task, color: Color(0xFF1976D2), size: 28)),
            const SizedBox(width: 20),
            const Text("New Complaint", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String status) {
    Color color = status == 'resolved' ? Colors.green : (status == 'rejected' ? Colors.red : Colors.orange);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _iconText(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.blueGrey),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
      ],
    );
  }
}