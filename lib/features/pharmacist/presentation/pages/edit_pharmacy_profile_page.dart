import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/providers/pharmacist_provider.dart';
import 'package:servicebook/core/providers/pharmacy_provider.dart';
import 'package:servicebook/core/providers/profile_provider.dart';
import 'package:servicebook/core/utils/logger.dart';
import 'package:servicebook/widgets/shared/app_toast.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/services/location_service.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/pharmacist_page_header.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class EditPharmacyProfilePage extends ConsumerStatefulWidget {
  const EditPharmacyProfilePage({super.key});

  @override
  ConsumerState<EditPharmacyProfilePage> createState() =>
      _EditPharmacyProfilePageState();
}

class _EditPharmacyProfilePageState extends ConsumerState<EditPharmacyProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _storeNameController;
  late TextEditingController _storeDescriptionController;
  late TextEditingController _businessAddressController;
  late TextEditingController _businessPhoneController;
  late TextEditingController _storeSlugController;

  double? _latitude;
  double? _longitude;
  bool _isInit = false;

  List<Map<String, dynamic>> _addressSuggestions = [];
  Timer? _debounce;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final profile = ref.watch(pharmacistProvider).pharmacyProfile;
      _storeNameController = TextEditingController(
        text: profile?.storeName ?? '',
      );
      _storeDescriptionController = TextEditingController(
        text: profile?.storeDescription ?? '',
      );
      _businessAddressController = TextEditingController(
        text: profile?.businessAddress ?? '',
      );
      _businessPhoneController = TextEditingController(
        text: profile?.businessPhone ?? '',
      );
      _storeSlugController = TextEditingController(
        text: profile?.storeSlug ?? '',
      );
      _latitude = profile?.latitude;
      _longitude = profile?.longitude;
      _isInit = true;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _storeNameController.dispose();
    _storeDescriptionController.dispose();
    _businessAddressController.dispose();
    _businessPhoneController.dispose();
    _storeSlugController.dispose();
    super.dispose();
  }

  void _onAddressChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (value.length > 2) {
        final suggestions = await LocationService.getAddressSuggestions(value);
        setState(() {
          _addressSuggestions = suggestions;
        });
      } else {
        setState(() {
          _addressSuggestions = [];
        });
      }
    });
  }

  Future<void> _pickLocation(L10n l10n) async {
    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (context) => LocationPickerPage(
          initialLocation: _latitude != null && _longitude != null
              ? LatLng(_latitude!, _longitude!)
              : null,
          title: l10n.pickLocation,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _latitude = result.latitude;
        _longitude = result.longitude;
      });

      try {
        final placemarks = await LocationService.getPlacemarkFromPosition(
          Position(
            latitude: result.latitude,
            longitude: result.longitude,
            timestamp: DateTime.now(),
            accuracy: 0,
            altitude: 0,
            heading: 0,
            speed: 0,
            speedAccuracy: 0,
            altitudeAccuracy: 0,
            headingAccuracy: 0,
          ),
        );
        if (placemarks != null) {
          final p = placemarks;
          final address = '${p.street}, ${p.locality}, ${p.country}';
          _businessAddressController.text = address;
        }
      } catch (e) {
        AppLogger.e('Error reverse geocoding: $e');
      }
    }
  }

  Future<void> _updateProfile(L10n l10n) async {
    if (!_formKey.currentState!.validate()) return;

    final updates = {
      'store_name': _storeNameController.text.trim(),
      'store_description': _storeDescriptionController.text.trim(),
      'business_address': _businessAddressController.text.trim(),
      'business_phone': _businessPhoneController.text.trim(),
      'store_slug': _storeSlugController.text.trim(),
      'latitude': _latitude,
      'longitude': _longitude,
    };

    await ref.read(pharmacistProvider.notifier).updateProfile(updates);

    if (mounted) {
      final error = ref.read(pharmacistProvider).error;
      if (error == null) {
        AppToast.success(context, 'Profile updated successfully');
        ref.read(profileProvider.notifier).fetchProfile();
        Navigator.pop(context);
      } else {
        AppToast.error(context, 'Update failed: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pharmacistProvider);
    final l10n = L10n.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          PharmacistPageHeader(
            title: l10n.serviceProviderProfile,
            showBackButton: true,
          ),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(l10n),
                          const SizedBox(height: 32),
                          _buildSectionTitle(l10n.serviceProviderProfile),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _storeNameController,
                            label: l10n.serviceProviderName,
                            icon: Iconsax.shop,
                            validator: (v) => v!.isEmpty ? 'Enter name' : null,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _storeSlugController,
                            label: 'Store URL Slug',
                            icon: Iconsax.link,
                            validator: (v) => v!.isEmpty ? 'Enter slug' : null,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _businessPhoneController,
                            label: 'Business Phone',
                            icon: Iconsax.call,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _storeDescriptionController,
                            label: l10n.description,
                            icon: Iconsax.document_text,
                            maxLines: 3,
                          ),
                          const SizedBox(height: 32),
                          _buildSectionTitle('Location Settings'),
                          const SizedBox(height: 16),

                          // Address with Suggestions
                          Stack(
                            children: [
                              _buildTextField(
                                controller: _businessAddressController,
                                label: 'Business Address Search',
                                icon: Iconsax.location,
                                onChanged: _onAddressChanged,
                              ),
                              if (_addressSuggestions.isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(top: 60),
                                  constraints: const BoxConstraints(maxHeight: 200),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: _addressSuggestions.length,
                                    itemBuilder: (context, index) {
                                      final s = _addressSuggestions[index];
                                      return ListTile(
                                        title: Text(
                                          s['address'],
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                        onTap: () {
                                          setState(() {
                                            _businessAddressController.text =
                                                s['address'];
                                            _latitude = s['lat'];
                                            _longitude = s['lng'];
                                            _addressSuggestions = [];
                                          });
                                        },
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),

                          const SizedBox(height: 16),
                          _buildLocationPickerTrigger(l10n),
                          const SizedBox(height: 48),
                          ElevatedButton(
                            onPressed: () => _updateProfile(l10n),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              l10n.saveChanges,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(L10n l10n) {
    final profile = ref.watch(pharmacistProvider).pharmacyProfile;
    return Row(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.cardBorder),
            image: profile?.storeLogo != null
                ? DecorationImage(
                    image: NetworkImage(profile!.storeLogo!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: profile?.storeLogo == null
              ? const Icon(Iconsax.hospital, color: AppColors.primary, size: 32)
              : null,
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile?.storeName ?? l10n.serviceProviderProfile,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Manage your pharmacy information',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      maxLines: maxLines,
      style: GoogleFonts.poppins(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        filled: true,
        fillColor: AppColors.surface,
      ),
    );
  }

  Widget _buildLocationPickerTrigger(L10n l10n) {
    return InkWell(
      onTap: () => _pickLocation(l10n),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: (_latitude != null && _longitude != null)
                ? Colors.green
                : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Icon(
              (_latitude != null && _longitude != null)
                  ? Iconsax.location_tick
                  : Iconsax.map,
              color: (_latitude != null && _longitude != null)
                  ? Colors.green
                  : AppColors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.setCoordinates,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (_latitude != null && _longitude != null)
                    Text(
                      'Lat: ${_latitude!.toStringAsFixed(4)}, Lng: ${_longitude!.toStringAsFixed(4)}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    )
                  else
                    Text(
                      l10n.tapToOpenMap,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class LocationPickerPage extends ConsumerStatefulWidget {
  final LatLng? initialLocation;
  final String title;
  const LocationPickerPage({super.key, this.initialLocation, required this.title});

  @override
  ConsumerState<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends ConsumerState<LocationPickerPage> {
  LatLng? _pickedLocation;
  late MapController _mapController;

  @override
  void initState() {
    super.initState();
    _pickedLocation = widget.initialLocation ?? const LatLng(9.03, 38.74);
    _mapController = MapController();
  }

  @override
  Widget build(BuildContext context) {
    final pharmaciesAsync = ref.watch(nearbyPharmaciesProvider);

    return Scaffold(
      body: Column(
        children: [
          PharmacistPageHeader(
            title: widget.title,
            showBackButton: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.check, color: Colors.white),
                onPressed: () => Navigator.pop(context, _pickedLocation),
              ),
            ],
          ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _pickedLocation!,
                    initialZoom: 15,
                    onTap: (tapPosition, point) =>
                        setState(() => _pickedLocation = point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://api.maptiler.com/maps/streets/{z}/{x}/{y}.png?key=OXGDnCyEJ8tiuGk90AKp",
                      userAgentPackageName: 'com.blackginger.servicebook',
                    ),
                    pharmaciesAsync.when(
                      data: (pharmacies) => MarkerLayer(
                        markers: pharmacies.map((p) {
                          return Marker(
                            point: LatLng(
                              (p['latitude'] as num).toDouble(),
                              (p['longitude'] as num).toDouble(),
                            ),
                            width: 30,
                            height: 30,
                            child: Icon(
                              Iconsax.hospital,
                              color: Colors.grey.withOpacity(0.5),
                              size: 20,
                            ),
                          );
                        }).toList(),
                      ),
                      loading: () => const MarkerLayer(markers: []),
                      error: (_, __) => const MarkerLayer(markers: []),
                    ),
                    if (_pickedLocation != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _pickedLocation!,
                            width: 50,
                            height: 50,
                            child: const Icon(
                              Icons.location_on,
                              color: AppColors.primary,
                              size: 40,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                Positioned(
                  bottom: 40,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 10),
                      ],
                    ),
                    child: const Text(
                      'Tap on the map to set your pharmacy location correctly.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
