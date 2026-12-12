import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../core/api/sbms_api.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/location_service.dart';
import '../../core/utils/catalog_text.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../widgets/common.dart';
import '../../widgets/sbms_map.dart';
import '../profile/notifications_page.dart';
import 'provider_profile_page.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  List<Map<String, dynamic>> _providers = const [];
  List<Map<String, dynamic>> _posts = const [];
  List<Map<String, dynamic>> _categories = const [];
  String? _categoryId;
  String _search = '';
  bool _showPosts = false;
  bool _loading = true;
  bool _locating = false;
  String? _error;
  double? _lat;
  double? _lng;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        SbmsApi.categories(),
        SbmsApi.searchProviders(
          categoryId: _categoryId,
          lat: _lat,
          lng: _lng,
          radiusKm: _lat != null ? 20 : null,
        ),
        SbmsApi.workPosts(categoryId: _categoryId),
      ]);
      if (!mounted) return;
      setState(() {
        _categories = results[0];
        _providers = results[1];
        _posts = results[2];
      });
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleNearMe() async {
    if (_lat != null) {
      setState(() {
        _lat = null;
        _lng = null;
      });
      _load();
      return;
    }
    setState(() => _locating = true);
    final location = await LocationService.current(highAccuracy: false);
    if (!mounted) return;
    setState(() => _locating = false);
    if (location == null) {
      showAppSnack(context, 'Location permission is needed to search nearby',
          error: true);
      return;
    }
    setState(() {
      _lat = location.latitude;
      _lng = location.longitude;
    });
    _load();
  }

  List<Map<String, dynamic>> get _filteredProviders {
    if (_search.isEmpty) return _providers;
    final query = _search.toLowerCase();
    return _providers.where((provider) {
      final name = provider['display_name']?.toString().toLowerCase() ?? '';
      final bio = provider['bio']?.toString().toLowerCase() ?? '';
      return name.contains(query) || bio.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final user = auth.user!;
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi ${user.firstName}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.background,
              ),
            ),
            const Text(
              'What service do you need today?',
              style: TextStyle(
                fontSize: 12.5,
                color: AppColors.background,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationsPage()),
            ),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            TextField(
              onChanged: (value) => setState(() => _search = value.trim()),
              decoration: InputDecoration(
                hintText: 'Search providers',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () => setState(() => _search = ''),
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Providers'),
                        icon: Icon(Icons.verified_user_outlined, size: 16),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Work posts'),
                        icon: Icon(Icons.photo_library_outlined, size: 16),
                      ),
                    ],
                    selected: {_showPosts},
                    onSelectionChanged: (value) =>
                        setState(() => _showPosts = value.first),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Near me',
                  onPressed: _locating ? null : _toggleNearMe,
                  icon: _locating
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          _lat == null
                              ? Icons.my_location
                              : Icons.location_on,
                        ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _CategoryChip(
                    label: 'All',
                    selected: _categoryId == null,
                    onTap: () {
                      setState(() => _categoryId = null);
                      _load();
                    },
                  ),
                  for (final category in _categories)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _CategoryChip(
                        label: localizedField(context, category,
                            fallback: 'Category'),
                        selected: _categoryId == category['id'],
                        onTap: () {
                          setState(() => _categoryId = category['id']?.toString());
                          _load();
                        },
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: LoadingView(label: 'Finding verified providers'),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: ErrorView(message: _error!, onRetry: _load),
              )
            else if (_showPosts)
              _buildPosts()
            else
              _buildProviders(),
          ],
        ),
      ),
    );
  }

  List<SbmsMapMarker> _markers(List<Map<String, dynamic>> providers) =>
      providers
          .map(SbmsMapMarker.fromProvider)
          .whereType<SbmsMapMarker>()
          .toList();

  Widget _buildProviders() {
    final providers = _filteredProviders;
    if (providers.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        title: 'No providers found',
        message: _lat == null
            ? 'Try another category or clear the search.'
            : 'No providers within 20 km. Turn off Near me to widen the search.',
        actionLabel: _categoryId != null || _lat != null ? 'Reset filters' : null,
        onAction: () {
          setState(() {
            _categoryId = null;
            _lat = null;
            _lng = null;
            _search = '';
          });
          _load();
        },
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_markers(providers).isNotEmpty) ...[
          SbmsMap(
            markers: _markers(providers),
            center: _lat != null && _lng != null ? LatLng(_lat!, _lng!) : null,
            height: 240,
            onMarkerTap: (marker) => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ProviderProfilePage(
                  providerId: marker.id,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        SectionHeading(
          '${providers.length} verified provider${providers.length == 1 ? '' : 's'}',
        ),
        for (final provider in providers)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ProviderCard(
              provider: provider,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ProviderProfilePage(
                    providerId: provider['id'].toString(),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPosts() {
    if (_posts.isEmpty) {
      return const EmptyState(
        icon: Icons.photo_library_outlined,
        title: 'No work posts yet',
        message: 'Verified providers share completed jobs here.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading('Recent work'),
        for (final post in _posts)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PostCard(post: post),
          ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textSecondary,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.cardBorder,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}

class _ProviderCard extends StatelessWidget {
  final Map<String, dynamic> provider;
  final VoidCallback onTap;

  const _ProviderCard({required this.provider, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final name = provider['display_name']?.toString() ?? 'Provider';
    final rating = double.tryParse(provider['avg_rating']?.toString() ?? '') ?? 0;
    final verified = (int.tryParse(
              provider['verification_level']?.toString() ?? '0',
            ) ??
            0) >
        0;
    final distance = provider['distance_km'];
    final available = provider['is_available'] == 1 ||
        provider['is_available'] == true;

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          AvatarCircle(name: name, size: 54),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (verified) ...[
                      const SizedBox(width: 5),
                      const Icon(Icons.verified,
                          size: 16, color: AppColors.primary),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        size: 16, color: Color(0xFFF0A202)),
                    const SizedBox(width: 3),
                    Text(
                      rating > 0 ? rating.toStringAsFixed(1) : 'New',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (distance != null) ...[
                      const SizedBox(width: 10),
                      const Icon(Icons.near_me_outlined,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 3),
                      Text(
                        '${double.tryParse(distance.toString())?.toStringAsFixed(1) ?? distance} km',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      height: 7,
                      width: 7,
                      decoration: BoxDecoration(
                        color:
                            available ? AppColors.success : AppColors.textSecondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      available ? 'Available now' : 'Unavailable',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final Map<String, dynamic> post;
  const _PostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    final provider = post['provider'] is Map
        ? Map<String, dynamic>.from(post['provider'] as Map)
        : const <String, dynamic>{};
    final name = provider['display_name']?.toString() ??
        post['provider_display_name']?.toString() ??
        'Provider';
    final caption = post['caption']?.toString() ??
        post['title_en']?.toString() ??
        'Completed work';
    final counts = post['counts'] is Map
        ? Map<String, dynamic>.from(post['counts'] as Map)
        : const <String, dynamic>{};
    final isVerifiedJob = post['type'] == 'verified_job';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AvatarCircle(name: name, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      relativeLabel(post['created_at']),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (isVerifiedJob)
                const StatusPill(
                  label: 'Verified job',
                  color: AppColors.primary,
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (post['media'] is List && (post['media'] as List).isNotEmpty) ...[
            MediaStrip(media: post['media'] as List, height: 150),
            const SizedBox(height: 12),
          ],
          Text(
            caption,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, height: 1.45),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.favorite_border,
                  size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text('${counts['likes'] ?? 0}',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(width: 14),
              const Icon(Icons.visibility_outlined,
                  size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text('${counts['views'] ?? 0}',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}
