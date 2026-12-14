import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/api/sbms_api.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/location_service.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../widgets/common.dart';
import '../chat/chat_thread_page.dart';
import '../provider/work_posts_page.dart';
import '../support/create_issue_page.dart';
import 'scan_code_page.dart';

class BookingDetailPage extends StatefulWidget {
  final String bookingId;
  const BookingDetailPage({super.key, required this.bookingId});

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  Map<String, dynamic>? _booking;
  List<String> _actions = const [];
  List<Map<String, dynamic>> _timeline = const [];
  List<Map<String, dynamic>> _reviews = const [];
  bool _loading = true;
  bool _acting = false;
  bool _reviewing = false;
  int _rating = 0;
  final TextEditingController _reviewComment = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _reviewComment.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        SbmsApi.booking(widget.bookingId),
        SbmsApi.bookingActions(widget.bookingId),
        SbmsApi.bookingTimeline(widget.bookingId),
        SbmsApi.bookingReviews(widget.bookingId),
      ]);
      if (!mounted) return;
      setState(() {
        _booking = results[0] as Map<String, dynamic>;
        _actions = (results[1] as List<Map<String, dynamic>>)
            .map((item) => item['action']?.toString() ?? '')
            .where((action) => action.isNotEmpty)
            .toSet()
            .toList();
        _timeline = results[2] as List<Map<String, dynamic>>;
        _reviews = results[3] as List<Map<String, dynamic>>;
      });
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitReview() async {
    if (_rating < 1) {
      showAppSnack(context, 'Choose a star rating first', error: true);
      return;
    }
    setState(() => _reviewing = true);
    try {
      await SbmsApi.createBookingReview(
        widget.bookingId,
        rating: _rating,
        comment: _reviewComment.text.trim(),
      );
      if (!mounted) return;
      _reviewComment.clear();
      setState(() => _rating = 0);
      showAppSnack(context, 'Review submitted');
      await _load();
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _reviewing = false);
    }
  }

  Future<void> _createWorkPost() async {
    final booking = _booking;
    if (booking == null) return;
    final bookingId = booking['id']?.toString();
    Map<String, dynamic>? existing;
    try {
      final posts = await SbmsApi.myWorkPosts();
      for (final post in posts) {
        if (post['booking_id']?.toString() == bookingId) {
          existing = post;
          break;
        }
      }
    } catch (_) {
      // Opening the editor still works; the API reports a duplicate on save.
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkPostEditorPage(
          post: existing,
          bookingId: existing == null ? bookingId : null,
          booking: booking,
        ),
      ),
    );
  }

  bool _reviewWindowClosed(Map<String, dynamic> booking) {
    final raw = booking['completed_at'] ??
        booking['settled_at'] ??
        booking['ends_at'];
    final finished = DateTime.tryParse(raw?.toString() ?? '');
    if (finished == null) return false;
    return DateTime.now().isAfter(finished.add(const Duration(days: 14)));
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _acting = true);
    try {
      await action();
      await _load();
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  Future<void> _simple(String action) async {
    await _run(() => SbmsApi.bookingAction(widget.bookingId, action));
  }

  Future<void> _withReason(String action, String title) async {
    final reason = await _textDialog(title, hint: 'Reason (optional)');
    if (reason == null) return;
    await _run(() => SbmsApi.bookingAction(
          widget.bookingId,
          action,
          body: {if (reason.isNotEmpty) 'reason': reason},
        ));
  }

  Future<void> _reschedule() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 120)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (time == null) return;
    final startsAt = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    await _run(() => SbmsApi.bookingAction(
          widget.bookingId,
          'reschedule',
          body: {'starts_at': startsAt.toUtc().toIso8601String()},
        ));
  }

  Future<void> _createOffer() async {
    final amount = await showDialog<String>(
      context: context,
      builder: (context) => TextPromptDialog(
        title: 'Make an offer',
        label: 'Amount',
        suffix: _booking?['currency']?.toString() ?? 'ETB',
        confirmLabel: 'Send offer',
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
    );
    if (amount == null || amount.isEmpty) return;
    final minor = ((double.tryParse(amount) ?? 0) * 100).round();
    if (minor <= 0) {
      if (mounted) showAppSnack(context, 'Enter a valid amount', error: true);
      return;
    }
    await _run(() => SbmsApi.createOffer(widget.bookingId, minor));
  }

  Future<void> _respondToOffer(bool accept) async {
    final offers = await SbmsApi.bookingOffers(widget.bookingId);
    final pending = offers.where((offer) => offer['status'] == 'pending').toList();
    if (pending.isEmpty) {
      if (mounted) showAppSnack(context, 'No pending offer to respond to');
      return;
    }
    final offerId = pending.first['id']?.toString();
    if (offerId == null) return;
    await _run(() => SbmsApi.bookingAction(
          widget.bookingId,
          'offers/$offerId/${accept ? 'accept' : 'reject'}',
        ));
  }

  Future<void> _issueCode(String type) async {
    setState(() => _acting = true);
    try {
      final data = await SbmsApi.generateCheckInCode(widget.bookingId, type);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => _CodeDialog(
          code: data['code']?.toString() ?? '------',
          type: type,
        ),
      );
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  Future<void> _enterCode(String type) async {
    final code = await showDialog<String>(
      context: context,
      builder: (context) => TextPromptDialog(
        title:
            type == 'arrive' ? 'Arrival check-in' : 'Completion check-in',
        hint: '6-digit code',
        keyboardType: TextInputType.number,
        maxLength: 6,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 24, letterSpacing: 8),
        autofocus: false,
        extraActionBuilder: (context, controller) => TextButton.icon(
          onPressed: () async {
            final scanned = await Navigator.of(context).push<String>(
              MaterialPageRoute(builder: (_) => const ScanCodePage()),
            );
            if (scanned != null) controller.text = scanned;
          },
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Scan QR instead'),
        ),
      ),
    );
    if (code == null || code.isEmpty) return;
    final location = await LocationService.current(highAccuracy: false);
    await _run(() => SbmsApi.checkIn(
          widget.bookingId,
          type: type,
          code: code,
          lat: location?.latitude,
          lng: location?.longitude,
        ));
    if (mounted) showAppSnack(context, 'Check-in recorded');
  }

  Future<void> _sos() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send SOS?'),
        content: const Text(
          'This alerts the platform safety team and shares your current location on this booking.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Send SOS'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final location = await LocationService.current();
    await _run(() => SbmsApi.triggerSos({
          'booking_id': widget.bookingId,
          if (location != null) 'lat': location.latitude,
          if (location != null) 'lng': location.longitude,
        }));
    if (mounted) {
      showAppSnack(context, 'SOS sent. The safety team has been notified.');
    }
  }

  Future<void> _openMessages() async {
    setState(() => _acting = true);
    try {
      final conversation = await SbmsApi.createConversation(
        contextType: 'booking',
        contextId: widget.bookingId,
      );
      if (!mounted) return;
      final id = conversation['id']?.toString();
      if (id == null || id.isEmpty) throw StateError('Missing conversation');
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChatThreadPage(
            conversationId: id,
            conversation: conversation,
          ),
        ),
      );
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  Future<String?> _textDialog(String title, {String? hint}) {
    return showDialog<String>(
      context: context,
      builder: (context) => TextPromptDialog(
        title: title,
        hint: hint,
        maxLines: 2,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : _buildBody(),
      bottomNavigationBar: _booking == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: _buildActions(),
            ),
    );
  }

  Widget _buildBody() {
    final booking = _booking!;
    final user = AuthScope.of(context).user!;
    final service = booking['service'] is Map
        ? Map<String, dynamic>.from(booking['service'] as Map)
        : const <String, dynamic>{};
    final provider = booking['provider'] is Map
        ? Map<String, dynamic>.from(booking['provider'] as Map)
        : const <String, dynamic>{};
    final location = booking['location'] is Map
        ? Map<String, dynamic>.from(booking['location'] as Map)
        : const <String, dynamic>{};
    final total = int.tryParse(booking['total_minor']?.toString() ?? '') ??
        int.tryParse(booking['price_minor']?.toString() ?? '');
    final providerSide = booking['provider_user_id'] == user.id ||
        booking['assigned_staff_id'] == user.id;
    final clientSide = booking['client_id'] == user.id;
    final status = booking['status']?.toString();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      service['title']?.toString() ?? 'Booking',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  StatusPill.booking(status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'with ${provider['display_name']?.toString() ?? 'Provider'}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const Divider(height: 26),
              KeyValueRow(
                label: 'Starts',
                value: dateTimeLabel(booking['starts_at']),
              ),
              KeyValueRow(
                label: 'Ends',
                value: dateTimeLabel(booking['ends_at']),
              ),
              KeyValueRow(
                label: 'Mode',
                value: _modeLabel(booking['mode']?.toString()),
              ),
              if (booking['meeting_place'] is Map &&
                  (booking['meeting_place'] as Map)['name'] != null)
                KeyValueRow(
                  label: 'Meeting place',
                  value: (booking['meeting_place'] as Map)['name'].toString(),
                ),
              KeyValueRow(
                label: 'Total',
                value: money(total,
                    currency: booking['currency']?.toString() ?? 'ETB'),
              ),
            ],
          ),
        ),
        if (location.isNotEmpty &&
            (location['address_text'] != null ||
                location['landmark'] != null)) ...[
          const SizedBox(height: 12),
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined,
                    color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    location['address_text']?.toString() ??
                        location['landmark']?.toString() ??
                        '',
                    style: const TextStyle(fontSize: 13.5, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (booking['note'] != null &&
            booking['note'].toString().isNotEmpty) ...[
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your note',
                    style: TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(booking['note'].toString()),
              ],
            ),
          ),
        ],
        if (['completed', 'settled'].contains(status)) ...[
          if (clientSide || _reviews.isNotEmpty) ...[
            const SizedBox(height: 20),
            const SectionHeading('Rating & review'),
            _ReviewSection(
              reviews: _reviews,
              viewerId: user.id,
              viewerIsClient: clientSide,
              windowClosed: _reviewWindowClosed(booking),
              rating: _rating,
              commentController: _reviewComment,
              submitting: _reviewing,
              onRate: (value) => setState(() => _rating = value),
              onSubmit: _submitReview,
            ),
          ],
          if (providerSide) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _acting ? null : _createWorkPost,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Create work post from this job'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ],
        if (_canCheckIn(providerSide, clientSide, status)) ...[
          const SizedBox(height: 16),
          const SectionHeading('Check-in'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  providerSide
                      ? 'Show a code to the client, or ask them to scan it.'
                      : 'Ask the provider to show the check-in code, then enter or scan it.',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (providerSide) ...[
                      OutlinedButton.icon(
                        onPressed: _acting ? null : () => _issueCode('arrive'),
                        icon: const Icon(Icons.login, size: 17),
                        label: const Text('Arrival code'),
                      ),
                      if (!['confirmed', 'on_the_way'].contains(status))
                        OutlinedButton.icon(
                          onPressed: _acting ? null : () => _issueCode('finish'),
                          icon: const Icon(Icons.logout, size: 17),
                          label: const Text('Completion code'),
                        ),
                    ],
                    if (clientSide) ...[
                      FilledButton.tonalIcon(
                        onPressed: _acting ? null : () => _enterCode('arrive'),
                        icon: const Icon(Icons.qr_code_scanner, size: 17),
                        label: const Text('Check in'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _acting ? null : () => _enterCode('finish'),
                        icon: const Icon(Icons.task_alt, size: 17),
                        label: const Text('Check out'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
        if (clientSide && BookingStatusHelper.isActive(status)) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _acting ? null : _sos,
            icon: const Icon(Icons.sos, color: AppColors.error),
            label: const Text('Emergency SOS',
                style: TextStyle(color: AppColors.error)),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              side: const BorderSide(color: AppColors.error),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CreateIssuePage(bookingId: widget.bookingId),
            ),
          ),
          icon: const Icon(Icons.flag_outlined),
          label: const Text('Report a problem with this booking'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        if (_timeline.isNotEmpty) ...[
          const SizedBox(height: 20),
          const SectionHeading('Activity'),
          AppCard(
            child: Column(
              children: [
                for (var index = 0; index < _timeline.length; index++)
                  _TimelineRow(
                    item: _timeline[index],
                    last: index == _timeline.length - 1,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  bool _canCheckIn(bool providerSide, bool clientSide, String? status) {
    if (!providerSide && !clientSide) return false;
    const allowed = [
      'confirmed',
      'on_the_way',
      'arrived',
      'in_progress',
    ];
    return allowed.contains(status);
  }

  Widget _buildActions() {
    final buttons = <Widget>[];
    void add(String action, String label,
        {VoidCallback? onTap, bool filled = true}) {
      final callback = onTap ?? () => _simple(action);
      buttons.add(
        filled
            ? FilledButton(
                onPressed: _acting ? null : callback,
                child: Text(label),
              )
            : OutlinedButton(
                onPressed: _acting ? null : callback,
                child: Text(label),
              ),
      );
    }

    buttons.add(
      OutlinedButton.icon(
        onPressed: _acting ? null : _openMessages,
        icon: const Icon(Icons.chat_bubble_outline, size: 18),
        label: const Text('Message'),
      ),
    );

    if (_actions.contains('confirm')) add('confirm', 'Confirm booking');
    if (_actions.contains('on_the_way')) {
      add('on_the_way', 'On the way');
    }
    if (_actions.contains('accept_offer')) {
      add('accept_offer', 'Accept offer',
          onTap: () => _respondToOffer(true));
    }
    if (_actions.contains('create_offer')) {
      add('create_offer', 'Make an offer',
          onTap: _createOffer, filled: false);
    }
    if (_actions.contains('reschedule')) {
      add('reschedule', 'Reschedule', onTap: _reschedule, filled: false);
    }
    if (_actions.contains('decline')) {
      add('decline', 'Decline',
          onTap: () => _withReason('decline', 'Decline booking'),
          filled: false);
    }
    if (_actions.contains('cancel')) {
      add('cancel', 'Cancel',
          onTap: () => _withReason('cancel', 'Cancel booking'),
          filled: false);
    }
    if (_actions.contains('no_show')) {
      add('no_show', 'No-show',
          onTap: () => _withReason('no-show', 'Mark as no-show'),
          filled: false);
    }

    if (buttons.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: buttons,
    );
  }

  String _modeLabel(String? mode) {
    switch (mode) {
      case 'client_goes':
        return 'You go to the provider';
      case 'third_location':
        return 'Third location';
      case 'in_person':
        return 'In person';
      case 'home_visit':
        return 'Home visit';
      case 'provider_comes':
      default:
        return 'Provider comes to you';
    }
  }
}

class BookingStatusHelper {
  static bool isActive(String? status) => const [
        'requested',
        'offered',
        'confirmed',
        'on_the_way',
        'arrived',
        'in_progress',
      ].contains(status);
}

class _ReviewSection extends StatelessWidget {
  final List<Map<String, dynamic>> reviews;
  final String viewerId;
  final bool viewerIsClient;
  final bool windowClosed;
  final int rating;
  final TextEditingController commentController;
  final bool submitting;
  final ValueChanged<int> onRate;
  final VoidCallback onSubmit;

  const _ReviewSection({
    required this.reviews,
    required this.viewerId,
    required this.viewerIsClient,
    required this.windowClosed,
    required this.rating,
    required this.commentController,
    required this.submitting,
    required this.onRate,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final mine = reviews
        .where((review) => review['reviewer_id']?.toString() == viewerId)
        .toList();
    final others = reviews
        .where((review) => review['reviewer_id']?.toString() != viewerId)
        .toList();

    return Column(
      children: [
        if (viewerIsClient && mine.isEmpty)
          windowClosed
              ? const AppCard(
                  child: Text(
                    'The 14-day review window for this booking has closed.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              : AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'How was the work?',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Rate the provider and share what the experience was like.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (var index = 1; index <= 5; index++)
                            IconButton(
                              onPressed: submitting
                                  ? null
                                  : () => onRate(index),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints.tightFor(
                                width: 40,
                                height: 40,
                              ),
                              tooltip: '$index star${index == 1 ? '' : 's'}',
                              icon: Icon(
                                index <= rating
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                size: 30,
                                color: index <= rating
                                    ? const Color(0xFFF5A623)
                                    : AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: commentController,
                        maxLines: 3,
                        maxLength: 1000,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Add a comment (optional)',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 4),
                      PrimaryButton(
                        label: 'Submit review',
                        loading: submitting,
                        onPressed: rating == 0 ? null : onSubmit,
                      ),
                    ],
                  ),
                ),
        for (final review in [...mine, ...others]) ...[
          const SizedBox(height: 10),
          _ReviewCard(
            review: review,
            mine: review['reviewer_id']?.toString() == viewerId,
            viewerIsClient: viewerIsClient,
          ),
        ],
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Map<String, dynamic> review;
  final bool mine;
  final bool viewerIsClient;

  const _ReviewCard({
    required this.review,
    required this.mine,
    required this.viewerIsClient,
  });

  @override
  Widget build(BuildContext context) {
    final comment = review['comment']?.toString() ?? '';
    final label = mine
        ? 'Your review'
        : viewerIsClient
            ? 'Provider review'
            : 'Client review';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
              StarRow(
                rating: int.tryParse(review['rating']?.toString() ?? '') ?? 0,
                size: 18,
              ),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              comment,
              style: const TextStyle(fontSize: 13.5, height: 1.45),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            dateTimeLabel(review['created_at']),
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool last;

  const _TimelineRow({required this.item, required this.last});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 4),
              height: 9,
              width: 9,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
            if (!last)
              Container(
                width: 1.5,
                height: 34,
                color: AppColors.divider,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title(item['to_status']?.toString() ?? 'Update'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateTimeLabel(item['occurred_at']),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _title(String status) {
    return status
        .split('_')
        .map((part) =>
            part.isEmpty ? part : '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}

class _CodeDialog extends StatelessWidget {
  final String code;
  final String type;

  const _CodeDialog({required this.code, required this.type});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(type == 'arrive' ? 'Arrival code' : 'Completion code'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            // QrImageView uses a LayoutBuilder internally, which cannot answer
            // the IntrinsicWidth query made by AlertDialog. Paint the QR code
            // directly so the dialog can lay out.
            child: SizedBox(
              width: 190,
              height: 190,
              child: CustomPaint(
                painter: QrPainter(
                  data: code,
                  version: QrVersions.auto,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            code,
            style: const TextStyle(
              fontSize: 30,
              letterSpacing: 8,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'The code expires in 30 minutes and can be used once.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
