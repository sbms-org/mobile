import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/catalog_text.dart';
import '../../main.dart';
import '../../widgets/common.dart';
import '../bookings/bookings_page.dart';
import '../profile/notifications_page.dart';
import 'add_service_page.dart';
import 'provider_profile_form_page.dart';
import 'work_posts_page.dart';

class ProviderDashboardPage extends StatefulWidget {
  const ProviderDashboardPage({super.key});

  @override
  State<ProviderDashboardPage> createState() => _ProviderDashboardPageState();
}

class _ProviderDashboardPageState extends State<ProviderDashboardPage> {
  Map<String, dynamic>? _profile;
  Map<String, dynamic> _stats = const {};
  List<Map<String, dynamic>> _verifications = const [];
  List<Map<String, dynamic>> _badges = const [];
  List<Map<String, dynamic>> _services = const [];
  bool _loading = true;
  bool _updating = false;
  bool _noProfile = false;
  String? _error;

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
      final profile = await SbmsApi.myProviderProfile();
      if (profile.isEmpty) {
        if (mounted) setState(() => _noProfile = true);
        return;
      }
      final results = await Future.wait([
        SbmsApi.providerStats(),
        SbmsApi.myVerifications(),
        SbmsApi.myBadges(),
        SbmsApi.services(providerId: profile['id'].toString()),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _stats = results[0] as Map<String, dynamic>;
        _verifications = results[1] as List<Map<String, dynamic>>;
        _badges = results[2] as List<Map<String, dynamic>>;
        _services = results[3] as List<Map<String, dynamic>>;
      });
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleAvailability(bool value) async {
    final profile = _profile;
    if (profile == null) return;
    setState(() => _updating = true);
    try {
      await SbmsApi.saveProviderProfile({
        'display_name': profile['display_name']?.toString() ?? 'Provider',
        'is_available': value,
      });
      await _load();
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final user = auth.user!;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi ${user.firstName}',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Text(
              'Provider workspace',
              style: TextStyle(
                fontSize: 12,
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
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const LoadingView(label: 'Loading your workspace')
            : _error != null
                ? ErrorView(message: _error!, onRetry: _load)
                : _noProfile
                    ? _buildOnboarding()
                    : _buildDashboard(),
      ),
    );
  }

  Widget _buildOnboarding() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 30),
        const Icon(Icons.storefront_outlined,
            size: 64, color: AppColors.primary),
        const SizedBox(height: 16),
        Text(
          'Set up your provider profile',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'Publish who you are and the services you offer. You can add verification documents and work posts afterwards.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary, height: 1.5),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Create provider profile',
          icon: Icons.add_business_outlined,
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const ProviderProfileFormPage(),
              ),
            );
            _load();
          },
        ),
      ],
    );
  }

  Widget _buildDashboard() {
    final profile = _profile!;
    final name = profile['display_name']?.toString() ?? 'Provider';
    final available = profile['is_available'] == 1 ||
        profile['is_available'] == true;
    final accepting = profile['accepting_bookings'] == 1 ||
        profile['accepting_bookings'] == true;
    final level =
        int.tryParse(profile['verification_level']?.toString() ?? '0') ?? 0;
    final rating =
        double.tryParse(profile['avg_rating']?.toString() ?? '') ?? 0;
    final latestVerification = _verifications.isNotEmpty
        ? _verifications.first
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AvatarCircle(name: name, size: 52),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 2),
                        Text(
                          level > 0
                              ? 'Verification level $level'
                              : 'Verification pending',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: available,
                    onChanged: _updating ? null : _toggleAvailability,
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'Bookings',
                      value: '${_stats['total_bookings'] ?? profile['total_bookings'] ?? 0}',
                    ),
                  ),
                  Expanded(
                    child: _StatTile(
                      label: 'Rating',
                      value: rating > 0 ? rating.toStringAsFixed(1) : 'New',
                    ),
                  ),
                  Expanded(
                    child: _StatTile(
                      label: 'Completion',
                      value:
                          '${((double.tryParse(_stats['completion_rate']?.toString() ?? '0') ?? 0) * 100).round()}%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    accepting ? Icons.check_circle : Icons.pause_circle,
                    size: 16,
                    color: accepting
                        ? AppColors.success
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    accepting
                        ? 'Accepting new bookings'
                        : 'Not accepting bookings',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.verified_user_outlined,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Verification',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  StatusPill(
                    label: latestVerification == null
                        ? 'Not submitted'
                        : latestVerification['status']?.toString() ?? 'Pending',
                    color: latestVerification?['status'] == 'approved'
                        ? AppColors.success
                        : latestVerification?['status'] == 'rejected'
                            ? AppColors.error
                            : AppColors.warning,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                latestVerification == null
                    ? 'Submit identity and trade documents to earn a verification badge.'
                    : 'Level ${latestVerification['level_requested'] ?? 1} request • ${latestVerification['status'] ?? 'pending'}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              if (latestVerification?['rejection_reason'] != null) ...[
                const SizedBox(height: 6),
                Text(
                  latestVerification!['rejection_reason'].toString(),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.error,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (_badges.isNotEmpty) ...[
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Badges',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final badge in _badges)
                      StatusPill(
                        label: badge['badge_code']?.toString() ??
                            badge['badge_type']?.toString() ??
                            'Badge',
                        color: AppColors.primary,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        const SectionHeading('Quick actions'),
        Row(
          children: [
            Expanded(
              child: _ActionTile(
                icon: Icons.edit_note,
                label: 'Edit profile',
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ProviderProfileFormPage(),
                    ),
                  );
                  _load();
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionTile(
                icon: Icons.add_box_outlined,
                label: 'Add service',
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AddServicePage()),
                  );
                  _load();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ActionTile(
                icon: Icons.calendar_month_outlined,
                label: 'Bookings',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BookingsPage()),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionTile(
                icon: Icons.photo_library_outlined,
                label: 'Work posts',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const WorkPostsPage()),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SectionHeading(
          'Services (${_services.length})',
          action: 'Add',
          onAction: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddServicePage()),
            );
            _load();
          },
        ),
        if (_services.isEmpty)
          const AppCard(
            child: Text(
              'No services yet. Add your first service so clients can book you.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          )
        else
          for (final service in _services)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localizedField(context, service,
                                fallback: 'Service'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            [
                              if (service['duration_min'] != null)
                                '${service['duration_min']} min',
                              service['is_remote'] == 1 ? 'Remote' : 'On-site',
                            ].join(' • '),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      service['base_price_minor'] == null
                          ? 'On request'
                          : '${((int.tryParse(service['base_price_minor'].toString()) ?? 0) / 100).toStringAsFixed(0)} ${service['currency'] ?? 'ETB'}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
