import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/chat_socket.dart';
import '../../main.dart';
import '../../widgets/common.dart';
import 'chat_thread_page.dart';
import 'chat_utils.dart';

class ConversationsPage extends StatefulWidget {
  const ConversationsPage({super.key});

  @override
  State<ConversationsPage> createState() => _ConversationsPageState();
}

class _ConversationsPageState extends State<ConversationsPage> {
  List<Map<String, dynamic>> _conversations = const [];
  bool _loading = true;
  bool _refreshing = false;
  String? _error;
  StreamSubscription<ChatEvent>? _events;

  @override
  void initState() {
    super.initState();
    ChatSocket.instance.connect();
    _events = ChatSocket.instance.events.listen(_onEvent);
    _load();
  }

  @override
  void dispose() {
    _events?.cancel();
    super.dispose();
  }

  void _onEvent(ChatEvent event) {
    if (!mounted) return;
    switch (event.name) {
      case 'message:new':
      case 'message:updated':
      case 'message:deleted':
      case 'conversation:read':
      case 'connect':
        _load(silent: true);
        break;
      default:
        break;
    }
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final conversations = await SbmsApi.conversations();
      if (!mounted) return;
      setState(() => _conversations = conversations);
    } catch (error) {
      if (mounted && !silent) setState(() => _error = describeError(error));
    } finally {
      if (mounted && !silent) setState(() => _loading = false);
    }
  }

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await _load(silent: true);
    if (mounted) setState(() => _refreshing = false);
  }

  Future<void> _open(Map<String, dynamic> conversation) async {
    final auth = AuthScope.of(context);
    final title = conversationTitle(conversation, auth.user!.id);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatThreadPage(
          conversationId: conversation['id'].toString(),
          conversation: conversation,
          title: title,
        ),
      ),
    );
    if (mounted) _load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refresh,
            icon: _refreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const LoadingView(label: 'Loading conversations…')
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _refresh,
                  child: _conversations.isEmpty
                      ? ListView(
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.5,
                              child: const EmptyState(
                                icon: Icons.chat_bubble_outline,
                                title: 'No conversations yet',
                                message:
                                    'Open a booking and tap Message to start chatting.',
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _conversations.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1, indent: 76),
                          itemBuilder: (context, index) =>
                              _ConversationTile(
                            conversation: _conversations[index],
                            onTap: () => _open(_conversations[index]),
                          ),
                        ),
                ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final Map<String, dynamic> conversation;
  final VoidCallback onTap;

  const _ConversationTile({required this.conversation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final user = AuthScope.of(context).user!;
    final title = conversationTitle(conversation, user.id);
    final unread = int.tryParse('${conversation['unread_count'] ?? 0}') ?? 0;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: AvatarCircle(name: title, size: 46),
      title: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            chatTimeLabel(
              conversation['last_message_at'] ?? conversation['created_at'],
            ),
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Row(
          children: [
            Expanded(
              child: Text(
                conversationPreview(conversation),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: unread > 0
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontWeight:
                      unread > 0 ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (unread > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  unread > 99 ? '99+' : '$unread',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
