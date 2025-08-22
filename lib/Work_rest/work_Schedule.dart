import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WorkSession {
  final DateTime checkIn;
  final DateTime checkOut;

  WorkSession({required this.checkIn, required this.checkOut});
}

class WeeklyScheduleScreen extends StatefulWidget {
  final String userId;

  const WeeklyScheduleScreen({super.key, required this.userId});

  @override
  State<WeeklyScheduleScreen> createState() => _WeeklyScheduleScreenState();
}

class _WeeklyScheduleScreenState extends State<WeeklyScheduleScreen> {
  List<WorkSession> workSessions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserAndAttendance();
  }

  Future<void> fetchUserAndAttendance() async {
    try {
      DateTime now = DateTime.now();
      DateTime monday = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: now.weekday - 1));
      DateTime sunday = monday.add(const Duration(days: 7));

      print("Fetching data from: $monday to $sunday");

      final snapshot = await FirebaseFirestore.instance
          .collection('Attendance')
          .where('user_id', isEqualTo: widget.userId)
          .where('timestamp', isGreaterThanOrEqualTo: monday.toIso8601String())
          .where('timestamp', isLessThan: sunday.toIso8601String())
          .orderBy('timestamp')
          .get();

      List<WorkSession> sessions = [];
      DateTime? checkIn;

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final type = data['type'];
        final timestamp = DateTime.parse(data['timestamp']).toLocal();

        print('Found $type at $timestamp');

        if (type == 'check-in') {
          checkIn = timestamp;
        } else if (type == 'check-out' && checkIn != null) {
          sessions.add(WorkSession(checkIn: checkIn, checkOut: timestamp));
          print('Session added: IN ${checkIn} - OUT ${timestamp}');
          checkIn = null;
        }
      }

      setState(() {
        workSessions = sessions;
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching attendance: $e");
    }
  }

  bool isHalfHourWorked(DateTime dateTime) {
    for (var session in workSessions) {
      if (dateTime.isAfter(session.checkIn) &&
          dateTime.isBefore(session.checkOut)) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    DateTime startOfWeek =
        DateTime.now().subtract(Duration(days: DateTime.now().weekday - 1));
    startOfWeek =
        DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);

    return Scaffold(
      appBar: AppBar(title: const Text("Weekly Work Schedule")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.builder(
                    itemCount: 7,
                    itemBuilder: (context, dayIndex) {
                      DateTime currentDay =
                          startOfWeek.add(Duration(days: dayIndex));
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              DateFormat('EEEE, MMM dd').format(currentDay),
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                          SizedBox(
                            height: 60,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: 48,
                              itemBuilder: (context, index) {
                                DateTime halfHour = currentDay
                                    .add(Duration(minutes: 30 * index));
                                bool worked = isHalfHourWorked(halfHour);
                                print(
                                    "Block: ${halfHour.toIso8601String()} | Worked: $worked");

                                return Container(
                                  width: 20,
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 1),
                                  decoration: BoxDecoration(
                                    color: worked ? Colors.blue : Colors.white,
                                    border:
                                        Border.all(color: Colors.grey.shade300),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
