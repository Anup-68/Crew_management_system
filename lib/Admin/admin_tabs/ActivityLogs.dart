import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ActivityLogs extends StatefulWidget {
  const ActivityLogs({super.key});

  @override
  State<ActivityLogs> createState() => _ActivityLogsState();
}

class _ActivityLogsState extends State<ActivityLogs> {
  String? selectedUserId;
  String? selectedType;
  Map<String, String> userNames = {}; // userId -> name

  @override
  void initState() {
    super.initState();
    fetchUserNames();
  }

  Future<void> fetchUserNames() async {
    final usersSnapshot =
        await FirebaseFirestore.instance.collection('users').get();
    final Map<String, String> names = {};
    for (var doc in usersSnapshot.docs) {
      names[doc.id] = doc['name'] ?? 'Unknown';
    }
    setState(() {
      userNames = names;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Activity Logs")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Filter by user
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedUserId,
                    hint: const Text('Filter by User'),
                    items: userNames.entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() => selectedUserId = value);
                    },
                    isExpanded: true,
                  ),
                ),
                const SizedBox(width: 12),

                // Filter by type (check-in / check-out)
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedType,
                    hint: const Text('Filter by Type'),
                    items: ['check-in', 'check-out']
                        .map((type) => DropdownMenuItem<String>(
                              value: type,
                              child: Text(type),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() => selectedType = value);
                    },
                    isExpanded: true,
                  ),
                ),
              ],
            ),
          ),

          // Logs List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('Attendance')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No logs available.'));
                }

                final logs = snapshot.data!.docs.where((doc) {
                  final uid = doc['user_id'];
                  final type = doc['type'];
                  final matchesUser =
                      selectedUserId == null || selectedUserId == uid;
                  final matchesType =
                      selectedType == null || selectedType == type;
                  return matchesUser && matchesType;
                }).toList();

                if (logs.isEmpty) {
                  return const Center(
                      child: Text('No logs match your filters.'));
                }
                return ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    final userId = log['user_id'] ?? 'Unknown';
                    final name = userNames[userId] ?? userId;
                    final type = log['type'] ?? 'Unknown';
                    final method = log['method'] ?? 'Unknown';
                    final location = log['location'] ?? 'Unknown';
                    final timestamp =
                        DateTime.tryParse(log['timestamp']) ?? DateTime.now();

                    return ListTile(
                      leading: const Icon(Icons.event_note),
                      title: Text("$name • $type"),
                      subtitle: Text(
                        "Method: $method\nLocation: $location\nTime: $timestamp",
                      ),
                      isThreeLine: true,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
