import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../widgets/common.dart';

class IssueDetailPage extends StatefulWidget {
  final String issueId;
  const IssueDetailPage({super.key, required this.issueId});

  @override
  State<IssueDetailPage> createState() => _IssueDetailPageState();
}

class _IssueDetailPageState extends State<IssueDetailPage> {
  Map<String, dynamic>? _issue;
  final _message = TextEditingController();
  bool _loading = true;
  bool _sending = false;
  bool _internal = false;
  String? _error;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _load();
    // Support replies are delivered through the issue thread rather than the
    // booking chat socket, so refresh the open ticket while it is visible.
    _refreshTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (mounted) _load(silent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _message.dispose();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final issue = await SbmsApi.issue(widget.issueId);
      if (!mounted) return;
      setState(() => _issue = issue);
    } catch (error) {
      if (mounted && !silent) setState(() => _error = describeError(error));
    } finally {
      if (mounted && !silent) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    try {
      await SbmsApi.addIssueMessage(widget.issueId, text, internal: _internal);
      _message.clear();
      await _load();
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _updateStatus() async {
    final issue = _issue!;
    const statuses = [
      'new',
      'in_review',
      'waiting_for_user',
      'escalated',
      'resolved',
      'dismissed',
      'closed',
      'reopened',
    ];
    const priorities = ['normal', 'high', 'urgent'];
    String status = issue['status']?.toString() ?? 'new';
    String priority = issue['priority']?.toString() ?? 'normal';

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                22,
                0,
                22,
                MediaQuery.of(sheetContext).viewInsets.bottom + 26,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Update issue',
                      style: Theme.of(sheetContext).textTheme.titleLarge),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: [
                      for (final value in statuses)
                        DropdownMenuItem(
                          value: value,
                          child: Text(IssueStatusLabel.of(value)),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setSheetState(() => status = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: priority,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: [
                      for (final value in priorities)
                        DropdownMenuItem(
                          value: value,
                          child: Text(value[0].toUpperCase() + value.substring(1)),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setSheetState(() => priority = value);
                    },
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: 'Save',
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      try {
                        await SbmsApi.updateIssue(
                          widget.issueId,
                          status: status,
                          priority: priority,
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
    final user = AuthScope.of(context).user!;
    final platform = user.isSupport || user.isAdministrator;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Issue'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : _buildBody(user, platform),
      bottomNavigationBar: _issue == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _message,
                      minLines: 1,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: platform && _internal
                            ? 'Internal note'
                            : 'Write a reply',
                        suffixIcon: platform
                            ? IconButton(
                                tooltip: 'Internal note',
                                onPressed: () =>
                                    setState(() => _internal = !_internal),
                                icon: Icon(
                                  _internal
                                      ? Icons.lock
                                      : Icons.lock_open_outlined,
                                  size: 20,
                                  color: _internal
                                      ? AppColors.warning
                                      : AppColors.textSecondary,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildBody(dynamic user, bool platform) {
    final issue = _issue!;
    final messages = (issue['messages'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    final reporter = issue['reporter_id'] == user.id;
    final status = issue['status']?.toString();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      issue['title']?.toString() ?? 'Issue',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  StatusPill.issue(status),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                children: [
                  Text(
                    'Type: ${issue['type']?.toString() ?? 'general'}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    'Priority: ${issue['priority']?.toString() ?? 'normal'}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    relativeLabel(issue['created_at']),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              if (platform) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _updateStatus,
                  icon: const Icon(Icons.tune, size: 18),
                  label: const Text('Update status and priority'),
                ),
              ],
              if (reporter) ...[
                const SizedBox(height: 8),
                if (!['closed', 'resolved'].contains(status))
                  TextButton.icon(
                    onPressed: () async {
                      try {
                        await SbmsApi.closeIssue(widget.issueId);
                        await _load();
                      } catch (error) {
                        if (mounted) showActionError(context, error);
                      }
                    },
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Close issue'),
                  )
                else
                  TextButton.icon(
                    onPressed: () async {
                      try {
                        await SbmsApi.reopenIssue(widget.issueId);
                        await _load();
                      } catch (error) {
                        if (mounted) showActionError(context, error);
                      }
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reopen issue'),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeading('Conversation'),
        if (messages.isEmpty)
          const AppCard(
            child: Text(
              'No replies yet. Support will respond in this thread.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          )
        else
          for (final message in messages)
            _MessageBubble(message: message, mine: message['sender_id'] == user.id),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final Map<String, dynamic> message;
  final bool mine;

  const _MessageBubble({required this.message, required this.mine});

  @override
  Widget build(BuildContext context) {
    final internal = message['is_internal'] == 1 || message['is_internal'] == true;
    final alignment = mine ? Alignment.centerRight : Alignment.centerLeft;
    final background = internal
        ? AppColors.warning.withValues(alpha: 0.12)
        : mine
            ? AppColors.primary
            : Colors.white;
    final color = mine && !internal ? Colors.white : AppColors.textPrimary;

    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(mine ? 16 : 4),
            bottomRight: Radius.circular(mine ? 4 : 16),
          ),
          border: Border.all(
            color: internal ? AppColors.warning : AppColors.cardBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (internal)
              const Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Text(
                  'Internal note',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warning,
                  ),
                ),
              ),
            Text(
              message['content']?.toString() ?? '',
              style: TextStyle(color: color, height: 1.4, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              relativeLabel(message['created_at']),
              style: TextStyle(
                fontSize: 10.5,
                color: color.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
