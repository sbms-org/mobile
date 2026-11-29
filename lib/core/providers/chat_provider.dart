import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_model.dart';
import '../api/chat_api.dart';

// ---------------------------------------------------------------------------
// Core chat streams
// ---------------------------------------------------------------------------

/// Stream of all chat rooms for the current user (realtime via Supabase)
final chatRoomsStreamProvider = StreamProvider<List<ChatRoom>>((ref) {
  return ref.watch(chatApiProvider).streamChats();
});

/// Stream of messages for a given chat room (realtime via Supabase)
final chatMessagesStreamProvider =
    StreamProvider.family<List<ChatMessage>, String>((ref, chatId) {
  return ref.watch(chatApiProvider).streamMessages(chatId);
});

/// Total unread count across all chats (for badges)
final totalUnreadCountProvider = StreamProvider<int>((ref) {
  return ref.watch(chatApiProvider).streamTotalUnreadCount();
});

// ---------------------------------------------------------------------------
// Typing indicators
// ---------------------------------------------------------------------------

/// Typing indicator provider for a specific chat room
final typingStatusProvider =
    StreamProvider.family<bool, ({String chatId, String otherUserId})>(
        (ref, params) {
  return ref.watch(chatApiProvider).streamTypingStatus(
        params.chatId,
        params.otherUserId,
      );
});

// ---------------------------------------------------------------------------
// Send message helpers
// ---------------------------------------------------------------------------

final isSendingProvider = Provider<bool>((ref) => false);

// ---------------------------------------------------------------------------
// Backward-compatible aliases
// ---------------------------------------------------------------------------
final chatsProvider = chatRoomsStreamProvider;
final messagesProvider = chatMessagesStreamProvider;
