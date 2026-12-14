import '../../core/utils/formatters.dart';

/// Merge two message lists by id, keeping the newest version of every row and
/// dropping optimistic rows once the server has confirmed their `client_id`.
List<Map<String, dynamic>> mergeChatMessages(
  List<Map<String, dynamic>> current,
  List<Map<String, dynamic>> incoming,
) {
  final confirmed = incoming
      .map((message) => message['client_id']?.toString())
      .whereType<String>()
      .toSet();
  final byId = <String, Map<String, dynamic>>{};
  for (final message in current) {
    final id = message['id']?.toString();
    if (id == null || id.isEmpty) continue;
    final clientId = message['client_id']?.toString();
    if (message['pending'] == true && clientId != null && confirmed.contains(clientId)) {
      continue;
    }
    byId[id] = {...?byId[id], ...message};
  }
  for (final message in incoming) {
    final id = message['id']?.toString();
    if (id == null || id.isEmpty) continue;
    byId[id] = {...?byId[id], ...message};
  }
  final merged = byId.values.toList();
  merged.sort((a, b) {
    final at = DateTime.tryParse(a['created_at']?.toString() ?? '');
    final bt = DateTime.tryParse(b['created_at']?.toString() ?? '');
    final compare = (at ?? DateTime(0)).compareTo(bt ?? DateTime(0));
    if (compare != 0) return compare;
    return (a['id']?.toString() ?? '').compareTo(b['id']?.toString() ?? '');
  });
  return merged;
}

/// A readable name for a conversation from the current user's perspective.
String conversationTitle(Map<String, dynamic> conversation, String userId) {
  final participants = conversation['participants'];
  final others = <String>[];
  if (participants is List) {
    for (final participant in participants.whereType<Map>()) {
      if (participant['user_id']?.toString() == userId) continue;
      final name = participant['full_name']?.toString();
      if (name != null && name.trim().isNotEmpty) others.add(name);
    }
  }
  if (others.isNotEmpty) return others.join(', ');
  switch (conversation['type']?.toString()) {
    case 'support':
      return 'Support conversation';
    case 'broadcast':
      return 'Broadcast';
    default:
      return 'Booking conversation';
  }
}

String? participantName(Map<String, dynamic>? conversation, String userId) {
  final participants = conversation?['participants'];
  if (participants is List) {
    for (final participant in participants.whereType<Map>()) {
      if (participant['user_id']?.toString() == userId) {
        return participant['full_name']?.toString();
      }
    }
  }
  return null;
}

String chatTimeLabel(dynamic value) {
  final date = DateTime.tryParse(value?.toString() ?? '');
  if (date == null) return '';
  final local = date.toLocal();
  final now = DateTime.now();
  final sameDay = local.year == now.year &&
      local.month == now.month &&
      local.day == now.day;
  return sameDay ? timeLabel(value) : dateLabel(value);
}

String conversationPreview(Map<String, dynamic> conversation) {
  final preview = conversation['last_message_preview']?.toString();
  if (preview != null && preview.isNotEmpty) return preview;
  return 'No messages yet';
}
