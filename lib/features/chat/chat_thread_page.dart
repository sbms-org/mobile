import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/chat_socket.dart';
import '../../main.dart';
import '../../widgets/common.dart';
import 'chat_utils.dart';

const int _pageSize = 30;

class ChatThreadPage extends StatefulWidget {
  final String conversationId;
  final Map<String, dynamic>? conversation;
  final String? title;

  const ChatThreadPage({
    super.key,
    required this.conversationId,
    this.conversation,
    this.title,
  });

  @override
  State<ChatThreadPage> createState() => _ChatThreadPageState();
}

class _ChatThreadPageState extends State<ChatThreadPage> {
  final TextEditingController _draft = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final Map<String, String> _typing = {};

  Map<String, dynamic>? _conversation;
  List<Map<String, dynamic>> _messages = const [];
  bool _loading = true;
  bool _loadingOlder = false;
  bool _hasMore = false;
  bool _sending = false;
  bool _connected = false;
  String? _error;
  StreamSubscription<ChatEvent>? _events;
  Timer? _typingTimer;
  Timer? _readTimer;
  Timer? _stopTypingTimer;
  bool _typingSent = false;

  String get _conversationId => widget.conversationId;

  @override
  void initState() {
    super.initState();
    _conversation = widget.conversation;
    ChatSocket.instance.connect();
    _connected = ChatSocket.instance.connected.value;
    _events = ChatSocket.instance.events.listen(_onEvent);
    ChatSocket.instance.connected.addListener(_onConnectionChanged);
    _load();
  }

  @override
  void dispose() {
    _events?.cancel();
    ChatSocket.instance.connected.removeListener(_onConnectionChanged);
    ChatSocket.instance.leave(_conversationId);
    ChatSocket.instance.typing(_conversationId, false);
    _typingTimer?.cancel();
    _readTimer?.cancel();
    _stopTypingTimer?.cancel();
    _draft.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onConnectionChanged() {
    if (!mounted) return;
    setState(() => _connected = ChatSocket.instance.connected.value);
  }

  void _onEvent(ChatEvent event) {
    if (!mounted) return;
    final data = event.map;
    switch (event.name) {
      case 'connect':
        setState(() => _connected = true);
        ChatSocket.instance.join(_conversationId);
        _resync();
        break;
      case 'disconnect':
        setState(() => _connected = false);
        break;
      case 'message:new':
        if (data['conversation_id']?.toString() != _conversationId) return;
        final mine = data['sender_id']?.toString() ==
            AuthScope.of(context).user?.id;
        setState(() {
          _messages = mergeChatMessages(_messages, [data]);
        });
        if (!mine) _scheduleRead();
        _scrollToBottomIfNear();
        break;
      case 'message:updated':
        if (data['conversation_id']?.toString() != _conversationId) return;
        setState(() {
          _messages = _messages
              .map((message) => message['id'] == data['id']
                  ? {...message, ...data}
                  : message)
              .toList();
        });
        break;
      case 'message:deleted':
        if (data['conversation_id']?.toString() != _conversationId) return;
        setState(() {
          _messages = _messages
              .map((message) => message['id'] == data['id']
                  ? {
                      ...message,
                      'deleted': true,
                      'content': null,
                      'media_url': null,
                    }
                  : message)
              .toList();
        });
        break;
      case 'conversation:read':
        if (data['conversation_id']?.toString() != _conversationId) return;
        final userId = data['user_id']?.toString();
        final readAt = data['last_read_at']?.toString();
        if (userId == null || readAt == null) return;
        setState(() {
          _conversation = {
            ...?_conversation,
            'participants': [
              for (final participant
                  in ((_conversation?['participants'] as List?) ?? const []))
                if (participant is Map &&
                    participant['user_id']?.toString() == userId)
                  {...participant, 'last_read_at': readAt}
                else
                  participant,
            ],
          };
        });
        break;
      case 'typing':
        if (data['conversation_id']?.toString() != _conversationId) return;
        final userId = data['user_id']?.toString();
        if (userId == null) return;
        final name = participantName(_conversation, userId) ?? 'Someone';
        setState(() {
          if (data['is_typing'] == true) {
            _typing[userId] = name;
          } else {
            _typing.remove(userId);
          }
        });
        if (data['is_typing'] == true) {
          _typingTimer?.cancel();
          _typingTimer = Timer(const Duration(seconds: 4), () {
            if (mounted) setState(() => _typing.remove(userId));
          });
        }
        break;
      default:
        break;
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        SbmsApi.conversation(_conversationId),
        SbmsApi.messagePage(_conversationId, limit: _pageSize),
      ]);
      if (!mounted) return;
      final conversation = results[0];
      final page = results[1];
      final items = (page['items'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
      setState(() {
        _conversation = conversation;
        _messages = mergeChatMessages(const [], items);
        _hasMore = page['has_more'] == true;
      });
      ChatSocket.instance.join(_conversationId);
      _markRead();
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _scrollToBottom(animate: false));
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resync() async {
    if (_loading) return;
    try {
      final page = await SbmsApi.messagePage(_conversationId, limit: _pageSize);
      if (!mounted) return;
      final items = (page['items'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
      setState(() {
        _messages = mergeChatMessages(_messages, items);
      });
      _scrollToBottomIfNear();
    } catch (_) {
      // Reconnect resync is best effort; the list still renders.
    }
  }

  Future<void> _markRead() async {
    try {
      await SbmsApi.markConversationRead(_conversationId);
    } catch (_) {
      // Read receipts are best effort.
    }
  }

  void _scheduleRead() {
    _readTimer?.cancel();
    _readTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) _markRead();
    });
  }

  Future<void> _loadOlder() async {
    if (_loadingOlder || !_hasMore || _messages.isEmpty) return;
    setState(() => _loadingOlder = true);
    final before = _scroll.hasClients ? _scroll.position.maxScrollExtent : 0.0;
    try {
      final page = await SbmsApi.messagePage(
        _conversationId,
        beforeId: _messages.first['id']?.toString(),
        limit: _pageSize,
      );
      if (!mounted) return;
      final items = (page['items'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
      setState(() {
        _messages = mergeChatMessages(_messages, items);
        _hasMore = page['has_more'] == true;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scroll.hasClients) return;
        final delta = _scroll.position.maxScrollExtent - before;
        _scroll.jumpTo((_scroll.position.pixels + delta).clamp(
          0.0,
          _scroll.position.maxScrollExtent,
        ));
      });
    } catch (error) {
      if (mounted) showAppSnack(context, describeError(error), error: true);
    } finally {
      if (mounted) setState(() => _loadingOlder = false);
    }
  }

  bool get _nearBottom {
    if (!_scroll.hasClients) return true;
    return _scroll.position.maxScrollExtent - _scroll.position.pixels < 200;
  }

  void _scrollToBottomIfNear() {
    if (!_nearBottom) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom(animate: true);
    });
  }

  void _scrollToBottom({required bool animate}) {
    if (!_scroll.hasClients) return;
    final target = _scroll.position.maxScrollExtent;
    if (animate) {
      _scroll.animateTo(
        target,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    } else {
      _scroll.jumpTo(target);
    }
  }

  void _onDraftChanged(String value) {
    if (value.trim().isEmpty) {
      _stopTyping();
      return;
    }
    if (!_typingSent) {
      _typingSent = true;
      ChatSocket.instance.typing(_conversationId, true);
    }
    _stopTypingTimer?.cancel();
    _stopTypingTimer = Timer(const Duration(milliseconds: 2500), _stopTyping);
  }

  void _stopTyping() {
    _stopTypingTimer?.cancel();
    if (_typingSent) {
      _typingSent = false;
      ChatSocket.instance.typing(_conversationId, false);
    }
  }

  Future<void> _send() async {
    final content = _draft.text.trim();
    if (content.isEmpty || _sending) return;
    final user = AuthScope.of(context).user!;
    final clientId = '${DateTime.now().microsecondsSinceEpoch}-$content'.hashCode
        .toRadixString(16);
    setState(() {
      _sending = true;
      _draft.clear();
      _messages = mergeChatMessages(_messages, [
        {
          'id': 'local-$clientId',
          'client_id': clientId,
          'conversation_id': _conversationId,
          'sender_id': user.id,
          'content': content,
          'created_at': DateTime.now().toUtc().toIso8601String(),
          'pending': true,
        },
      ]);
    });
    _stopTyping();
    _scrollToBottomIfNear();

    Map<String, dynamic>? saved;
    final response = await ChatSocket.instance.request('message:send', {
      'conversation_id': _conversationId,
      'content': content,
      'client_id': clientId,
    });
    if (response != null && response['ok'] == true) {
      final message = response['message'];
      if (message is Map) saved = Map<String, dynamic>.from(message);
    } else if (response?['error'] != null) {
      if (!mounted) return;
      final error = response!['error'];
      final message = error is Map ? error['message']?.toString() : null;
      setState(() {
        _messages = _messages
            .where((item) => item['client_id'] != clientId)
            .toList();
        _sending = false;
        _draft.text = content;
      });
      showAppSnack(context, message ?? 'Message could not be sent', error: true);
      return;
    } else {
      try {
        saved = await SbmsApi.sendMessage(_conversationId, content: content);
      } catch (error) {
        if (!mounted) return;
        setState(() {
          _messages = _messages
              .where((message) => message['client_id'] != clientId)
              .toList();
          _sending = false;
          _draft.text = content;
        });
        showAppSnack(context, describeError(error), error: true);
        return;
      }
    }

    if (saved != null) {
      final confirmed = {
        ...saved,
        'client_id': saved['client_id'] ?? clientId,
      };
      if (mounted) {
        setState(() {
          _messages = mergeChatMessages(_messages, [confirmed]);
        });
        _scrollToBottomIfNear();
      }
    }
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _edit(Map<String, dynamic> message) async {
    final controller = TextEditingController(
      text: message['content']?.toString() ?? '',
    );
    final content = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit message'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 4,
          minLines: 2,
          maxLength: 4000,
          decoration: const InputDecoration(hintText: 'Message'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isNotEmpty) Navigator.pop(context, value);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (content == null || content.isEmpty) return;

    Map<String, dynamic>? saved;
    final response = await ChatSocket.instance.request('message:edit', {
      'conversation_id': _conversationId,
      'message_id': message['id'],
      'content': content,
    });
    if (response != null && response['ok'] == true) {
      final updated = response['message'];
      if (updated is Map) saved = Map<String, dynamic>.from(updated);
    } else if (response?['error'] != null) {
      if (!mounted) return;
      final error = response!['error'];
      final message = error is Map ? error['message']?.toString() : null;
      showAppSnack(context, message ?? 'Unable to edit the message', error: true);
      return;
    } else {
      try {
        saved = await SbmsApi.editMessage(
          _conversationId,
          message['id'].toString(),
          content,
        );
      } catch (error) {
        if (mounted) showAppSnack(context, describeError(error), error: true);
        return;
      }
    }
    if (saved != null && mounted) {
      setState(() {
        _messages = _messages
            .map((item) =>
                item['id'] == message['id'] ? {...item, ...saved!} : item)
            .toList();
      });
    }
  }

  Future<void> _delete(Map<String, dynamic> message) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete message?'),
        content: const Text(
          'The message will be removed for everyone in this conversation.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final response = await ChatSocket.instance.request('message:delete', {
      'conversation_id': _conversationId,
      'message_id': message['id'],
    });
    if (response?['error'] != null) {
      if (!mounted) return;
      final error = response!['error'];
      final message = error is Map ? error['message']?.toString() : null;
      showAppSnack(
        context,
        message ?? 'Unable to delete the message',
        error: true,
      );
      return;
    }
    if (response == null || response['ok'] != true) {
      try {
        await SbmsApi.deleteMessage(
          _conversationId,
          message['id'].toString(),
        );
      } catch (error) {
        if (mounted) showAppSnack(context, describeError(error), error: true);
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      _messages = _messages
          .map((item) => item['id'] == message['id']
              ? {
                  ...item,
                  'deleted': true,
                  'content': null,
                  'media_url': null,
                }
              : item)
          .toList();
    });
  }

  void _showMessageActions(Map<String, dynamic> message) {
    if (message['deleted'] == true || message['pending'] == true) return;
    final user = AuthScope.of(context).user!;
    if (message['sender_id']?.toString() != user.id) return;
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                _edit(message);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: const Text(
                'Delete',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () {
                Navigator.pop(context);
                _delete(message);
              },
            ),
          ],
        ),
      ),
    );
  }

  String get _title {
    if (widget.title != null && widget.title!.isNotEmpty) return widget.title!;
    final user = AuthScope.of(context).user!;
    return conversationTitle(_conversation ?? const {}, user.id);
  }

  double _lastReadByOthers() {
    final user = AuthScope.of(context).user!;
    var latest = 0;
    for (final participant
        in ((_conversation?['participants'] as List?) ?? const [])) {
      if (participant is! Map) continue;
      if (participant['user_id']?.toString() == user.id) continue;
      final at = DateTime.tryParse(
        participant['last_read_at']?.toString() ?? '',
      )?.millisecondsSinceEpoch;
      if (at != null && at > latest) latest = at;
    }
    return latest.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final typingNames = _typing.values.toList();
    final subtitle = typingNames.isNotEmpty
        ? '${typingNames.join(', ')} typing…'
        : _connected
            ? null
            : 'Reconnecting…';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_title, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (subtitle != null)
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11.5),
              ),
          ],
        ),
      ),
      body: _loading
          ? const LoadingView(label: 'Loading messages…')
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : Column(
                  children: [
                    Expanded(child: _buildMessages()),
                    _buildComposer(),
                  ],
                ),
    );
  }

  Widget _buildMessages() {
    if (_messages.isEmpty) {
      return const EmptyState(
        icon: Icons.chat_bubble_outline,
        title: 'No messages yet',
        message: 'Say hello to start the conversation.',
      );
    }
    final user = AuthScope.of(context).user!;
    final lastRead = _lastReadByOthers();
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      itemCount: _messages.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (_hasMore && index == 0) {
          return Center(
            child: TextButton(
              onPressed: _loadingOlder ? null : _loadOlder,
              child: Text(
                _loadingOlder ? 'Loading…' : 'Load earlier messages',
              ),
            ),
          );
        }
        final message = _messages[_hasMore ? index - 1 : index];
        final mine = message['sender_id']?.toString() == user.id;
        final previousIndex = (_hasMore ? index - 1 : index) - 1;
        final previous =
            previousIndex >= 0 ? _messages[previousIndex] : null;
        final showName =
            !mine && previous?['sender_id'] != message['sender_id'];
        final sender = mine
            ? 'You'
            : participantName(_conversation, message['sender_id']?.toString() ?? '') ??
                'Participant';
        final createdAt = DateTime.tryParse(
          message['created_at']?.toString() ?? '',
        )?.millisecondsSinceEpoch;
        final read = mine &&
            createdAt != null &&
            lastRead > 0 &&
            lastRead >= createdAt;
        return _MessageBubble(
          message: message,
          mine: mine,
          sender: sender,
          showName: showName,
          read: read,
          onLongPress: () => _showMessageActions(message),
        );
      },
    );
  }

  Widget _buildComposer() {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.divider),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _draft,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.newline,
                onChanged: _onDraftChanged,
                decoration: const InputDecoration(
                  hintText: 'Write a message…',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 46,
            height: 46,
            child: FilledButton(
              onPressed: _sending ? null : _send,
              style: FilledButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: const CircleBorder(),
              ),
              child: _sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final Map<String, dynamic> message;
  final bool mine;
  final String sender;
  final bool showName;
  final bool read;
  final VoidCallback onLongPress;

  const _MessageBubble({
    required this.message,
    required this.mine,
    required this.sender,
    required this.showName,
    required this.read,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final deleted = message['deleted'] == true;
    final pending = message['pending'] == true;
    final mediaUrl = message['media_url']?.toString();
    final contentType = message['media_type']?.toString();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment:
            mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: GestureDetector(
              onLongPress: onLongPress,
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.78,
                ),
                padding: const EdgeInsets.fromLTRB(14, 9, 14, 7),
                decoration: BoxDecoration(
                  color: mine ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(mine ? 16 : 4),
                    bottomRight: Radius.circular(mine ? 4 : 16),
                  ),
                  border: mine
                      ? null
                      : Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showName)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          sender,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    if (deleted)
                      Text(
                        'Message deleted',
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 13.5,
                          color: mine
                              ? Colors.white70
                              : AppColors.textSecondary,
                        ),
                      )
                    else ...[
                      if (mediaUrl != null && mediaUrl.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: (message['content']?.toString().isNotEmpty ??
                                    false)
                                ? 8
                                : 0,
                          ),
                          child: contentType == 'video'
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.videocam_outlined,
                                      size: 18,
                                      color: mine
                                          ? Colors.white
                                          : AppColors.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Video attachment',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: mine
                                            ? Colors.white
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    mediaUrl,
                                    width: 220,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Text(
                                      'Attachment',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: mine
                                            ? Colors.white
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      if (message['content']?.toString().isNotEmpty ?? false)
                        Text(
                          message['content'].toString(),
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.3,
                            color: mine ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                    ],
                    const SizedBox(height: 3),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          chatTimeLabel(message['created_at']),
                          style: TextStyle(
                            fontSize: 10.5,
                            color: mine
                                ? Colors.white70
                                : AppColors.textSecondary,
                          ),
                        ),
                        if (message['edited_at'] != null)
                          Text(
                            ' · edited',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: mine
                                  ? Colors.white70
                                  : AppColors.textSecondary,
                            ),
                          ),
                        if (mine && !deleted) ...[
                          const SizedBox(width: 4),
                          if (pending)
                            Icon(
                              Icons.schedule,
                              size: 12,
                              color: Colors.white.withValues(alpha: 0.8),
                            )
                          else
                            Icon(
                              read ? Icons.done_all : Icons.done,
                              size: 14,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
