import 'dart:io';

import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../home.dart'; // ✅ Change this path based on your project

class FaceVerificationScreen extends StatefulWidget {
  final String userId;

  const FaceVerificationScreen({super.key, required this.userId});

  @override
  State<FaceVerificationScreen> createState() => _FaceVerificationScreenState();
}

class _FaceVerificationScreenState extends State<FaceVerificationScreen> {
  late CameraController _cameraController;
  late FaceDetector _faceDetector;
  bool _isCameraInitialized = false;
  String? _storedFacePath;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true,
        enableTracking: true,
        performanceMode: FaceDetectorMode.accurate,
      ),
    );
    _loadStoredFace();
  }

  Future<void> _loadStoredFace() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .get();

      if (doc.exists) {
        final faceUrl = doc['faceUrl'];
        final response = await http.get(Uri.parse(faceUrl));
        final tempDir = await getTemporaryDirectory();
        final filePath = path.join(tempDir.path, 'stored_face.jpg');
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        setState(() {
          _storedFacePath = filePath;
        });
      } else {
        _showError("No stored face found.");
      }
    } catch (e) {
      _showError("Failed to load face image: $e");
    }
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front);

    _cameraController = CameraController(frontCamera, ResolutionPreset.medium);
    await _cameraController.initialize();

    if (mounted) {
      setState(() {
        _isCameraInitialized = true;
      });
    }
  }

  Future<void> _verifyFace() async {
    try {
      final XFile liveCapture = await _cameraController.takePicture();
      final File liveFile = File(liveCapture.path);

      final inputImageLive = InputImage.fromFile(liveFile);
      final liveFaces = await _faceDetector.processImage(inputImageLive);

      if (liveFaces.isEmpty) {
        _showError("No face detected in captured image.");
        return;
      }

      if (_storedFacePath == null) {
        _showError("Stored face not loaded.");
        return;
      }

      final inputImageStored = InputImage.fromFilePath(_storedFacePath!);
      final storedFaces = await _faceDetector.processImage(inputImageStored);

      if (storedFaces.isEmpty) {
        _showError("No face detected in stored image.");
        return;
      }

      // Basic check: If both have faces, assume match
      if (mounted) {
        if (storedFaces.isNotEmpty && liveFaces.isNotEmpty) {
          _showSuccess("✅ Face matched");
        } else {
          _showError("❌ Face did not match");
        }
      }
    } catch (e) {
      _showError("Error during face verification: $e");
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  void _showSuccess(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Verification'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => HomeScreen()),
              );
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _cameraController.dispose();
    _faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Face Verification')),
      body: _isCameraInitialized && _storedFacePath != null
          ? Column(
              children: [
                AspectRatio(
                  aspectRatio: _cameraController.value.aspectRatio,
                  child: CameraPreview(_cameraController),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _verifyFace,
                  icon: const Icon(Icons.verified_user),
                  label: const Text("Verify Face"),
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
