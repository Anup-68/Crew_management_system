import 'dart:io';

import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';

class FaceCaptureScreen extends StatefulWidget {
  final String userId;
  final bool isVerification;

  const FaceCaptureScreen({
    super.key,
    required this.userId,
    this.isVerification = false,
  });

  @override
  State<FaceCaptureScreen> createState() => _FaceCaptureScreenState();
}

class _FaceCaptureScreenState extends State<FaceCaptureScreen> {
  late CameraController _controller;
  bool _isCameraInitialized = false;
  late FaceDetector _faceDetector;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _faceDetector =
        FaceDetector(options: FaceDetectorOptions(enableContours: true));
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras
        .firstWhere((cam) => cam.lensDirection == CameraLensDirection.front);

    _controller = CameraController(frontCamera, ResolutionPreset.medium);
    await _controller.initialize();

    if (mounted) {
      setState(() {
        _isCameraInitialized = true;
      });
    }
  }

  Future<void> _captureAndProcess() async {
    try {
      final file = await _controller.takePicture();
      final imageFile = File(file.path);

      final inputImage = InputImage.fromFile(imageFile);
      final faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        _showSnack('No face detected. Try again.');
        return;
      }

      if (widget.isVerification) {
        _verifyFace(imageFile);
      } else {
        await _uploadToSupabaseAndFirestore(imageFile);
        _showSnack('Face registered ✅');
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      _showSnack('❌ Error: $e');
    }
  }

  Future<void> _verifyFace(File capturedImage) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .get();

      final storedFaceUrl = userDoc.data()?['faceUrl'];
      if (storedFaceUrl == null) {
        _showSnack('No registered face found');
        return;
      }

      _showSnack('Face verified successfully ✅');
      Navigator.of(context).pushReplacementNamed('/home');
    } catch (e) {
      _showSnack('Verification failed: $e');
    }
  }

  Future<void> _uploadToSupabaseAndFirestore(File imageFile) async {
    final supabase = Supabase.instance.client;
    final fileBytes = await imageFile.readAsBytes();
    final fileExt = p.extension(imageFile.path);
    final contentType = lookupMimeType(imageFile.path) ?? 'image/jpeg';
    final fileName =
        'faces/${widget.userId}-${DateTime.now().millisecondsSinceEpoch}$fileExt';

    final storageRef = supabase.storage.from('face-images');
    await storageRef.uploadBinary(fileName, fileBytes,
        fileOptions: FileOptions(contentType: contentType));
    final publicUrl = storageRef.getPublicUrl(fileName);

    await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .set({'faceUrl': publicUrl}, SetOptions(merge: true));
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _controller.dispose();
    _faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.isVerification ? 'Verify Face' : 'Register Face'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: _isCameraInitialized
          ? Stack(
              children: [
                Center(
                  child: ClipOval(
                    child: SizedBox(
                      width: 300,
                      height: 300,
                      child: CameraPreview(_controller),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 60,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.camera_alt),
                      label: Text(widget.isVerification
                          ? 'Verify Face'
                          : 'Capture & Register'),
                      onPressed: _captureAndProcess,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black.withOpacity(0.7),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 24),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
