// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChatRoom _$ChatRoomFromJson(Map<String, dynamic> json) => _ChatRoom(
  id: json['id'] as String,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  lastMessage: json['last_message'] as String?,
  lastMessageType: json['last_message_type'] as String? ?? 'text',
  lastMessageAttachmentUrl: json['last_message_attachment_url'] as String?,
  lastMessageAt: json['last_message_at'] == null
      ? null
      : DateTime.parse(json['last_message_at'] as String),
  productId: json['product_id'] as String?,
  unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ChatRoomToJson(_ChatRoom instance) => <String, dynamic>{
  'id': instance.id,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
  'last_message': instance.lastMessage,
  'last_message_type': instance.lastMessageType,
  'last_message_attachment_url': instance.lastMessageAttachmentUrl,
  'last_message_at': instance.lastMessageAt?.toIso8601String(),
  'product_id': instance.productId,
  'unread_count': instance.unreadCount,
};

_ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) => _ChatMessage(
  id: json['id'] as String,
  chatId: json['chat_id'] as String,
  senderId: json['sender_id'] as String,
  content: json['content'] as String,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  isRead: json['isRead'] as bool? ?? false,
  type: json['type'] as String? ?? 'text',
  attachmentUrl: json['attachment_url'] as String?,
);

Map<String, dynamic> _$ChatMessageToJson(_ChatMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'chat_id': instance.chatId,
      'sender_id': instance.senderId,
      'content': instance.content,
      'created_at': instance.createdAt?.toIso8601String(),
      'isRead': instance.isRead,
      'type': instance.type,
      'attachment_url': instance.attachmentUrl,
    };
