import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:patientcarehub/home.dart'; // Update with your actual HomeScreen path

class FingerprintVerificationScreen extends StatefulWidget {
  const FingerprintVerificationScreen({super.key});

  @override
  State<FingerprintVerificationScreen> createState() =>
      _FingerprintVerificationScreenState();
}

class _FingerprintVerificationScreenState
    extends State<FingerprintVerificationScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  String _message = 'Waiting for fingerprint...';

  @override
  void initState() {
    super.initState();
    _authenticate();
  }

  Future<void> _authenticate() async {
    try {
      final canCheck =
          await auth.canCheckBiometrics || await auth.isDeviceSupported();

      if (!canCheck) {
        _showSnack('Biometric not supported on this device');
        return;
      }

      final didAuthenticate = await auth.authenticate(
        localizedReason: 'Authenticate using fingerprint',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (didAuthenticate) {
        _showSnack('Authentication successful ✅');

        // Delay briefly before navigating
        await Future.delayed(const Duration(milliseconds: 500));

        // Navigate to home screen
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        _showSnack('Authentication failed ❌');
      }
    } on PlatformException catch (e) {
      _showSnack('Error: ${e.message}');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fingerprint Verification')),
      body: Center(child: Text(_message)),
    );
  }
}
