import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ActiveCrewPage extends StatefulWidget {
  const ActiveCrewPage({super.key});

  @override
  State<ActiveCrewPage> createState() => _ActiveCrewPageState();
}

class _ActiveCrewPageState extends State<ActiveCrewPage> {
  final DateFormat dateFormat = DateFormat('yyyy-MM-dd');

  Future<List<Map<String, dynamic>>> fetchActiveCrew() async {
    final usersSnapshot =
        await FirebaseFirestore.instance.collection('Attendance').get();

    final now = DateTime.now();
    List<Map<String, dynamic>> activeCrew = [];

    for (var doc in usersSnapshot.docs) {
      final data = doc.data();
      final signOffDate = DateTime.tryParse(data['sign_off_date'] ?? '');
      if (signOffDate != null && now.isBefore(signOffDate)) {
        activeCrew.add(data);
      }
    }

    return activeCrew;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Active Crew Members")),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchActiveCrew(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final crew = snapshot.data!;
          if (crew.isEmpty) {
            return const Center(child: Text("No active crew found."));
          }

          return ListView.builder(
            itemCount: crew.length,
            itemBuilder: (context, index) {
              final member = crew[index];
              return Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(member['faceUrl']),
                  ),
                  title: Text(member['name']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Vessel: ${member['vessel']}"),
                      Text(
                          "From ${member['joining_port']} to ${member['sign_off_port']}"),
                      Text("Join Date: ${member['joining_date']}"),
                      Text("Sign-Off Date: ${member['sign_off_date']}"),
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
