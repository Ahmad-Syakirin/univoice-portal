import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ✅ FIXED: Changed class name and constructor to StaffHomePage
class StaffHomePage extends StatelessWidget {
  const StaffHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('complaints').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;

          // 📊 1. BASIC DATA CALCULATIONS (Your original stats)
          int total = docs.length;
          int pending = docs.where((doc) => doc['status'] == 'pending').length;
          int resolved = docs.where((doc) => doc['status'] == 'resolved').length;
          int rejected = docs.where((doc) => doc['status'] == 'rejected').length;

          // 📊 2. NEW ANALYTICS (Ratings & Campus)
          double totalRatingScore = 0;
          int totalRatingsGiven = 0;
          Map<String, int> campusCounts = {};

          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;

            // Calculate Ratings
            if (data.containsKey('rating') && data['rating'] != null) {
              double rating = num.tryParse(data['rating'].toString())?.toDouble() ?? 0.0;
              if (rating > 0) {
                totalRatingScore += rating;
                totalRatingsGiven++;
              }
            }

            // Group by Campus
            String campus = data.containsKey('campus') && data['campus'].toString().isNotEmpty
                ? data['campus']
                : 'Unspecified';
            campusCounts[campus] = (campusCounts[campus] ?? 0) + 1;
          }

          double averageRating = totalRatingsGiven > 0 ? (totalRatingScore / totalRatingsGiven) : 0.0;

          return Column(
            children: [
              // 🔹 HEADER WITH GRADIENT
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
                      bottomRight: Radius.circular(35)
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                            "Staff Panel",
                            style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)
                        ),
                        Text(
                            "System Overview & Analytics",
                            style: TextStyle(color: Colors.white70, fontSize: 14)
                        ),
                      ],
                    ),
                    const Icon(Icons.badge_rounded, color: Colors.white, size: 30), // ✅ Changed icon to badge to match Staff
                  ],
                ),
              ),

              // 📜 SCROLLABLE CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                          "Statistics",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))
                      ),
                      const SizedBox(height: 15),

                      // 📊 STATS GRID
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        childAspectRatio: 1.3,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _statCard("Total", total.toString(), Colors.blue),
                          _statCard("Pending", pending.toString(), Colors.orange),
                          _statCard("Resolved", resolved.toString(), Colors.green),
                          _statCard("Rejected", rejected.toString(), Colors.red),
                        ],
                      ),

                      const SizedBox(height: 30),
                      const Text("Overall Service Rating", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
                      const SizedBox(height: 15),

                      // ⭐ AVERAGE RATING CARD
                      Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF0D47A1), Color(0xFF1976D2)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.amber, size: 60),
                            const SizedBox(width: 20),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  totalRatingsGiven > 0 ? "${averageRating.toStringAsFixed(1)} / 5.0" : "No Ratings",
                                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                Text(
                                  "Based on $totalRatingsGiven student ${totalRatingsGiven == 1 ? 'review' : 'reviews'}",
                                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),
                      const Text("Complaints by Campus", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
                      const SizedBox(height: 15),

                      // 📍 CAMPUS BREAKDOWN LIST
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)]),
                        child: campusCounts.isEmpty
                            ? const Center(child: Text("No campus data available", style: TextStyle(color: Colors.grey)))
                            : Column(
                          children: campusCounts.entries.map((entry) {
                            String campusName = entry.key;
                            int count = entry.value;
                            double percentage = total > 0 ? (count / total) : 0;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(campusName, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                                      Text("$count tickets", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                      value: percentage,
                                      minHeight: 8,
                                      backgroundColor: Colors.grey.shade200,
                                      valueColor: AlwaysStoppedAnimation<Color>(_getCampusColor(campusName)),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 30),
                      const Text(
                          "System Health",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))
                      ),
                      const SizedBox(height: 15),

                      _healthTile("Database Status", "Operational", Icons.storage, Colors.green),
                      _healthTile("Server Latency", "24ms", Icons.speed, Colors.blue),
                      const SizedBox(height: 20), // Extra padding at the bottom
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // 🏗️ HELPER WIDGETS
  Widget _statCard(String title, String value, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)
          )
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
              value,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)
          ),
          const SizedBox(height: 4),
          Text(
              title,
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)
          ),
        ],
      ),
    );
  }

  Widget _healthTile(String title, String subtitle, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: Text(
            subtitle,
            style: TextStyle(color: color, fontWeight: FontWeight.bold)
        ),
      ),
    );
  }

  Color _getCampusColor(String campus) {
    if (campus.toLowerCase().contains("main")) return const Color(0xFF0D47A1);
    if (campus.toLowerCase().contains("unspecified")) return Colors.grey;
    return const Color(0xFF1976D2); // Default blue for others
  }
}