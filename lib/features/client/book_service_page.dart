import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

import '../../core/api/sbms_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/draft_store.dart';
import '../../core/services/location_service.dart';
import '../../core/utils/catalog_text.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../widgets/common.dart';
import '../../widgets/sbms_map.dart';

class BookServicePage extends StatefulWidget {
  final Map<String, dynamic> provider;
  final Map<String, dynamic> service;

  const BookServicePage({
    super.key,
    required this.provider,
    required this.service,
  });

  @override
  State<BookServicePage> createState() => _BookServicePageState();
}

class _BookServicePageState extends State<BookServicePage> {
  late DateTime _date;
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  String _mode = 'provider_comes';
  final _address = TextEditingController();
  final _note = TextEditingController();
  double? _lat;
  double? _lng;
  bool _loading = false;
  bool _locating = false;
  Map<String, dynamic> _detail = const {};

  String get _draftKey => 'booking_${widget.service['id']}';

  @override
  void initState() {
    super.initState();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _date = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
    _openDraft();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    try {
      final detail = await SbmsApi.serviceDetail(widget.service['id'].toString());
      if (mounted) setState(() => _detail = detail);
    } catch (_) {
      // The list projection is enough to book; detail only adds modes.
    }
  }

  Future<void> _openDraft() async {
    final draft = await DraftStore.load(_draftKey);
    if (draft == null || !mounted) return;
    setState(() {
      _mode = draft['mode']?.toString() ?? _mode;
      _address.text = draft['address']?.toString() ?? '';
      _note.text = draft['note']?.toString() ?? '';
      final rawDate = draft['date']?.toString();
      final parsed = rawDate == null ? null : DateTime.tryParse(rawDate);
      if (parsed != null) _date = parsed;
      final minutes = int.tryParse(draft['time_minutes']?.toString() ?? '');
      if (minutes != null) {
        _time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
      }
      _lat = double.tryParse(draft['lat']?.toString() ?? '');
      _lng = double.tryParse(draft['lng']?.toString() ?? '');
    });
  }

  Future<void> _saveDraft() async {
    await DraftStore.save(_draftKey, {
      'mode': _mode,
      'address': _address.text,
      'note': _note.text,
      'date': _date.toIso8601String(),
      'time_minutes': _time.hour * 60 + _time.minute,
      if (_lat != null) 'lat': _lat,
      if (_lng != null) 'lng': _lng,
    });
  }

  @override
  void dispose() {
    _address.dispose();
    _note.dispose();
    super.dispose();
  }

  List<String> get _modes {
    final raw = _detail['modes_allowed']?.toString() ?? '';
    final parsed = raw
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
    if (parsed.isNotEmpty) return parsed;
    return const ['provider_comes', 'client_goes', 'third_location'];
  }

  bool get _needsLocation =>
      _mode == 'provider_comes' || _mode == 'home_visit';

  LatLng? get _providerPoint {
    final lat = double.tryParse(widget.provider['home_lat']?.toString() ?? '');
    final lng = double.tryParse(widget.provider['home_lng']?.toString() ?? '');
    if (lat == null || lng == null) return null;
    return LatLng(lat, lng);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: now,
      lastDate: now.add(const Duration(days: 120)),
      helpText: 'Booking date',
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      helpText: 'Start time',
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _useLocation() async {
    setState(() => _locating = true);
    final location = await LocationService.current();
    if (!mounted) return;
    setState(() => _locating = false);
    if (location == null) {
      showAppSnack(context, 'Location permission is needed', error: true);
      return;
    }
    setState(() {
      _lat = location.latitude;
      _lng = location.longitude;
    });
  }

  Future<void> _submit() async {
    if (_needsLocation && _lat == null && _address.text.trim().isEmpty) {
      showAppSnack(context, 'Add your address or share your location',
          error: true);
      return;
    }
    final startsAt = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );
    if (startsAt.isBefore(DateTime.now())) {
      showAppSnack(context, 'Choose a time in the future', error: true);
      return;
    }
    await _saveDraft();
    setState(() => _loading = true);
    try {
      await SbmsApi.createBooking({
        'service_id': widget.service['id'],
        'starts_at': startsAt.toUtc().toIso8601String(),
        'mode': _mode,
        if (_lat != null) 'lat': _lat,
        if (_lng != null) 'lng': _lng,
        if (_address.text.trim().isNotEmpty)
          'address_text': _address.text.trim(),
        if (_note.text.trim().isNotEmpty) 'note': _note.text.trim(),
      });
      await DraftStore.clear(_draftKey);
      if (!mounted) return;
      showAppSnack(context, 'Booking requested. The provider will respond.');
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      showActionError(context, error);
      showAppSnack(
        context,
        'Your details are saved as a draft on this device.',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final providerName =
        widget.provider['display_name']?.toString() ?? 'Provider';
    final price = int.tryParse(service['base_price_minor']?.toString() ?? '');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book service'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizedField(context, service, fallback: 'Service'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'with $providerName',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      price == null
                          ? 'Price on request'
                          : money(price,
                              currency:
                                  service['currency']?.toString() ?? 'ETB'),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    if (service['duration_min'] != null) ...[
                      const SizedBox(width: 14),
                      Text(
                        '${service['duration_min']} min',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeading('When'),
          Row(
            children: [
              Expanded(
                child: AppCard(
                  onTap: _pickDate,
                  child: Row(
                    children: [
                      const Icon(Icons.event_outlined,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Date',
                                style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary)),
                            Text(
                              DateFormat('EEE, d MMM').format(_date),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppCard(
                  onTap: _pickTime,
                  child: Row(
                    children: [
                      const Icon(Icons.schedule,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Start time',
                                style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary)),
                            Text(
                              _time.format(context),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const SectionHeading('Meeting mode'),
          DropdownButtonFormField<String>(
            initialValue: _modes.contains(_mode) ? _mode : _modes.first,
            items: [
              for (final mode in _modes)
                DropdownMenuItem(
                  value: mode,
                  child: Text(_modeLabel(mode)),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _mode = value);
            },
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.handshake_outlined),
            ),
          ),
          if (_needsLocation) ...[
            const SizedBox(height: 16),
            const SectionHeading('Where'),
            TextField(
              controller: _address,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Address or landmark',
                prefixIcon: Icon(Icons.location_on_outlined),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _locating ? null : _useLocation,
              icon: _locating
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(_lat == null
                      ? Icons.my_location
                      : Icons.check_circle_outline),
              label: Text(
                _lat == null ? 'Use my current location' : 'Location attached',
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SbmsMap(
              height: 220,
              zoom: 14,
              pick: _lat != null && _lng != null
                  ? LatLng(_lat!, _lng!)
                  : null,
              center: _lat != null && _lng != null
                  ? LatLng(_lat!, _lng!)
                  : _providerPoint,
              onPick: (point) => setState(() {
                _lat = point.latitude;
                _lng = point.longitude;
              }),
              emptyMessage:
                  'Tap the map to pin where the service should happen.',
            ),
            const SizedBox(height: 6),
            const Text(
              'Tap the map or use your location to pin the exact place.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 16),
          const SectionHeading('Notes'),
          TextField(
            controller: _note,
            maxLines: 3,
            maxLength: 500,
            decoration: const InputDecoration(
              hintText: 'Anything the provider should know?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your details are saved as a draft on this device if the request fails.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Request booking',
            loading: _loading,
            onPressed: _submit,
          ),
          const SizedBox(height: 8),
          const Text(
            'Payments are settled directly between client and provider in this release.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  String _modeLabel(String mode) {
    switch (mode) {
      case 'client_goes':
        return 'I go to the provider';
      case 'third_location':
        return 'Meet at a third location';
      case 'in_person':
        return 'In person';
      case 'home_visit':
        return 'Home visit';
      case 'provider_comes':
      default:
        return 'Provider comes to me';
    }
  }
}
