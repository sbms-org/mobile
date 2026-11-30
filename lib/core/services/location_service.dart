import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:servicebook/core/utils/logger.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LocationService {
  static Future<Position?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      // Test if location services are enabled.
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        AppLogger.e('Location services are disabled.');
        return null;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          AppLogger.e('Location permissions are denied');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        AppLogger.e('Location permissions are permanently denied.');
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      AppLogger.e('Error in getCurrentLocation: $e');
      return null;
    }
  }

  static Future<Placemark?> getPlacemarkFromPosition(Position position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        return placemarks.first;
      }
    } catch (e) {
      AppLogger.e('Error getting placemark: $e');
    }
    return null;
  }

  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  static Future<List<Location>> getCoordinatesFromAddress(
    String address,
  ) async {
    try {
      return await locationFromAddress(address);
    } catch (e) {
      AppLogger.e('Error geocoding address: $e');
      return [];
    }
  }

  // static const String _mapTilerKey = 'OXGDnCyEJ8tiuGk90AKp';
  static const String _mapTilerKey = '';

  static Future<List<Map<String, dynamic>>> getAddressSuggestions(
    String query,
  ) async {
    if (query.length < 3) return [];

    try {
      final encodedQuery = Uri.encodeComponent(query);
      final url =
          'https://api.maptiler.com/geocoding/$encodedQuery.json?key=$_mapTilerKey&language=en&limit=5';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> features = data['features'] ?? [];

        return features
            .map(
              (f) => {
                'address': f['place_name'] as String,
                'lat': (f['center'] as List)[1] as double,
                'lng': (f['center'] as List)[0] as double,
              },
            )
            .toList();
      }
    } catch (e) {
      AppLogger.e('Error fetching address suggestions: $e');
    }
    return [];
  }
}
