import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class JourneyDetailsScreen extends StatelessWidget {
  const JourneyDetailsScreen({super.key});

  String formatDate(String rawDate) {
    try {
      final date = DateTime.parse(rawDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return 'Invalid date';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("User not logged in.")),
      );
    }

    final userId = user.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('My Journey Details')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('journey_details')
            .where('user_id', isEqualTo: userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('❌ Error fetching data'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final journeys = snapshot.data?.docs ?? [];

          if (journeys.isEmpty) {
            return const Center(child: Text('No journey records found.'));
          }

          return ListView.builder(
            itemCount: journeys.length,
            itemBuilder: (context, index) {
              final data = journeys[index].data() as Map<String, dynamic>;

              final vessel = data['vessel'] ?? 'Unknown Vessel';
              final joiningPort = data['joining_port'] ?? 'N/A';
              final signOffPort = data['sign_off_port'] ?? 'N/A';
              final joiningDateRaw = data['joining_date'] ?? '';
              final signOffDateRaw = data['sign_off_date'] ?? '';

              final joiningDate = formatDate(joiningDateRaw);
              final signOffDate = formatDate(signOffDateRaw);

              final parsedSignOff = DateTime.tryParse(signOffDateRaw);
              final now = DateTime.now();

              final status =
                  (parsedSignOff != null && now.isAfter(parsedSignOff))
                      ? '✅ Journey Completed'
                      : '🟡 Ongoing';

              final statusColor =
                  status.contains('Completed') ? Colors.green : Colors.orange;

              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vessel,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueAccent,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('🛳️ Joining Port: $joiningPort'),
                      Text('📅 Joining Date: $joiningDate'),
                      const SizedBox(height: 6),
                      Text('⚓ Sign Off Port: $signOffPort'),
                      Text('📅 Sign Off Date: $signOffDate'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.info_outline, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            status,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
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
