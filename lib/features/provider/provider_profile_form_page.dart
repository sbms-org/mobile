import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/location_service.dart';
import '../../main.dart';
import '../../widgets/common.dart';

class ProviderProfileFormPage extends StatefulWidget {
  const ProviderProfileFormPage({super.key});

  @override
  State<ProviderProfileFormPage> createState() =>
      _ProviderProfileFormPageState();
}

class _ProviderProfileFormPageState extends State<ProviderProfileFormPage> {
  final _name = TextEditingController();
  final _bio = TextEditingController();
  final _years = TextEditingController(text: '0');
  final _radiusKm = TextEditingController(text: '5');
  bool _available = true;
  bool _accepting = true;
  bool _loading = true;
  bool _saving = false;
  bool _existing = false;
  double? _lat;
  double? _lng;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final profile = await SbmsApi.myProviderProfile();
      if (!mounted) return;
      if (profile.isNotEmpty) {
        setState(() {
          _existing = true;
          _name.text = profile['display_name']?.toString() ?? '';
          _bio.text = profile['bio']?.toString() ?? '';
          _years.text = profile['years_experience']?.toString() ?? '0';
          final radius = int.tryParse(
            profile['service_radius_m']?.toString() ?? '5000',
          );
          _radiusKm.text = radius == null ? '5' : (radius / 1000).toString();
          _available =
              profile['is_available'] == 1 || profile['is_available'] == true;
          _accepting =
              profile['accepting_bookings'] == 1 ||
              profile['accepting_bookings'] == true;
          _lat = double.tryParse(profile['home_lat']?.toString() ?? '');
          _lng = double.tryParse(profile['home_lng']?.toString() ?? '');
        });
      }
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _years.dispose();
    _radiusKm.dispose();
    super.dispose();
  }

  Future<void> _useLocation() async {
    final location = await LocationService.current(highAccuracy: false);
    if (!mounted) return;
    if (location == null) {
      showAppSnack(context, 'Location permission is needed', error: true);
      return;
    }
    setState(() {
      _lat = location.latitude;
      _lng = location.longitude;
    });
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      showAppSnack(context, 'Display name is required', error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      await SbmsApi.saveProviderProfile({
        'display_name': _name.text.trim(),
        'bio': _bio.text.trim(),
        'years_experience': int.tryParse(_years.text) ?? 0,
        'service_radius_m': ((double.tryParse(_radiusKm.text) ?? 5) * 1000)
            .round(),
        if (_lat != null) 'home_lat': _lat,
        if (_lng != null) 'home_lng': _lng,
        if (_existing) 'is_available': _available,
        if (_existing) 'accepting_bookings': _accepting,
      });
      if (!mounted) return;
      showAppSnack(context, 'Provider profile saved');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _numberField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool decimal = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: decimal
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.number,
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 14,
            ),
            prefixIcon: Icon(icon, size: 18),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 38,
              minHeight: 38,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_existing ? 'Edit provider profile' : 'Provider profile'),
      ),
      body: _loading
          ? const LoadingView()
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Display name',
                    prefixIcon: Icon(Icons.storefront_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _bio,
                  maxLines: 5,
                  maxLength: 1000,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'About your work',
                    alignLabelWithHint: true,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _numberField(
                        label: 'Years of experience',
                        controller: _years,
                        icon: Icons.timeline,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _numberField(
                        label: 'Service radius (km)',
                        controller: _radiusKm,
                        icon: Icons.social_distance,
                        decimal: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                AppCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Home base for nearby search',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _useLocation,
                            icon: Icon(
                              _lat == null
                                  ? Icons.my_location
                                  : Icons.check_circle_outline,
                              size: 17,
                            ),
                            label: Text(_lat == null ? 'Use location' : 'Set'),
                          ),
                        ],
                      ),
                      if (_lat != null)
                        Text(
                          '${_lat!.toStringAsFixed(4)}, ${_lng!.toStringAsFixed(4)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (_existing) ...[
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      children: [
                        SwitchListTile(
                          value: _available,
                          onChanged: (value) =>
                              setState(() => _available = value),
                          title: const Text('Available now'),
                          subtitle: const Text(
                            'Shows an available badge in discovery',
                          ),
                          activeThumbColor: AppColors.primary,
                          contentPadding: EdgeInsets.zero,
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          value: _accepting,
                          onChanged: (value) =>
                              setState(() => _accepting = value),
                          title: const Text('Accepting bookings'),
                          subtitle: const Text(
                            'Turn off to pause new booking requests',
                          ),
                          activeThumbColor: AppColors.primary,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                PrimaryButton(
                  label: _existing ? 'Save changes' : 'Create profile',
                  loading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
    );
  }
}
