import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:patientcarehub/Home_functions/BreathingScreen.dart';
import 'package:patientcarehub/Home_functions/moodTrackScreen.dart';
import 'package:patientcarehub/Work_rest/work_Schedule.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  DateTime? parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  double calculateProgress(DateTime? joining, DateTime? signoff) {
    if (joining == null || signoff == null) return 0.0;
    final total = signoff.difference(joining).inDays;
    final elapsed = DateTime.now().difference(joining).inDays;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) {
      return const Center(child: Text("User not signed in."));
    }
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .snapshots(),
      builder: (context, userSnapshot) {
        if (!userSnapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final userData =
            userSnapshot.data!.data() as Map<String, dynamic>? ?? {};
        final userName = userData['name'] ?? 'Unknown';
        final position = userData['position'] ?? 'Unknown';

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('journey_details')
              .doc(userId)
              .snapshots(),
          builder: (context, journeySnapshot) {
            if (!journeySnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final journeyData =
                journeySnapshot.data!.data() as Map<String, dynamic>? ?? {};
            final vessel = journeyData['vessel'] ?? 'Unknown Vessel';
            final joiningDate = parseDate(journeyData['joining_date']);
            final signoffDate = parseDate(journeyData['sign_off_date']);
            final progress = calculateProgress(joiningDate, signoffDate);

            return LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header card
                          Card(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            elevation: 4,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF0072FF),
                                    Color(0xFF00C6FF)
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius:
                                    BorderRadius.all(Radius.circular(16)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Welcome back, $userName!",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "$position - $vessel",
                                    style:
                                        const TextStyle(color: Colors.white70),
                                  ),
                                  if (joiningDate != null &&
                                      signoffDate != null) ...[
                                    Text(
                                      "Joining: ${joiningDate.toLocal().toString().split(' ')[0]}  |  Sign-off: ${signoffDate.toLocal().toString().split(' ')[0]}",
                                      style: const TextStyle(
                                          color: Colors.white70),
                                    ),
                                  ],
                                  const SizedBox(height: 16),
                                  const Text(
                                    "Contract Progress",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  const SizedBox(height: 8),
                                  LinearProgressIndicator(
                                    value: progress,
                                    backgroundColor: Colors.white24,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                            Colors.white),
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton.icon(
                                    onPressed: () {},
                                    icon: const Icon(Icons.download),
                                    label: const Text("Export Report"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: Colors.blue,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Feature grid
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: const [
                              _FeatureTile(
                                  title: "Info",
                                  subtitle: "Get Information of Yours!!!!",
                                  icon: Icons.person_2_outlined,
                                  color: Colors.blueAccent),
                              _FeatureTile(
                                  title: "Mood Check",
                                  subtitle: "How are you feeling?",
                                  icon: Icons.favorite,
                                  color: Colors.red),
                              _FeatureTile(
                                  title: "Breathing",
                                  subtitle: "Calm your mind",
                                  icon: Icons.self_improvement,
                                  color: Colors.deepPurple),
                              _FeatureTile(
                                  title: "Sleep Stories",
                                  subtitle: "Drift off peacefully",
                                  icon: Icons.nights_stay,
                                  color: Colors.teal),
                              _FeatureTile(
                                  title: "Daily Wisdom",
                                  subtitle: "Ancient insights",
                                  icon: Icons.menu_book,
                                  color: Colors.amber),
                              _FeatureTile(
                                  title: "Affirmations",
                                  subtitle: "Positive mantras",
                                  icon: Icons.speaker,
                                  color: Colors.green),
                              _FeatureTile(
                                  title: "Masterclasses",
                                  subtitle: "Expert guidance",
                                  icon: Icons.school,
                                  color: Colors.purple),
                              _FeatureTile(
                                  title: "Work Rest Hours",
                                  subtitle: "MLC compliance tracking",
                                  icon: Icons.access_time_filled,
                                  color: Colors.indigo),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _FeatureTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 48) / 2,
      child: Material(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            if (title == "Mood Check") {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const MoodCheckerScreen()));
            } else if (title == "Breathing") {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const BreathingScreen()));
            } else if (title == "Work Rest Hours") {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => WeeklyScheduleScreen(
                            userId: FirebaseAuth.instance.currentUser!.uid,
                          )));
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: color,
                  child: Icon(icon, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(subtitle,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
