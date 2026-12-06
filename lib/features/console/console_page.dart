import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../widgets/common.dart';

class ConsolePage extends StatefulWidget {
  const ConsolePage({super.key});

  @override
  State<ConsolePage> createState() => _ConsolePageState();
}

class _ConsolePageState extends State<ConsolePage> {
  @override
  Widget build(BuildContext context) {
    final user = AuthScope.of(context).user!;
    final tabs = <_ConsoleTab>[];
    if (user.can('view_platform_reports') || user.can('view_own_reports')) {
      tabs.add(_ConsoleTab(
        label: 'Overview',
        icon: Icons.insights_outlined,
        page: const _OverviewTab(),
      ));
    }
    if (user.can('verify_providers')) {
      tabs.add(_ConsoleTab(
        label: 'Verifications',
        icon: Icons.verified_user_outlined,
        page: const _VerificationsTab(),
      ));
    }
    if (user.can('view_platform_reports') ||
        user.can('handle_issues_reports')) {
      tabs.add(_ConsoleTab(
        label: 'Reports',
        icon: Icons.flag_outlined,
        page: const _ReportsTab(),
      ));
    }
    if (tabs.isEmpty) {
      tabs.add(_ConsoleTab(
        label: 'Status',
        icon: Icons.lock_outline,
        page: const _NoAccessTab(),
      ));
    }

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textPrimary,
          title: Text(user.isAdministrator ? 'Admin console' : 'Support console'),
          bottom: TabBar(
            isScrollable: true,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            tabs: [for (final tab in tabs) Tab(text: tab.label)],
          ),
        ),
        body: TabBarView(children: [for (final tab in tabs) tab.page]),
      ),
    );
  }
}

class _ConsoleTab {
  final String label;
  final IconData icon;
  final Widget page;
  const _ConsoleTab({
    required this.label,
    required this.icon,
    required this.page,
  });
}

class _NoAccessTab extends StatelessWidget {
  const _NoAccessTab();

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.lock_outline,
      title: 'No console access',
      message: 'This account is not assigned a console permission.',
    );
  }
}

class _OverviewTab extends StatefulWidget {
  const _OverviewTab();

  @override
  State<_OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<_OverviewTab> {
  Map<String, dynamic> _data = const {};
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
      final data = await SbmsApi.adminDashboard();
      if (mounted) setState(() => _data = data);
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingView();
    if (_error != null) return ErrorView(message: _error!, onRetry: _load);

    final users = _data['users'] is Map
        ? Map<String, dynamic>.from(_data['users'] as Map)
        : const <String, dynamic>{};
    final bookings = _data['bookings'] is Map
        ? Map<String, dynamic>.from(_data['bookings'] as Map)
        : const <String, dynamic>{};
    final metrics = [
      ('Total users', users['total']),
      ('Active users', users['active']),
      ('Bookings', bookings['total']),
      ('Open bookings', bookings['open']),
      ('Completed', bookings['completed']),
      ('Open issues', _data['open_issues']),
    ];

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.7,
            children: [
              for (final metric in metrics)
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${metric.$2 ?? 0}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        metric.$1,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Platform fees and settlements',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 6),
                Text(
                  'Payments, invoicing and payouts are out of scope in this release. Revenue metrics are not shown in the mobile console.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: AppColors.textSecondary,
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

class _VerificationsTab extends StatefulWidget {
  const _VerificationsTab();

  @override
  State<_VerificationsTab> createState() => _VerificationsTabState();
}

class _VerificationsTabState extends State<_VerificationsTab> {
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String? _error;
  String _status = 'pending';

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
      final items = await SbmsApi.adminVerifications(status: _status);
      if (mounted) setState(() => _items = items);
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(Map<String, dynamic> item) async {
    final user = AuthScope.of(context, listen: false).user!;
    final canDecide = user.isAdministrator && user.can('verify_providers');
    final detail = await SbmsApi.adminVerification(item['id'].toString());
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            0,
            22,
            MediaQuery.of(context).viewInsets.bottom + 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Verification request',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              KeyValueRow(
                label: 'Applicant',
                value: detail['full_name']?.toString() ?? '—',
              ),
              KeyValueRow(
                label: 'Contact',
                value: detail['phone']?.toString() ??
                    detail['email']?.toString() ??
                    '—',
              ),
              KeyValueRow(
                label: 'Type',
                value: detail['type']?.toString() ?? '—',
              ),
              KeyValueRow(
                label: 'Level requested',
                value: '${detail['level_requested'] ?? 1}',
              ),
              KeyValueRow(
                label: 'Status',
                value: detail['status']?.toString() ?? 'pending',
              ),
              KeyValueRow(
                label: 'Submitted',
                value: dateTimeLabel(detail['submitted_at']),
              ),
              if (detail['document_url'] != null) ...[
                const SizedBox(height: 8),
                const Text('Document',
                    style: TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
                SelectableText(
                  detail['document_url'].toString(),
                  style: const TextStyle(fontSize: 13),
                ),
              ],
              if (detail['rejection_reason'] != null) ...[
                const SizedBox(height: 8),
                Text(
                  detail['rejection_reason'].toString(),
                  style: const TextStyle(color: AppColors.error, fontSize: 13),
                ),
              ],
              const SizedBox(height: 16),
              if (canDecide && detail['status'] == 'pending') ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          await _reject(item['id'].toString());
                        },
                        child: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          await _approve(
                            item['id'].toString(),
                            int.tryParse(
                                  detail['level_requested']?.toString() ?? '1',
                                ) ??
                                1,
                          );
                        },
                        child: const Text('Approve'),
                      ),
                    ),
                  ],
                ),
              ] else if (!canDecide)
                const Text(
                  'Support agents can review the request but only administrators decide the outcome.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _approve(String id, int level) async {
    try {
      await SbmsApi.decideVerification(id, approve: true, levelGranted: level);
      await _load();
    } catch (error) {
      if (mounted) showActionError(context, error);
    }
  }

  Future<void> _reject(String id) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject verification'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Reason',
            alignLabelWithHint: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason == null) return;
    try {
      await SbmsApi.decideVerification(
        id,
        approve: false,
        reason: reason.isEmpty ? 'Does not meet requirements' : reason,
      );
      await _load();
    } catch (error) {
      if (mounted) showActionError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              for (final entry in const {
                'pending': 'Pending',
                'approved': 'Approved',
                'rejected': 'Rejected',
              }.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 8, top: 6, bottom: 8),
                  child: ChoiceChip(
                    label: Text(entry.value),
                    selected: _status == entry.key,
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _status = entry.key);
                      _load();
                    },
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: _status == entry.key
                          ? AppColors.primary
                          : AppColors.cardBorder,
                    ),
                    labelStyle: TextStyle(
                      color: _status == entry.key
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
                  : _items.isEmpty
                      ? EmptyState(
                          icon: Icons.verified_user_outlined,
                          title: 'No $_status requests',
                          message:
                              'Verification requests from providers appear here.',
                        )
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                            itemCount: _items.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = _items[index];
                              return AppCard(
                                onTap: () => _open(item),
                                child: Row(
                                  children: [
                                    AvatarCircle(
                                      name: item['full_name']?.toString() ??
                                          'Provider',
                                      size: 44,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['full_name']?.toString() ??
                                                'Provider',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${item['type'] ?? 'identity'} • level ${item['level_requested'] ?? 1}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            relativeLabel(item['submitted_at']),
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    StatusPill(
                                      label: item['status']?.toString() ??
                                          'pending',
                                      color: item['status'] == 'approved'
                                          ? AppColors.success
                                          : item['status'] == 'rejected'
                                              ? AppColors.error
                                              : AppColors.warning,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
        ),
      ],
    );
  }
}

class _ReportsTab extends StatefulWidget {
  const _ReportsTab();

  @override
  State<_ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<_ReportsTab> {
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String? _error;
  String _status = '';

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
      final items = await SbmsApi.adminReports(status: _status);
      if (mounted) setState(() => _items = items);
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _update(Map<String, dynamic> report) async {
    final user = AuthScope.of(context, listen: false).user!;
    if (!user.isAdministrator) {
      showAppSnack(
        context,
        'Support agents can review reports but not change their outcome.',
      );
      return;
    }
    const statuses = ['new', 'in_review', 'resolved', 'dismissed'];
    String status = report['status']?.toString() ?? 'new';
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Update report',
                      style: Theme.of(sheetContext).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: [
                      for (final value in statuses)
                        DropdownMenuItem(value: value, child: Text(value)),
                    ],
                    onChanged: (value) {
                      if (value != null) setSheetState(() => status = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Save',
                    onPressed: () async {
                      Navigator.pop(sheetContext);
                      try {
                        await SbmsApi.updateAdminReport(
                          report['id'].toString(),
                          status: status,
                        );
                        await _load();
                      } catch (error) {
                        if (mounted) showActionError(context, error);
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              for (final entry in const {
                '': 'All',
                'new': 'New',
                'in_review': 'In review',
                'resolved': 'Resolved',
                'dismissed': 'Dismissed',
              }.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 8, top: 6, bottom: 8),
                  child: ChoiceChip(
                    label: Text(entry.value),
                    selected: _status == entry.key,
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _status = entry.key);
                      _load();
                    },
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: _status == entry.key
                          ? AppColors.primary
                          : AppColors.cardBorder,
                    ),
                    labelStyle: TextStyle(
                      color: _status == entry.key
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
                  : _items.isEmpty
                      ? const EmptyState(
                          icon: Icons.flag_outlined,
                          title: 'No reports',
                          message: 'User reports and trust signals appear here.',
                        )
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                            itemCount: _items.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = _items[index];
                              return AppCard(
                                onTap: () => _update(item),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${item['target_type'] ?? 'target'} report',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        StatusPill(
                                          label: (item['status'] ?? 'new')
                                              .toString()
                                              .replaceAll('_', ' '),
                                          color: item['status'] == 'resolved'
                                              ? AppColors.success
                                              : item['status'] == 'dismissed'
                                                  ? AppColors.error
                                                  : AppColors.primary,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item['reason']?.toString() ?? '',
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        height: 1.4,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      relativeLabel(item['created_at']),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
        ),
      ],
    );
  }
}
