// screens/pin_attendance_screen.dart
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:patientcarehub/Work_rest/services/attendance_service.dart';

class PinAttendanceScreen extends StatelessWidget {
  final String type;
  final String userId;

  const PinAttendanceScreen({
    super.key,
    required this.userId,
    required this.type,
  });

  /// Hashes the PIN using SHA-256
  String hashPin(String pin) {
    return sha256.convert(utf8.encode(pin)).toString();
  }

  /// Fetch the hashed PIN from Firestore and compare
  Future<void> verifyPinAndMarkAttendance(
      BuildContext context, String enteredPin) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      final storedHash = userDoc.data()?['password'];

      if (storedHash == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PIN not set for this user.')),
        );
        return;
      }

      if (storedHash == hashPin(enteredPin)) {
        await markAttendance(userId, 'pin', type);
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid PIN')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('PIN Attendance')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Enter your attendance PIN'),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'PIN'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final enteredPin = controller.text.trim();
                verifyPinAndMarkAttendance(context, enteredPin);
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
