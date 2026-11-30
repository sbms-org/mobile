import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:servicebook/core/services/location_service.dart';
import 'package:servicebook/core/utils/logger.dart';

final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>(
  (ref) {
    return LocationNotifier();
  },
);

class LocationState {
  final Position? position;
  final Placemark? placemark;
  final bool isLoading;
  final String? errorMessage;

  LocationState({
    this.position,
    this.placemark,
    this.isLoading = false,
    this.errorMessage,
  });

  LocationState copyWith({
    Position? position,
    Placemark? placemark,
    bool? isLoading,
    String? errorMessage,
  }) {
    return LocationState(
      position: position ?? this.position,
      placemark: placemark ?? this.placemark,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  String get locationName {
    if (placemark == null) return 'Addis Ababa, Ethiopia'; // Default fallback
    final city = placemark!.locality ?? placemark!.subAdministrativeArea;
    final country = placemark!.country ?? '';

    if (city == null || city.isEmpty || city == country) return country;
    return '$city, $country';
  }

  String get countryCode {
    return placemark?.isoCountryCode?.toUpperCase() ?? 'ET';
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  LocationNotifier() : super(LocationState()) {
    Future.microtask(() => detectLocation());
  }

  Future<void> detectLocation() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final position = await LocationService.getCurrentLocation();
    if (position == null) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to get location.',
      );
      return;
    }

    final placemark = await LocationService.getPlacemarkFromPosition(position);

    state = state.copyWith(
      position: position,
      placemark: placemark,
      isLoading: false,
    );

    AppLogger.d(
      'Detected location: ${state.locationName} (${state.countryCode})',
    );
  }

  void setLocation(String locationName, String countryCode) {
    final placemark = Placemark(
      locality: locationName.split(', ').first,
      country: locationName.split(', ').last,
      isoCountryCode: countryCode,
    );
    state = state.copyWith(
      placemark: placemark,
      isLoading: false,
      errorMessage: null,
    );
  }

  Future<void> setLocationManually(double lat, double lng) async {
    // This can be used when selecting from maps or searches
    state = state.copyWith(isLoading: true);
    final position = Position(
      latitude: lat,
      longitude: lng,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      heading: 0,
      speed: 0,
      speedAccuracy: 0,
      altitudeAccuracy: 0,
      headingAccuracy: 0,
    );
    final placemark = await LocationService.getPlacemarkFromPosition(position);
    state = state.copyWith(
      position: position,
      placemark: placemark,
      isLoading: false,
    );
  }
}
