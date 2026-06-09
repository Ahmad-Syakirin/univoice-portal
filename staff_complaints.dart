import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StaffComplaintsPage extends StatefulWidget {
  const StaffComplaintsPage({super.key});

  @override
  State<StaffComplaintsPage> createState() => _StaffComplaintsPageState();
}

class _StaffComplaintsPageState extends State<StaffComplaintsPage> {
  String _selectedFilter = 'All';

  Future<void> _updateStatus(String docId, String newStatus, {String? resolverName}) async {
    Map<String, dynamic> data = {'status': newStatus};
    if (newStatus == 'resolved' && resolverName != null) {
      data['resolvedBy'] = resolverName;
    }
    await FirebaseFirestore.instance.collection('complaints').doc(docId).update(data);
  }

  void _showResolveDialog(String docId) {
    final TextEditingController nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Resolve Complaint"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: "Enter your name", hintText: "e.g., Mr. John", border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                _updateStatus(docId, 'resolved', resolverName: nameController.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text("SUBMIT"),
          ),
        ],
      ),
    );
  }

  // 🕒 UTC+8 MALAYSIA TIME FIX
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Manage Complaints", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF0D47A1),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(75),
          child: _buildFilterBar(),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('complaints').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          var docs = snapshot.data!.docs;
          if (_selectedFilter != 'All') {
            docs = docs.where((doc) => doc['status'] == _selectedFilter.toLowerCase()).toList();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final String id = doc.id;
              final String status = data['status'] ?? 'pending';

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.all(15),
                      title: Text(data['title'] ?? 'No Title', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data['description'] ?? ''),
                          const SizedBox(height: 10),
                          if (status == 'resolved' && data['resolvedBy'] != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle, size: 16, color: Colors.green),
                                  const SizedBox(width: 5),
                                  Text("Resolved by: ${data['resolvedBy']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                                ],
                              ),
                            ),
                          // ✅ Wrap fixes metadata overflow
                          Wrap(
                            spacing: 15,
                            children: [
                              Text("📍 ${data['campus'] ?? 'N/A'}", style: const TextStyle(fontSize: 12)),
                              Text("📅 ${_formatDate(data['createdAt'])}", style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                      trailing: _statusChip(status),
                    ),
                    const Divider(height: 1),
                    Row(
                      children: [
                        _actionBtn(id, "RESOLVE", "resolved", Colors.green, isResolve: true),
                        _verticalDivider(),
                        _actionBtn(id, "REJECT", "rejected", Colors.red),
                        _verticalDivider(),
                        _actionBtn(id, "PENDING", "pending", Colors.orange),
                      ],
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ✅ OVERFLOW FIX: FittedBox added to prevent UI breakage on small screens
  Widget _buildFilterBar() {
    final List<String> filters = ['All', 'Pending', 'Resolved', 'Rejected'];
    return Container(
      height: 75,
      padding: const EdgeInsets.only(bottom: 20, left: 10, right: 10),
      child: Row(
        children: filters.map((filter) {
          bool isSelected = _selectedFilter == filter;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilter = filter),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.5)),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      child: Text(filter, style: TextStyle(color: isSelected ? const Color(0xFF0D47A1) : Colors.white)),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ✅ OVERFLOW FIX: FittedBox added to action buttons
  Widget _actionBtn(String id, String label, String status, Color color, {bool isResolve = false}) {
    return Expanded(
      child: TextButton(
        onPressed: () => isResolve ? _showResolveDialog(id) : _updateStatus(id, status),
        child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12))
        ),
      ),
    );
  }

  Widget _verticalDivider() => Container(width: 1, height: 25, color: Colors.grey[200]);

  Widget _statusChip(String status) {
    Color color = status == 'resolved' ? Colors.green : (status == 'rejected' ? Colors.red : Colors.orange);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}