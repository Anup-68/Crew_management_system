import 'package:flutter/material.dart';
import 'package:patientcarehub/Work_rest/services/attendance_service.dart';

class FaceAttendanceScreen extends StatefulWidget {
  final String userId;
  final String type;

  const FaceAttendanceScreen({
    super.key,
    required this.userId,
    required this.type,
  });

  @override
  State<FaceAttendanceScreen> createState() => _FaceAttendanceScreenState();
}

class _FaceAttendanceScreenState extends State<FaceAttendanceScreen> {
  bool _loading = false;

  Future<void> _handleFaceAttendance() async {
    setState(() => _loading = true);

    final verified = await verifyFace(); // Simulated or ML Kit logic
    if (verified) {
      await markAttendance(widget.userId, 'face', widget.type);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Face attendance marked successfully')),
        );
        Navigator.pop(context);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Face not recognized')),
        );
      }
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Face Attendance')),
      body: Center(
        child: _loading
            ? const CircularProgressIndicator()
            : ElevatedButton.icon(
                icon: const Icon(Icons.face),
                label: const Text('Scan Face'),
                onPressed: _handleFaceAttendance,
              ),
      ),
    );
  }
}

// Dummy face verification logic
Future<bool> verifyFace() async {
  await Future.delayed(const Duration(seconds: 2)); // Simulate face scan delay
  return true; // Simulated match
}
