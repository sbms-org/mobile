import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/api/sbms_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/catalog_text.dart';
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
  List<Map<String, dynamic>> _reviews = const [];
  Map<String, dynamic>? _summary;
  int _reviewTotal = 0;
  bool _summaryBusy = false;
  String? _summaryError;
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
        SbmsApi.providerReviews(widget.providerId),
      ]);
      final reviewPayload = results[3] as Map<String, dynamic>;
      final reviews = SbmsApi.asList(reviewPayload['items']);
      final summary = await SbmsApi.providerReviewSummary(widget.providerId)
          .catchError((_) => null);
      if (!mounted) return;
      setState(() {
        _profile = results[0] as Map<String, dynamic>;
        _services = results[1] as List<Map<String, dynamic>>;
        _posts = results[2] as List<Map<String, dynamic>>;
        _reviews = reviews;
        _reviewTotal =
            int.tryParse('${reviewPayload['total'] ?? reviews.length}') ??
                reviews.length;
        _summary = summary;
        _summaryError = null;
      });
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _generateSummary({bool force = false}) async {
    setState(() {
      _summaryBusy = true;
      _summaryError = null;
    });
    try {
      Map<String, dynamic>? next;
      if (_summary != null && force) {
        final result = await SbmsApi.refreshProviderReviewSummary(
          widget.providerId,
        );
        next = SbmsApi.asMap(result['summary']);
      } else {
        try {
          next = await SbmsApi.createProviderReviewSummary(widget.providerId);
        } on ApiException catch (error) {
          if (error.statusCode == 409) {
            next = await SbmsApi.providerReviewSummary(widget.providerId);
          } else {
            rethrow;
          }
        }
      }
      if (!mounted) return;
      setState(() => _summary = next ?? _summary);
    } catch (error) {
      if (mounted) {
        setState(() => _summaryError = describeError(error));
      }
    } finally {
      if (mounted) setState(() => _summaryBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? Scaffold(
              appBar: AppBar(
                title: const Text('Provider'),
              ),
              body: const LoadingView(),
            )
          : _error != null
              ? Scaffold(
                  appBar: AppBar(),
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
                      AvatarCircle(
                        name: name,
                        imageUrl: profile['avatar_url']?.toString(),
                        size: 58,
                      ),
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
                                  '$bookings completed · $_reviewTotal reviews',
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
              const SizedBox(height: 8),
              SectionHeading('What other clients say ($_reviewTotal)'),
              if (_reviews.isEmpty)
                const AppCard(
                  child: Text(
                    'No client reviews yet. Reviews appear after clients complete a booking.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              else ...[
                _ReviewAiSummaryCard(
                  summary: _summary,
                  reviewTotal: _reviewTotal,
                  averageRating: rating,
                  busy: _summaryBusy,
                  error: _summaryError,
                  onGenerate: () => _generateSummary(),
                  onRefresh: () => _generateSummary(force: true),
                ),
                const SizedBox(height: 12),
                for (final review in _reviews)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ReviewCard(review: review),
                  ),
              ],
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
                          if (post['media'] is List &&
                              (post['media'] as List).isNotEmpty) ...[
                            MediaStrip(media: post['media'] as List, height: 140),
                            const SizedBox(height: 8),
                          ],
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

class _ReviewAiSummaryCard extends StatelessWidget {
  final Map<String, dynamic>? summary;
  final int reviewTotal;
  final double averageRating;
  final bool busy;
  final String? error;
  final VoidCallback onGenerate;
  final VoidCallback onRefresh;

  const _ReviewAiSummaryCard({
    required this.summary,
    required this.reviewTotal,
    required this.averageRating,
    required this.busy,
    required this.error,
    required this.onGenerate,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final text = summary?['summary_text']?.toString().trim() ?? '';
    final count =
        int.tryParse('${summary?['review_count'] ?? reviewTotal}') ?? reviewTotal;
    final model = summary?['model_used']?.toString() ?? '';
    final updated = summary?['updated_at'];
    final stale = summary?['is_stale'] == true || summary?['is_stale'] == 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.28)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.secondary,
            AppColors.primary.withValues(alpha: 0.10),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AI review summary',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      reviewTotal == 0
                          ? 'No reviews yet'
                          : 'What clients highlight · $count '
                              '${count == 1 ? 'review' : 'reviews'}'
                              '${model.isNotEmpty ? ' · $model' : ''}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (stale)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'New reviews',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warning,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (text.isNotEmpty) ...[
            Text(
              text,
              style: const TextStyle(fontSize: 14, height: 1.55),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    updated != null
                        ? 'Updated ${longDateLabel(updated)}'
                        : 'Cached summary',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: busy ? null : onRefresh,
                  icon: busy
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh, size: 17),
                  label: Text(busy ? 'Regenerating…' : 'Regenerate'),
                ),
              ],
            ),
          ] else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'See what clients highlight. Generate a quick summary of all '
                  '$reviewTotal ${reviewTotal == 1 ? 'review' : 'reviews'} — '
                  'strengths, recurring feedback and anything to know before booking.',
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: busy ? null : onGenerate,
                    icon: busy
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.auto_awesome, size: 18),
                    label: Text(busy ? 'Summarizing…' : 'Summarize reviews'),
                  ),
                ),
              ],
            ),
          if (error != null && error!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline,
                      size: 16, color: AppColors.error),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      error!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (averageRating > 0 && text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                StarRow(rating: averageRating.round(), size: 14),
                const SizedBox(width: 6),
                Text(
                  '${averageRating.toStringAsFixed(1)} average client rating',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Map<String, dynamic> review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final name = review['reviewer_name']?.toString() ?? 'Client';
    final avatar = review['reviewer_avatar_url']?.toString();
    final rating = int.tryParse(review['rating']?.toString() ?? '') ?? 0;
    final comment = review['comment']?.toString().trim() ?? '';
    final service = review['service_title']?.toString();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AvatarCircle(name: name, imageUrl: avatar, size: 42),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        StarRow(rating: rating, size: 15),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            longDateLabel(review['created_at']),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (service != null && service.trim().isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        service,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              comment,
              style: const TextStyle(fontSize: 13.5, height: 1.5),
            ),
          ],
        ],
      ),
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
    final name = localizedField(context, service, fallback: 'Service');
    final description = localizedField(context, service, field: 'description');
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
                      name,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        description,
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
                price == null
                    ? 'On request'
                    : money(price,
                        currency: service['currency']?.toString() ?? 'ETB'),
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
