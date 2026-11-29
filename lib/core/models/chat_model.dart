import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_model.freezed.dart';
part 'chat_model.g.dart';

@freezed
abstract class ChatRoom with _$ChatRoom {
  const factory ChatRoom({
    required String id,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    @JsonKey(name: 'last_message') String? lastMessage,
    @JsonKey(name: 'last_message_type') @Default('text') String lastMessageType,
    @JsonKey(name: 'last_message_attachment_url') String? lastMessageAttachmentUrl,
    @JsonKey(name: 'last_message_at') DateTime? lastMessageAt,
    @JsonKey(name: 'product_id') String? productId,
    @JsonKey(name: 'unread_count') @Default(0) int unreadCount,
    // These might come from a join or be populated separately
    @JsonKey(ignore: true) List<String>? participantIds,
    @JsonKey(ignore: true) String? otherParticipantName,
    @JsonKey(ignore: true) String? otherParticipantPhoto,
    @JsonKey(ignore: true) String? productName,
    @JsonKey(ignore: true) String? productPhoto,
    @JsonKey(ignore: true) @Default(false) bool isOnline,
  }) = _ChatRoom;

  factory ChatRoom.fromJson(Map<String, dynamic> json) => _$ChatRoomFromJson(json);
}

@freezed
abstract class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    required String id,
    @JsonKey(name: 'chat_id') required String chatId,
    @JsonKey(name: 'sender_id') required String senderId,
    required String content,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @Default(false) bool isRead,
    @Default('text') String type, // text, image, file
    @JsonKey(name: 'attachment_url') String? attachmentUrl,
  }) = _ChatMessage;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => _$ChatMessageFromJson(json);
}

