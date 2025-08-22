import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:patientcarehub/Work_rest/services/attendance_service.dart';

class FingerprintAttendanceScreen extends StatelessWidget {
  final String userId;
  final String type;

  const FingerprintAttendanceScreen(
      {super.key, required this.userId, required this.type});

  Future<void> _authenticate(BuildContext context) async {
    final auth = LocalAuthentication();
    final isAvailable = await auth.canCheckBiometrics;

    if (isAvailable) {
      final didAuthenticate = await auth.authenticate(
        localizedReason: 'Please authenticate to mark attendance',
        options: const AuthenticationOptions(biometricOnly: true),
      );

      if (didAuthenticate) {
        await markAttendance(userId, 'fingerprint', type);
        if (context.mounted) Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fingerprint not recognized')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Biometric not available')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fingerprint Attendance')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => _authenticate(context),
          child: const Text('Scan Fingerprint'),
        ),
      ),
    );
  }
}
