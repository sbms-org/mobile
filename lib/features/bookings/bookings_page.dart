import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../widgets/common.dart';
import '../consent/consent_requests_page.dart';
import 'booking_detail_page.dart';

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  List<Map<String, dynamic>> _bookings = const [];
  bool _loading = true;
  String? _error;
  String _filter = 'active';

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
      final result = await SbmsApi.bookings();
      if (!mounted) return;
      setState(() => _bookings = SbmsApi.asList(result));
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _visible {
    switch (_filter) {
      case 'completed':
        return _bookings
            .where((b) =>
                b['status'] == 'completed' || b['status'] == 'settled')
            .toList();
      case 'cancelled':
        return _bookings
            .where((b) => const [
                  'cancelled',
                  'declined',
                  'expired',
                  'no_show',
                ].contains(b['status']))
            .toList();
      case 'active':
      default:
        return _bookings
            .where((b) => const [
                  'requested',
                  'offered',
                  'confirmed',
                  'on_the_way',
                  'arrived',
                  'in_progress',
                ].contains(b['status']))
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings'),
        actions: [
          if (AuthScope.of(context).user?.role == 'client')
            IconButton(
              tooltip: 'Consent requests',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ConsentRequestsPage(),
                ),
              ),
              icon: const Icon(Icons.privacy_tip_outlined),
            ),
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final entry in const {
                    'active': 'Active',
                    'completed': 'Completed',
                    'cancelled': 'Cancelled',
                    'all': 'All',
                  }.entries)
                    Padding(
                      padding: const EdgeInsets.only(right: 8, top: 6, bottom: 8),
                      child: ChoiceChip(
                        label: Text(entry.value),
                        selected: _filter == entry.key,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _filter = entry.key),
                        selectedColor: AppColors.primary,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: _filter == entry.key
                              ? AppColors.primary
                              : AppColors.cardBorder,
                        ),
                        labelStyle: TextStyle(
                          color: _filter == entry.key
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const LoadingView()
                  : _error != null
                      ? ErrorView(message: _error!, onRetry: _load)
                      : _visible.isEmpty
                          ? EmptyState(
                              icon: Icons.calendar_month_outlined,
                              title: 'No ${_filter == 'all' ? '' : '$_filter '}bookings',
                              message: _filter == 'active'
                                  ? 'Bookings you request or receive appear here.'
                                  : 'Nothing in this list yet.',
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                              itemCount: _visible.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final booking = _visible[index];
                                return _BookingCard(
                                  booking: booking,
                                  onTap: () async {
                                    await Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => BookingDetailPage(
                                          bookingId: booking['id'].toString(),
                                        ),
                                      ),
                                    );
                                    _load();
                                  },
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  final VoidCallback onTap;

  const _BookingCard({required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final service = booking['service'] is Map
        ? Map<String, dynamic>.from(booking['service'] as Map)
        : const <String, dynamic>{};
    final provider = booking['provider'] is Map
        ? Map<String, dynamic>.from(booking['provider'] as Map)
        : const <String, dynamic>{};
    final viewerIsProvider = AuthScope.of(context, listen: false).user?.id ==
        booking['provider_user_id'];
    final primary = viewerIsProvider
        ? booking['client_name']?.toString() ?? 'Client'
        : provider['display_name']?.toString() ?? 'Provider';
    final price = int.tryParse(booking['total_minor']?.toString() ?? '') ??
        int.tryParse(booking['price_minor']?.toString() ?? '');

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  service['title']?.toString() ?? 'Booking',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              StatusPill.booking(booking['status']?.toString()),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.person_outline,
                  size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${viewerIsProvider ? 'Client' : 'Provider'}: $primary',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(Icons.event_outlined,
                  size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  dateTimeLabel(booking['starts_at']),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (price != null)
                Text(
                  money(price, currency: booking['currency']?.toString() ?? 'ETB'),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
