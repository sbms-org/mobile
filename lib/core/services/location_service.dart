import 'package:geolocator/geolocator.dart';

class LocationResult {
  final double latitude;
  final double longitude;
  final double? accuracyM;

  const LocationResult({
    required this.latitude,
    required this.longitude,
    this.accuracyM,
  });
}

class LocationService {
  LocationService._();

  static Future<LocationResult?> current({bool highAccuracy = true}) async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(
        accuracy: highAccuracy ? LocationAccuracy.high : LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 20),
      ),
    );
    return LocationResult(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyM: position.accuracy,
    );
  }
}
