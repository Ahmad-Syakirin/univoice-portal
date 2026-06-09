import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserComplaintsPage extends StatelessWidget {
  final String userId;
  const UserComplaintsPage({super.key, required this.userId});

  // 🕒 UTC+8 Malaysia Time Adjustment
  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return "Date Unknown";

    final DateTime d = timestamp.toDate().add(const Duration(hours: 8));

    final String amPm = d.hour >= 12 ? 'PM' : 'AM';
    int hour = d.hour > 12 ? d.hour - 12 : d.hour;
    if (hour == 0) hour = 12;

    final String minute = d.minute.toString().padLeft(2, '0');
    final String day = d.day.toString().padLeft(2, '0');
    final String month = d.month.toString().padLeft(2, '0');
    final String year = d.year.toString();

    return "$day/$month/$year at $hour:$minute $amPm";
  }

  void _showRatingDialog(BuildContext context, String complaintId, String userId) {
    int selectedRating = 5;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Rate Service", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("How satisfied are you with the resolution?", textAlign: TextAlign.center),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) => IconButton(
                  icon: Icon(index < selectedRating ? Icons.star : Icons.star_border, color: Colors.amber, size: 36),
                  onPressed: () => setDialogState(() => selectedRating = index + 1),
                )),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D47A1)),
              onPressed: () async {
                await FirebaseFirestore.instance.collection('feedback').add({
                  'complaintId': complaintId,
                  'userId': userId,
                  'rating': selectedRating,
                  'submittedAt': FieldValue.serverTimestamp(),
                });
                await FirebaseFirestore.instance.collection('complaints').doc(complaintId).update({'rating': selectedRating});
                if (!context.mounted) return;
                Navigator.pop(context);
                // ✅ Removed exclamation mark from SnackBar
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Rating submitted")));
              },
              child: const Text("Submit", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("My Submitted Complaints", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("complaints")
            .where("userId", isEqualTo: userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No complaints found"));

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final docId = docs[index].id;
              final data = docs[index].data() as Map<String, dynamic>;

              final String status = (data["status"] ?? "pending").toString().toLowerCase();
              final String? staffName = data['resolvedBy'];
              final int? rating = data['rating'] as int?;
              final bool isResolved = status == "resolved";

              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: InkWell(
                  onTap: (isResolved && rating == null) ? () => _showRatingDialog(context, docId, userId) : null,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(data["title"] ?? "Title", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                            _buildStatusBadge(status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text("Submitted: ${_formatDate(data['createdAt'] as Timestamp?)}",
                            style: const TextStyle(fontSize: 12, color: Colors.grey)),

                        if (isResolved && staffName != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              children: [
                                const Icon(Icons.person, size: 14, color: Colors.blueGrey),
                                const SizedBox(width: 4),
                                Text(
                                  "Resolved by: $staffName",
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0D47A1)),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 12),
                        Text(data["description"] ?? "", style: TextStyle(color: Colors.grey.shade700, fontSize: 14)),

                        const SizedBox(height: 15),
                        if (isResolved)
                        // ✅ Updated format: "X out of 5 ⭐" with no exclamation mark
                          Text(
                            rating != null ? "Your Rating: $rating out of 5 ⭐" : "Tap to rate this service ⭐",
                            style: TextStyle(
                              color: rating != null ? Colors.green : Colors.amber.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = status == "resolved" ? Colors.green : (status == "rejected" ? Colors.red : Colors.orange);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}