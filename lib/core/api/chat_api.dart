import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/logger.dart';
import '../models/chat_model.dart';

final chatApiProvider = Provider<ChatApi>(
  (ref) => ChatApi(Supabase.instance.client),
);

class ChatApi {
  final SupabaseClient _supabase;

  // Cloudinary configuration
  static const _cloudinaryCloudName = 'dinhytdqm';
  static const _cloudinaryUploadPreset = 'ml_default';
  static const _cloudinaryApiKey = '469711434959164';
  static const _cloudinaryUploadUrl =
      'https://api.cloudinary.com/v1_1/$_cloudinaryCloudName/image/upload';

  ChatApi(this._supabase);

  String? get currentUserId => _supabase.auth.currentUser?.id;

  // ---------------------------------------------------------------------------
  // REALTIME: Chat rooms stream (via chat_participants)
  // ---------------------------------------------------------------------------
  Stream<List<ChatRoom>> streamChats() {
    final userId = currentUserId;
    if (userId == null) {
      AppLogger.w('streamChats: No authenticated user');
      return Stream.value([]);
    }

    AppLogger.i('streamChats: Starting stream for user $userId');

    return _supabase
        .from('chat_participants')
        .stream(primaryKey: ['chat_id', 'user_id'])
        .eq('user_id', userId)
        .asyncMap((event) async {
          if (event.isEmpty) return [];

          final chatIds = event.map((e) => e['chat_id'] as String).toList();

          try {
            final chatsData = await _supabase
                .from('chats')
                .select('*, chat_participants(*, profiles(*, sellers!user_id(*))), products(*)')
                .inFilter('id', chatIds)
                .order('last_message_at', ascending: false);

            return (chatsData as List).map((chatJson) {
              var chat = _mapChatData(chatJson, userId);

              if (chat.productId != null &&
                  (chat.lastMessage == null || chat.lastMessage!.isEmpty)) {
                final product = chatJson['products'];
                if (product != null) {
                  chat = chat.copyWith(
                      lastMessage: 'Inquiry about: ${product['name']}');
                }
              }
              return chat;
            }).toList();
          } catch (e, st) {
            AppLogger.e('streamChats asyncMap error: $e', e, st);
            return [];
          }
        });
  }

  // ---------------------------------------------------------------------------
  // REALTIME: Messages stream for a given chat room
  // ---------------------------------------------------------------------------
  Stream<List<ChatMessage>> streamMessages(String chatId) {
    AppLogger.i('streamMessages: Starting stream for chat $chatId');
    return _supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('chat_id', chatId)
        .order('created_at', ascending: true)
        .map((data) {
          return data.map((json) => ChatMessage.fromJson(json)).toList();
        });
  }

  // ---------------------------------------------------------------------------
  // SEND MESSAGE with full updates to chats + chat_participants
  // ---------------------------------------------------------------------------
  Future<Map<String, dynamic>> sendMessage({
    required String chatId,
    required String content,
    String type = 'text',
    String? attachmentUrl,
  }) async {
    final userId = currentUserId;
    if (userId == null) return {'success': false, 'message': 'Not authenticated'};

    AppLogger.i('sendMessage: Sending $type to chat $chatId');

    try {
      final messageData = {
        'chat_id': chatId,
        'sender_id': userId,
        'content': content,
        'type': type,
        if (attachmentUrl != null) 'attachment_url': attachmentUrl,
      };

      await _supabase.from('messages').insert(messageData);

      // Update chats table with last message info
      final lastMessageText = type == 'text'
          ? content
          : (type == 'image' ? 'Sent an image' : 'Sent a file');
      await _supabase.from('chats').update({
        'last_message': lastMessageText,
        'last_message_type': type,
        'last_message_attachment_url': attachmentUrl,
        'last_message_at': DateTime.now().toIso8601String(),
      }).eq('id', chatId);

      // Increment unread_count for all OTHER participants
      await _supabase.rpc('increment_unread', params: {
        'p_chat_id': chatId,
        'p_exclude_user_id': userId,
      });

      AppLogger.d('sendMessage: Insert + chat update successful');
      return {'success': true};
    } catch (e, st) {
      AppLogger.e('sendMessage error: $e', e, st);
      return {'success': false, 'message': e.toString()};
    }
  }

  // ---------------------------------------------------------------------------
  // Upload image to Cloudinary
  // ---------------------------------------------------------------------------
  Future<String?> uploadToCloudinary(String filePath, {Uint8List? bytes}) async {
    try {
      AppLogger.i('uploadToCloudinary: Uploading file $filePath');
      final request = http.MultipartRequest('POST', Uri.parse(_cloudinaryUploadUrl));
      request.fields['upload_preset'] = _cloudinaryUploadPreset;
      request.fields['api_key'] = _cloudinaryApiKey;

      if (bytes != null) {
        request.files.add(http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: filePath.split('/').last,
        ));
      } else {
        request.files.add(await http.MultipartFile.fromPath('file', filePath));
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = jsonDecode(responseBody);
        final resultUrl = data['secure_url'];
        AppLogger.i('uploadToCloudinary: Success -> $resultUrl');
        return resultUrl;
      } else {
        AppLogger.e('uploadToCloudinary: Failed (${response.statusCode}) -> $responseBody');
        return null;
      }
    } catch (e, st) {
      AppLogger.e('uploadToCloudinary exception: $e', e, st);
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Create or get chat room
  // ---------------------------------------------------------------------------
  Future<ChatRoom?> getOrCreateChat(String otherUserId, {String? productId}) async {
    final myId = currentUserId;
    if (myId == null) return null;

    AppLogger.i('getOrCreateChat: Between $myId and $otherUserId (Prod: $productId)');

    try {
      final response = await _supabase.rpc('get_common_chat', params: {
        'user1': myId,
        'user2': otherUserId,
        'prod_id': productId,
      });

      if (response != null) {
        AppLogger.d('getOrCreateChat: Found existing chat $response');

        if (productId != null) {
          await _supabase
              .from('chats')
              .update({'product_id': productId})
              .eq('id', response);
        }

        final chatData = await _supabase
            .from('chats')
            .select('*, chat_participants(*, profiles(*, sellers!user_id(*))), products(*)')
            .eq('id', response)
            .single();

        return _mapChatData(chatData, myId);
      }

      AppLogger.d('getOrCreateChat: Creating new chat');
      final newChatData = await _supabase
          .from('chats')
          .insert({
            if (productId != null) 'product_id': productId,
          })
          .select()
          .single();

      final chatId = newChatData['id'];

      await _supabase.from('chat_participants').insert([
        {'chat_id': chatId, 'user_id': myId},
        {'chat_id': chatId, 'user_id': otherUserId},
      ]);

      final chatData = await _supabase
          .from('chats')
          .select('*, chat_participants(*, profiles(*, sellers!user_id(*))), products(*)')
          .eq('id', chatId)
          .single();

      AppLogger.i('getOrCreateChat: Successfully created chat $chatId');
      return _mapChatData(chatData, myId);
    } catch (e, st) {
      AppLogger.e('getOrCreateChat error: $e', e, st);
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Map raw join data to ChatRoom model
  // ---------------------------------------------------------------------------
  ChatRoom _mapChatData(Map<String, dynamic> chatJson, String userId) {
    var chat = ChatRoom.fromJson(chatJson);
    final participants = chatJson['chat_participants'] as List;
    final otherParticipant = participants.firstWhere(
      (p) => p['user_id'] != userId,
      orElse: () => null,
    );

    if (otherParticipant != null) {
      final profile = otherParticipant['profiles'];
      String name = 'Unknown';
      String? photo;

      if (profile != null) {
        final sellers = profile['sellers'] as List?;
        if (sellers != null && sellers.isNotEmpty) {
          final seller = sellers.first;
          name = seller['store_name'] ?? 'Unknown Pharmacy';
          photo = seller['store_logo'] ?? profile['profile_picture_url'];
        } else {
          final firstName = profile['first_name'];
          final lastName = profile['last_name'];
          if (firstName != null || lastName != null) {
            name = '${firstName ?? ''} ${lastName ?? ''}'.trim();
          } else {
            name = 'Unknown User';
          }
          photo = profile['profile_picture_url'];
        }
      }

      chat = chat.copyWith(
        participantIds: participants.map((p) => p['user_id'] as String).toList(),
        unreadCount: participants.firstWhere((p) => p['user_id'] == userId)['unread_count'] ?? 0,
        otherParticipantName: name.isEmpty ? 'Unknown' : name,
        otherParticipantPhoto: photo,
      );
    }

    final product = chatJson['products'];
    if (product != null) {
      chat = chat.copyWith(
        productName: product['name'],
        productPhoto: (product['images'] as List?)?.isNotEmpty == true ? product['images'][0] : null,
      );
    }

    return chat;
  }

  // ---------------------------------------------------------------------------
  // Mark messages as read
  // ---------------------------------------------------------------------------
  Future<void> markAsRead(String chatId) async {
    final userId = currentUserId;
    if (userId == null) return;

    try {
      await _supabase
          .from('messages')
          .update({'is_read': true, 'read_at': DateTime.now().toIso8601String()})
          .eq('chat_id', chatId)
          .neq('sender_id', userId);

      await _supabase
          .from('chat_participants')
          .update({'unread_count': 0, 'last_read_at': DateTime.now().toIso8601String()})
          .match({'chat_id': chatId, 'user_id': userId});
    } catch (e, st) {
      AppLogger.e('markAsRead error: $e', e, st);
    }
  }

  // ---------------------------------------------------------------------------
  // Total unread count stream (for badges)
  // ---------------------------------------------------------------------------
  Stream<int> streamTotalUnreadCount() {
    final userId = currentUserId;
    if (userId == null) return Stream.value(0);

    return _supabase
        .from('chat_participants')
        .stream(primaryKey: ['chat_id', 'user_id'])
        .eq('user_id', userId)
        .map((participants) {
          int total = 0;
          for (final p in participants) {
            total += (p['unread_count'] as int?) ?? 0;
          }
          return total;
        });
  }

  // ---------------------------------------------------------------------------
  // Typing indicators via Supabase Realtime broadcast
  // ---------------------------------------------------------------------------
  final Map<String, RealtimeChannel> _typingChannels = {};

  Stream<bool> streamTypingStatus(String chatId, String otherUserId) {
    final controller = StreamController<bool>.broadcast();
    final channel = _supabase.channel('typing-$chatId');

    channel.onBroadcast(
      event: 'typing',
      callback: (payload, [ref]) {
        final senderId = payload['user_id'] as String?;
        final isTyping = payload['is_typing'] as bool? ?? false;
        if (senderId == otherUserId && !controller.isClosed) {
          controller.add(isTyping);
        }
      },
    ).subscribe();

    _typingChannels[chatId] = channel;

    controller.onCancel = () {
      _typingChannels.remove(chatId);
      _supabase.removeChannel(channel);
    };

    return controller.stream;
  }

  Future<void> broadcastTyping(String chatId, bool isTyping) async {
    final userId = currentUserId;
    if (userId == null) return;

    try {
      RealtimeChannel channel;
      if (_typingChannels.containsKey(chatId)) {
        channel = _typingChannels[chatId]!;
      } else {
        channel = _supabase.channel('typing-$chatId');
        channel.subscribe();
        _typingChannels[chatId] = channel;
      }

      await channel.sendBroadcastMessage(
        event: 'typing',
        payload: {'user_id': userId, 'is_typing': isTyping},
      );
    } catch (e) {
      AppLogger.e('broadcastTyping error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Delete / Clear
  // ---------------------------------------------------------------------------
  Future<bool> deleteChat(String chatId) async {
    AppLogger.i('deleteChat: Request to delete chat $chatId');
    try {
      await _supabase.from('chats').delete().eq('id', chatId);
      AppLogger.i('deleteChat: Successfully deleted chat $chatId');
      return true;
    } catch (e, st) {
      AppLogger.e('deleteChat error: $e', e, st);
      return false;
    }
  }

  Future<bool> clearChatHistory(String chatId) async {
    AppLogger.i('clearChatHistory: Request to clear messages for chat $chatId');
    try {
      await _supabase.from('messages').delete().eq('chat_id', chatId);

      await _supabase.from('chats').update({
        'last_message': null,
        'last_message_at': DateTime.now().toIso8601String(),
        'last_message_type': 'text',
        'last_message_attachment_url': null,
      }).eq('id', chatId);

      AppLogger.i('clearChatHistory: Successfully cleared history for chat $chatId');
      return true;
    } catch (e, st) {
      AppLogger.e('clearChatHistory error: $e', e, st);
      return false;
    }
  }

  void dispose() {
    for (final channel in _typingChannels.values) {
      _supabase.removeChannel(channel);
    }
    _typingChannels.clear();
  }
}
