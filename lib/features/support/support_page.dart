import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../widgets/common.dart';
import 'create_issue_page.dart';
import 'issue_detail_page.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  List<Map<String, dynamic>> _issues = const [];
  bool _loading = true;
  String? _error;
  String _filter = 'open';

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
      final data = await SbmsApi.issues();
      if (!mounted) return;
      setState(() => _issues = SbmsApi.asList(data));
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _visible {
    const closed = ['resolved', 'dismissed', 'closed'];
    switch (_filter) {
      case 'closed':
        return _issues.where((issue) => closed.contains(issue['status'])).toList();
      case 'open':
      default:
        return _issues
            .where((issue) => !closed.contains(issue['status']))
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthScope.of(context).user!;
    final platform = user.isSupport || user.isAdministrator;
    final canReport = user.can('create_issues_reports');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        title: Text(platform ? 'Issue queue' : 'Support'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: canReport
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CreateIssuePage()),
                );
                _load();
              },
              icon: const Icon(Icons.add),
              label: const Text('New issue'),
            )
          : null,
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
                    'open': 'Open',
                    'closed': 'Resolved',
                    'all': 'All',
                  }.entries)
                    Padding(
                      padding:
                          const EdgeInsets.only(right: 8, top: 6, bottom: 8),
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
                              icon: Icons.support_agent_outlined,
                              title: 'No issues here',
                              message: platform
                                  ? 'Issues raised by clients and providers appear here.'
                                  : 'Open an issue if something goes wrong with a booking.',
                              actionLabel: canReport ? 'Create an issue' : null,
                              onAction: canReport
                                  ? () async {
                                      await Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const CreateIssuePage(),
                                        ),
                                      );
                                      _load();
                                    }
                                  : null,
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
                              itemCount: _visible.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final issue = _visible[index];
                                return AppCard(
                                  onTap: () async {
                                    await Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => IssueDetailPage(
                                          issueId: issue['id'].toString(),
                                        ),
                                      ),
                                    );
                                    _load();
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              issue['title']?.toString() ??
                                                  'Issue',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          StatusPill.issue(
                                              issue['status']?.toString()),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${issue['type']?.toString() ?? 'General'} • ${relativeLabel(issue['created_at'])}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      if (platform &&
                                          issue['priority'] != null) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          'Priority: ${issue['priority']}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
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
