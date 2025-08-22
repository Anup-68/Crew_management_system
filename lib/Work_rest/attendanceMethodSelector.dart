import 'package:flutter/material.dart';
import 'package:patientcarehub/Work_rest/FaceAttendance.dart';
import 'package:patientcarehub/Work_rest/FingerprintAttendance.dart';
import 'package:patientcarehub/Work_rest/PinAttendance.dart';

class AttendanceMethodSelector extends StatefulWidget {
  final String userId;

  const AttendanceMethodSelector({super.key, required this.userId});

  @override
  State<AttendanceMethodSelector> createState() =>
      _AttendanceMethodSelectorState();
}

class _AttendanceMethodSelectorState extends State<AttendanceMethodSelector>
    with TickerProviderStateMixin {
  late TabController _tabController;

  static const String CHECK_IN = 'check-in';
  static const String CHECK_OUT = 'check-out';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  void navigateTo(String method, String type) {
    Widget screen;

    switch (method) {
      case 'face':
        screen = FaceAttendanceScreen(
          userId: widget.userId,
          type: type,
        );
        break;
      case 'fingerprint':
        screen = FingerprintAttendanceScreen(userId: widget.userId, type: type);
        break;
      case 'pin':
        screen = PinAttendanceScreen(userId: widget.userId, type: type);
        break;
      default:
        return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  Widget buildMethodButton(
      String label, IconData icon, String method, String type) {
    return ElevatedButton.icon(
      icon: Icon(icon),
      label: Text(label),
      onPressed: () => navigateTo(method, type),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 50),
        textStyle: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget buildTabContent(String type) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          buildMethodButton('Face Recognition', Icons.face, 'face', type),
          const SizedBox(height: 16),
          buildMethodButton(
              'Fingerprint', Icons.fingerprint, 'fingerprint', type),
          const SizedBox(height: 16),
          buildMethodButton('PIN Entry', Icons.lock, 'pin', type),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Attendance Method'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Check In'),
            Tab(text: 'Check Out'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          buildTabContent(CHECK_IN),
          buildTabContent(CHECK_OUT),
        ],
      ),
    );
  }
}
