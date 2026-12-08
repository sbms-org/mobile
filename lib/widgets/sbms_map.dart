import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/api/sbms_api.dart';
import '../core/constants/app_colors.dart';

/// Addis Ababa (Bole) — used when no coordinates are known yet.
const LatLng kDefaultMapCenter = LatLng(9.0192, 38.7525);

/// Public MapTiler configuration served by `GET /api/v1/config/maps`.
class SbmsMapConfig {
  final bool configured;
  final String? tilesUrl;
  final String attribution;

  const SbmsMapConfig({
    required this.configured,
    required this.tilesUrl,
    required this.attribution,
  });

  static SbmsMapConfig? _cached;

  static Future<SbmsMapConfig> load() async {
    final cached = _cached;
    if (cached != null) return cached;
    final data = await SbmsApi.mapConfig();
    final config = SbmsMapConfig(
      configured: data['configured'] == true,
      tilesUrl: data['tiles_url']?.toString(),
      attribution: data['attribution']?.toString() ??
          '© MapTiler © OpenStreetMap contributors',
    );
    _cached = config;
    return config;
  }
}

/// A provider (or any place) rendered as a pin on the map.
class SbmsMapMarker {
  final String id;
  final String label;
  final LatLng point;
  final Map<String, dynamic> data;

  const SbmsMapMarker({
    required this.id,
    required this.label,
    required this.point,
    this.data = const {},
  });

  /// Reads a marker from an API provider row, returning null when the row has
  /// no usable coordinates.
  static SbmsMapMarker? fromProvider(Map<String, dynamic> provider) {
    final lat = double.tryParse(provider['home_lat']?.toString() ?? '');
    final lng = double.tryParse(provider['home_lng']?.toString() ?? '');
    if (lat == null || lng == null) return null;
    return SbmsMapMarker(
      id: provider['id']?.toString() ?? '$lat,$lng',
      label: provider['display_name']?.toString() ?? 'Provider',
      point: LatLng(lat, lng),
      data: provider,
    );
  }
}

/// MapTiler-backed map shared by discovery and the booking location picker.
///
/// Pass [onPick] to let the user tap the map to choose a location; the chosen
/// pin is rendered at [pick].
class SbmsMap extends StatefulWidget {
  final List<SbmsMapMarker> markers;
  final LatLng? center;
  final LatLng? pick;
  final double zoom;
  final double height;
  final ValueChanged<SbmsMapMarker>? onMarkerTap;
  final ValueChanged<LatLng>? onPick;
  final String emptyMessage;

  const SbmsMap({
    super.key,
    this.markers = const [],
    this.center,
    this.pick,
    this.zoom = 12,
    this.height = 220,
    this.onMarkerTap,
    this.onPick,
    this.emptyMessage =
        'Map available once the provider sets a service location.',
  });

  @override
  State<SbmsMap> createState() => _SbmsMapState();
}

class _SbmsMapState extends State<SbmsMap> {
  final MapController _mapController = MapController();
  SbmsMapConfig? _config;
  String? _error;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant SbmsMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final center = widget.center;
    if (_ready && center != null && oldWidget.center != center) {
      _mapController.move(center, widget.zoom);
    }
  }

  Future<void> _load() async {
    try {
      final config = await SbmsMapConfig.load();
      if (mounted) setState(() => _config = config);
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Map configuration unavailable');
      }
    }
  }

  LatLng get _center =>
      widget.center ?? (widget.markers.isNotEmpty ? widget.markers.first.point : kDefaultMapCenter);

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return _Placeholder(
        height: widget.height,
        message: _error!,
        icon: Icons.map_outlined,
      );
    }

    final config = _config;
    if (config == null) {
      return _Placeholder(
        height: widget.height,
        message: 'Loading map…',
        loading: true,
      );
    }

    if (!config.configured || config.tilesUrl == null) {
      return _Placeholder(
        height: widget.height,
        message: widget.emptyMessage,
        icon: Icons.map_outlined,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _center,
            initialZoom: widget.zoom,
            onMapReady: () => _ready = true,
            onTap: widget.onPick == null
                ? null
                : (tapPosition, point) => widget.onPick!(point),
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: config.tilesUrl,
              userAgentPackageName: 'com.servicebook.sbms',
              maxZoom: 20,
            ),
            if (widget.markers.isNotEmpty)
              MarkerLayer(
                markers: [
                  for (final marker in widget.markers)
                    Marker(
                      point: marker.point,
                      width: 42,
                      height: 42,
                      child: GestureDetector(
                        onTap: widget.onMarkerTap == null
                            ? null
                            : () => widget.onMarkerTap!(marker),
                        child: const Icon(
                          Icons.location_on,
                          color: AppColors.primary,
                          size: 38,
                          shadows: [
                            Shadow(color: Colors.black45, blurRadius: 4),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            if (widget.pick != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: widget.pick!,
                    width: 46,
                    height: 46,
                    alignment: Alignment.topCenter,
                    child: const Icon(
                      Icons.place,
                      color: AppColors.success,
                      size: 42,
                      shadows: [Shadow(color: Colors.black45, blurRadius: 4)],
                    ),
                  ),
                ],
              ),
            SimpleAttributionLayer(
              builder: (context) => Text(
                config.attribution,
                style: const TextStyle(fontSize: 9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final double height;
  final String message;
  final IconData? icon;
  final bool loading;

  const _Placeholder({
    required this.height,
    required this.message,
    this.icon,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (loading)
            const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (icon != null)
            Icon(icon, color: AppColors.textSecondary),
          if (loading || icon != null) const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
