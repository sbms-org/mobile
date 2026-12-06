import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../widgets/common.dart';
import 'book_service_page.dart';

class ProviderProfilePage extends StatefulWidget {
  final String providerId;
  const ProviderProfilePage({super.key, required this.providerId});

  @override
  State<ProviderProfilePage> createState() => _ProviderProfilePageState();
}

class _ProviderProfilePageState extends State<ProviderProfilePage> {
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _services = const [];
  List<Map<String, dynamic>> _posts = const [];
  bool _loading = true;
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
      final results = await Future.wait([
        SbmsApi.providerProfile(widget.providerId),
        SbmsApi.services(providerId: widget.providerId),
        SbmsApi.workPosts(providerId: widget.providerId),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = results[0] as Map<String, dynamic>;
        _services = results[1] as List<Map<String, dynamic>>;
        _posts = results[2] as List<Map<String, dynamic>>;
      });
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? Scaffold(
              appBar: AppBar(
                title: const Text('Provider'),
                backgroundColor: AppColors.background,
                foregroundColor: AppColors.textPrimary,
                iconTheme: const IconThemeData(color: AppColors.textPrimary),
              ),
              body: const LoadingView(),
            )
          : _error != null
              ? Scaffold(
                  appBar: AppBar(
                    backgroundColor: AppColors.background,
                    foregroundColor: AppColors.textPrimary,
                    iconTheme:
                        const IconThemeData(color: AppColors.textPrimary),
                  ),
                  body: ErrorView(message: _error!, onRetry: _load),
                )
              : _buildProfile(context),
    );
  }

  Widget _buildProfile(BuildContext context) {
    final profile = _profile ?? const <String, dynamic>{};
    final name = profile['display_name']?.toString() ?? 'Provider';
    final rating =
        double.tryParse(profile['avg_rating']?.toString() ?? '') ?? 0;
    final level =
        int.tryParse(profile['verification_level']?.toString() ?? '0') ?? 0;
    final bookings =
        int.tryParse(profile['total_bookings']?.toString() ?? '0') ?? 0;
    final available =
        profile['is_available'] == 1 || profile['is_available'] == true;
    final accepting = profile['accepting_bookings'] == 1 ||
        profile['accepting_bookings'] == true;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 190,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
              padding: const EdgeInsets.fromLTRB(20, 90, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      AvatarCircle(name: name, size: 58),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded,
                                    size: 17, color: Color(0xFFFFD166)),
                                const SizedBox(width: 4),
                                Text(
                                  rating > 0 ? rating.toStringAsFixed(1) : 'New',
                                  style: const TextStyle(color: Colors.white),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '$bookings completed',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.82),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Row(
                children: [
                  StatusPill(
                    label: level >= 2
                        ? 'Level $level verified'
                        : level == 1
                            ? 'Verified'
                            : 'Verification pending',
                    color: level > 0 ? AppColors.success : AppColors.warning,
                  ),
                  const SizedBox(width: 8),
                  StatusPill(
                    label: accepting
                        ? (available ? 'Available now' : 'Busy')
                        : 'Not accepting bookings',
                    color: accepting ? AppColors.primary : AppColors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (profile['bio'] != null &&
                  profile['bio'].toString().trim().isNotEmpty) ...[
                AppCard(
                  child: Text(
                    profile['bio'].toString(),
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              SectionHeading('Services (${_services.length})'),
              if (_services.isEmpty)
                const AppCard(
                  child: Text(
                    'This provider has not published services yet.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              else
                for (final service in _services)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ServiceCard(
                      service: service,
                      disabled: !accepting,
                      onBook: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BookServicePage(
                            provider: profile,
                            service: service,
                          ),
                        ),
                      ),
                    ),
                  ),
              if (_posts.isNotEmpty) ...[
                const SizedBox(height: 10),
                SectionHeading('Work posts'),
                for (final post in _posts.take(6))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (post['type'] == 'verified_job')
                                const Padding(
                                  padding: EdgeInsets.only(right: 8),
                                  child: Icon(Icons.verified,
                                      size: 16, color: AppColors.primary),
                                ),
                              Text(
                                relativeLabel(post['created_at']),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            post['caption']?.toString() ??
                                post['title_en']?.toString() ??
                                'Completed work',
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14, height: 1.45),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final Map<String, dynamic> service;
  final bool disabled;
  final VoidCallback onBook;

  const _ServiceCard({
    required this.service,
    required this.disabled,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final price = int.tryParse(service['base_price_minor']?.toString() ?? '');
    final duration = service['duration_min'];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service['title']?.toString() ?? 'Service',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (service['description'] != null &&
                        service['description'].toString().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        service['description'].toString(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                money(price, currency: service['currency']?.toString() ?? 'ETB'),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (duration != null)
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule,
                          size: 15, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text('$duration min',
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              if (service['is_remote'] == 1 || service['is_remote'] == true)
                const Text('Remote available',
                    style: TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              const Spacer(),
              SizedBox(
                height: 38,
                child: FilledButton(
                  onPressed: disabled ? null : onBook,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Book'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
