import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

Future<void> markAttendance(String userId, String method, String type) async {
  final timestamp = DateTime.now().toIso8601String();
  String locationName = 'Unknown location';

  try {
    // Check & request location permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        throw Exception("Location permission not granted");
      }
    }

    // Get current location
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // Convert to readable place name
    List<Placemark> placemarks =
        await placemarkFromCoordinates(position.latitude, position.longitude);

    if (placemarks.isNotEmpty) {
      final place = placemarks.first;
      locationName =
          "${place.locality}, ${place.administrativeArea}, ${place.country}";
    }
  } catch (e) {
    print("Location error: $e");
  }

  // Store data in Firestore
  await FirebaseFirestore.instance.collection('Attendance').add({
    'user_id': userId,
    'method': method,
    'timestamp': timestamp,
    'type': type,
    'location': locationName,
  });
}
