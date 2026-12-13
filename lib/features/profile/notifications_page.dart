import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/catalog_text.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../widgets/common.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, dynamic>> _items = const [];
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
      final items = await SbmsApi.notifications();
      if (!mounted) return;
      setState(() => _items = items);
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _readAll() async {
    try {
      await SbmsApi.markAllNotificationsRead();
      await _load();
    } catch (error) {
      if (mounted) showActionError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text(
          'Notifications',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: _items.isEmpty ? null : _readAll,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.background,
              disabledForegroundColor: AppColors.background.withValues(
                alpha: 0.5,
              ),
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
          ? ErrorView(message: _error!, onRetry: _load)
          : _items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'No notifications yet',
              message:
                  'Booking updates, check-in reminders and support replies appear here.',
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: _items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  final read =
                      item['read_at'] != null ||
                      item['is_read'] == 1 ||
                      item['is_read'] == true;
                  return AppCard(
                    onTap: () async {
                      final id = item['id']?.toString();
                      if (id == null) return;
                      if (!read) {
                        try {
                          await SbmsApi.markNotificationRead(id);
                        } catch (_) {}
                      }
                      if (mounted) _load();
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            color: read
                                ? AppColors.background
                                : AppColors.secondary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _iconFor(item['type']?.toString()),
                            size: 20,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                localizedField(
                                  context,
                                  item,
                                  field: 'title',
                                  fallback: 'Notification',
                                ),
                                style: TextStyle(
                                  fontWeight: read
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                localizedField(context, item, field: 'body'),
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.4,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                relativeLabel(
                                  item['created_at'] ?? item['sent_at'],
                                ),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!read)
                          Container(
                            margin: const EdgeInsets.only(top: 5),
                            height: 8,
                            width: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }

  IconData _iconFor(String? type) {
    switch (type) {
      case 'booking':
        return Icons.event_available_outlined;
      case 'check_in':
        return Icons.qr_code_scanner_outlined;
      case 'issue':
        return Icons.support_agent_outlined;
      case 'report':
        return Icons.flag_outlined;
      case 'message':
        return Icons.chat_bubble_outline_rounded;
      case 'offer':
        return Icons.local_offer_outlined;
      case 'review':
        return Icons.star_outline_rounded;
      case 'consent':
        return Icons.share_outlined;
      case 'verification':
        return Icons.verified_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }
}
