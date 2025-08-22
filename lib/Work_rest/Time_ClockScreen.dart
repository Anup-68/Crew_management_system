import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TimeClockScreen extends StatefulWidget {
  const TimeClockScreen({super.key});

  @override
  State<TimeClockScreen> createState() => _TimeClockScreenState();
}

class _TimeClockScreenState extends State<TimeClockScreen> {
  String userId = '';

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      userId = user.uid;
    }
  }

  Stream<QuerySnapshot> _getAttendanceStream() {
    if (userId.isEmpty) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('Attendance')
        .where('user_id', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  String _formatTime(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      return DateFormat('dd MMM yyyy – hh:mm a').format(dateTime);
    } catch (e) {
      return 'Invalid time';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (userId.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("User not logged in")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Time Clock Logs')),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getAttendanceStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(child: Text('No attendance records found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>?;

              if (data == null || !data.containsKey('timestamp')) {
                return const SizedBox.shrink();
              }

              final method = data['method'] ?? 'unknown';
              final timestamp = data['timestamp'] ?? '';
              final type = data['type'] ?? 'check-in';
              final location = data['location'] ?? 'unknown';
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                child: ListTile(
                  leading: Icon(
                    type == 'check-in' ? Icons.login : Icons.logout,
                    color: type == 'check-in' ? Colors.green : Colors.red,
                  ),
                  title: Text(
                    '${type.toUpperCase()} via ${method.toUpperCase()}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_formatTime(timestamp)),
                      Text('Location: $location'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
