// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChatRoom {

 String get id;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;@JsonKey(name: 'last_message') String? get lastMessage;@JsonKey(name: 'last_message_type') String get lastMessageType;@JsonKey(name: 'last_message_attachment_url') String? get lastMessageAttachmentUrl;@JsonKey(name: 'last_message_at') DateTime? get lastMessageAt;@JsonKey(name: 'product_id') String? get productId;@JsonKey(name: 'unread_count') int get unreadCount;// These might come from a join or be populated separately
@JsonKey(ignore: true) List<String>? get participantIds;@JsonKey(ignore: true) String? get otherParticipantName;@JsonKey(ignore: true) String? get otherParticipantPhoto;@JsonKey(ignore: true) String? get productName;@JsonKey(ignore: true) String? get productPhoto;@JsonKey(ignore: true) bool get isOnline;
/// Create a copy of ChatRoom
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatRoomCopyWith<ChatRoom> get copyWith => _$ChatRoomCopyWithImpl<ChatRoom>(this as ChatRoom, _$identity);

  /// Serializes this ChatRoom to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatRoom&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage)&&(identical(other.lastMessageType, lastMessageType) || other.lastMessageType == lastMessageType)&&(identical(other.lastMessageAttachmentUrl, lastMessageAttachmentUrl) || other.lastMessageAttachmentUrl == lastMessageAttachmentUrl)&&(identical(other.lastMessageAt, lastMessageAt) || other.lastMessageAt == lastMessageAt)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&const DeepCollectionEquality().equals(other.participantIds, participantIds)&&(identical(other.otherParticipantName, otherParticipantName) || other.otherParticipantName == otherParticipantName)&&(identical(other.otherParticipantPhoto, otherParticipantPhoto) || other.otherParticipantPhoto == otherParticipantPhoto)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.productPhoto, productPhoto) || other.productPhoto == productPhoto)&&(identical(other.isOnline, isOnline) || other.isOnline == isOnline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,createdAt,updatedAt,lastMessage,lastMessageType,lastMessageAttachmentUrl,lastMessageAt,productId,unreadCount,const DeepCollectionEquality().hash(participantIds),otherParticipantName,otherParticipantPhoto,productName,productPhoto,isOnline);

@override
String toString() {
  return 'ChatRoom(id: $id, createdAt: $createdAt, updatedAt: $updatedAt, lastMessage: $lastMessage, lastMessageType: $lastMessageType, lastMessageAttachmentUrl: $lastMessageAttachmentUrl, lastMessageAt: $lastMessageAt, productId: $productId, unreadCount: $unreadCount, participantIds: $participantIds, otherParticipantName: $otherParticipantName, otherParticipantPhoto: $otherParticipantPhoto, productName: $productName, productPhoto: $productPhoto, isOnline: $isOnline)';
}


}

/// @nodoc
abstract mixin class $ChatRoomCopyWith<$Res>  {
  factory $ChatRoomCopyWith(ChatRoom value, $Res Function(ChatRoom) _then) = _$ChatRoomCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'last_message') String? lastMessage,@JsonKey(name: 'last_message_type') String lastMessageType,@JsonKey(name: 'last_message_attachment_url') String? lastMessageAttachmentUrl,@JsonKey(name: 'last_message_at') DateTime? lastMessageAt,@JsonKey(name: 'product_id') String? productId,@JsonKey(name: 'unread_count') int unreadCount,@JsonKey(ignore: true) List<String>? participantIds,@JsonKey(ignore: true) String? otherParticipantName,@JsonKey(ignore: true) String? otherParticipantPhoto,@JsonKey(ignore: true) String? productName,@JsonKey(ignore: true) String? productPhoto,@JsonKey(ignore: true) bool isOnline
});




}
/// @nodoc
class _$ChatRoomCopyWithImpl<$Res>
    implements $ChatRoomCopyWith<$Res> {
  _$ChatRoomCopyWithImpl(this._self, this._then);

  final ChatRoom _self;
  final $Res Function(ChatRoom) _then;

/// Create a copy of ChatRoom
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? lastMessage = freezed,Object? lastMessageType = null,Object? lastMessageAttachmentUrl = freezed,Object? lastMessageAt = freezed,Object? productId = freezed,Object? unreadCount = null,Object? participantIds = freezed,Object? otherParticipantName = freezed,Object? otherParticipantPhoto = freezed,Object? productName = freezed,Object? productPhoto = freezed,Object? isOnline = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as String?,lastMessageType: null == lastMessageType ? _self.lastMessageType : lastMessageType // ignore: cast_nullable_to_non_nullable
as String,lastMessageAttachmentUrl: freezed == lastMessageAttachmentUrl ? _self.lastMessageAttachmentUrl : lastMessageAttachmentUrl // ignore: cast_nullable_to_non_nullable
as String?,lastMessageAt: freezed == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as DateTime?,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,participantIds: freezed == participantIds ? _self.participantIds : participantIds // ignore: cast_nullable_to_non_nullable
as List<String>?,otherParticipantName: freezed == otherParticipantName ? _self.otherParticipantName : otherParticipantName // ignore: cast_nullable_to_non_nullable
as String?,otherParticipantPhoto: freezed == otherParticipantPhoto ? _self.otherParticipantPhoto : otherParticipantPhoto // ignore: cast_nullable_to_non_nullable
as String?,productName: freezed == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String?,productPhoto: freezed == productPhoto ? _self.productPhoto : productPhoto // ignore: cast_nullable_to_non_nullable
as String?,isOnline: null == isOnline ? _self.isOnline : isOnline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatRoom].
extension ChatRoomPatterns on ChatRoom {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatRoom value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatRoom() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatRoom value)  $default,){
final _that = this;
switch (_that) {
case _ChatRoom():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatRoom value)?  $default,){
final _that = this;
switch (_that) {
case _ChatRoom() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'last_message')  String? lastMessage, @JsonKey(name: 'last_message_type')  String lastMessageType, @JsonKey(name: 'last_message_attachment_url')  String? lastMessageAttachmentUrl, @JsonKey(name: 'last_message_at')  DateTime? lastMessageAt, @JsonKey(name: 'product_id')  String? productId, @JsonKey(name: 'unread_count')  int unreadCount, @JsonKey(ignore: true)  List<String>? participantIds, @JsonKey(ignore: true)  String? otherParticipantName, @JsonKey(ignore: true)  String? otherParticipantPhoto, @JsonKey(ignore: true)  String? productName, @JsonKey(ignore: true)  String? productPhoto, @JsonKey(ignore: true)  bool isOnline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatRoom() when $default != null:
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.lastMessage,_that.lastMessageType,_that.lastMessageAttachmentUrl,_that.lastMessageAt,_that.productId,_that.unreadCount,_that.participantIds,_that.otherParticipantName,_that.otherParticipantPhoto,_that.productName,_that.productPhoto,_that.isOnline);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'last_message')  String? lastMessage, @JsonKey(name: 'last_message_type')  String lastMessageType, @JsonKey(name: 'last_message_attachment_url')  String? lastMessageAttachmentUrl, @JsonKey(name: 'last_message_at')  DateTime? lastMessageAt, @JsonKey(name: 'product_id')  String? productId, @JsonKey(name: 'unread_count')  int unreadCount, @JsonKey(ignore: true)  List<String>? participantIds, @JsonKey(ignore: true)  String? otherParticipantName, @JsonKey(ignore: true)  String? otherParticipantPhoto, @JsonKey(ignore: true)  String? productName, @JsonKey(ignore: true)  String? productPhoto, @JsonKey(ignore: true)  bool isOnline)  $default,) {final _that = this;
switch (_that) {
case _ChatRoom():
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.lastMessage,_that.lastMessageType,_that.lastMessageAttachmentUrl,_that.lastMessageAt,_that.productId,_that.unreadCount,_that.participantIds,_that.otherParticipantName,_that.otherParticipantPhoto,_that.productName,_that.productPhoto,_that.isOnline);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt, @JsonKey(name: 'last_message')  String? lastMessage, @JsonKey(name: 'last_message_type')  String lastMessageType, @JsonKey(name: 'last_message_attachment_url')  String? lastMessageAttachmentUrl, @JsonKey(name: 'last_message_at')  DateTime? lastMessageAt, @JsonKey(name: 'product_id')  String? productId, @JsonKey(name: 'unread_count')  int unreadCount, @JsonKey(ignore: true)  List<String>? participantIds, @JsonKey(ignore: true)  String? otherParticipantName, @JsonKey(ignore: true)  String? otherParticipantPhoto, @JsonKey(ignore: true)  String? productName, @JsonKey(ignore: true)  String? productPhoto, @JsonKey(ignore: true)  bool isOnline)?  $default,) {final _that = this;
switch (_that) {
case _ChatRoom() when $default != null:
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.lastMessage,_that.lastMessageType,_that.lastMessageAttachmentUrl,_that.lastMessageAt,_that.productId,_that.unreadCount,_that.participantIds,_that.otherParticipantName,_that.otherParticipantPhoto,_that.productName,_that.productPhoto,_that.isOnline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatRoom implements ChatRoom {
  const _ChatRoom({required this.id, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'last_message') this.lastMessage, @JsonKey(name: 'last_message_type') this.lastMessageType = 'text', @JsonKey(name: 'last_message_attachment_url') this.lastMessageAttachmentUrl, @JsonKey(name: 'last_message_at') this.lastMessageAt, @JsonKey(name: 'product_id') this.productId, @JsonKey(name: 'unread_count') this.unreadCount = 0, @JsonKey(ignore: true) final  List<String>? participantIds, @JsonKey(ignore: true) this.otherParticipantName, @JsonKey(ignore: true) this.otherParticipantPhoto, @JsonKey(ignore: true) this.productName, @JsonKey(ignore: true) this.productPhoto, @JsonKey(ignore: true) this.isOnline = false}): _participantIds = participantIds;
  factory _ChatRoom.fromJson(Map<String, dynamic> json) => _$ChatRoomFromJson(json);

@override final  String id;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;
@override@JsonKey(name: 'last_message') final  String? lastMessage;
@override@JsonKey(name: 'last_message_type') final  String lastMessageType;
@override@JsonKey(name: 'last_message_attachment_url') final  String? lastMessageAttachmentUrl;
@override@JsonKey(name: 'last_message_at') final  DateTime? lastMessageAt;
@override@JsonKey(name: 'product_id') final  String? productId;
@override@JsonKey(name: 'unread_count') final  int unreadCount;
// These might come from a join or be populated separately
 final  List<String>? _participantIds;
// These might come from a join or be populated separately
@override@JsonKey(ignore: true) List<String>? get participantIds {
  final value = _participantIds;
  if (value == null) return null;
  if (_participantIds is EqualUnmodifiableListView) return _participantIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(ignore: true) final  String? otherParticipantName;
@override@JsonKey(ignore: true) final  String? otherParticipantPhoto;
@override@JsonKey(ignore: true) final  String? productName;
@override@JsonKey(ignore: true) final  String? productPhoto;
@override@JsonKey(ignore: true) final  bool isOnline;

/// Create a copy of ChatRoom
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatRoomCopyWith<_ChatRoom> get copyWith => __$ChatRoomCopyWithImpl<_ChatRoom>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatRoomToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatRoom&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage)&&(identical(other.lastMessageType, lastMessageType) || other.lastMessageType == lastMessageType)&&(identical(other.lastMessageAttachmentUrl, lastMessageAttachmentUrl) || other.lastMessageAttachmentUrl == lastMessageAttachmentUrl)&&(identical(other.lastMessageAt, lastMessageAt) || other.lastMessageAt == lastMessageAt)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&const DeepCollectionEquality().equals(other._participantIds, _participantIds)&&(identical(other.otherParticipantName, otherParticipantName) || other.otherParticipantName == otherParticipantName)&&(identical(other.otherParticipantPhoto, otherParticipantPhoto) || other.otherParticipantPhoto == otherParticipantPhoto)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.productPhoto, productPhoto) || other.productPhoto == productPhoto)&&(identical(other.isOnline, isOnline) || other.isOnline == isOnline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,createdAt,updatedAt,lastMessage,lastMessageType,lastMessageAttachmentUrl,lastMessageAt,productId,unreadCount,const DeepCollectionEquality().hash(_participantIds),otherParticipantName,otherParticipantPhoto,productName,productPhoto,isOnline);

@override
String toString() {
  return 'ChatRoom(id: $id, createdAt: $createdAt, updatedAt: $updatedAt, lastMessage: $lastMessage, lastMessageType: $lastMessageType, lastMessageAttachmentUrl: $lastMessageAttachmentUrl, lastMessageAt: $lastMessageAt, productId: $productId, unreadCount: $unreadCount, participantIds: $participantIds, otherParticipantName: $otherParticipantName, otherParticipantPhoto: $otherParticipantPhoto, productName: $productName, productPhoto: $productPhoto, isOnline: $isOnline)';
}


}

/// @nodoc
abstract mixin class _$ChatRoomCopyWith<$Res> implements $ChatRoomCopyWith<$Res> {
  factory _$ChatRoomCopyWith(_ChatRoom value, $Res Function(_ChatRoom) _then) = __$ChatRoomCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt,@JsonKey(name: 'last_message') String? lastMessage,@JsonKey(name: 'last_message_type') String lastMessageType,@JsonKey(name: 'last_message_attachment_url') String? lastMessageAttachmentUrl,@JsonKey(name: 'last_message_at') DateTime? lastMessageAt,@JsonKey(name: 'product_id') String? productId,@JsonKey(name: 'unread_count') int unreadCount,@JsonKey(ignore: true) List<String>? participantIds,@JsonKey(ignore: true) String? otherParticipantName,@JsonKey(ignore: true) String? otherParticipantPhoto,@JsonKey(ignore: true) String? productName,@JsonKey(ignore: true) String? productPhoto,@JsonKey(ignore: true) bool isOnline
});




}
/// @nodoc
class __$ChatRoomCopyWithImpl<$Res>
    implements _$ChatRoomCopyWith<$Res> {
  __$ChatRoomCopyWithImpl(this._self, this._then);

  final _ChatRoom _self;
  final $Res Function(_ChatRoom) _then;

/// Create a copy of ChatRoom
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? lastMessage = freezed,Object? lastMessageType = null,Object? lastMessageAttachmentUrl = freezed,Object? lastMessageAt = freezed,Object? productId = freezed,Object? unreadCount = null,Object? participantIds = freezed,Object? otherParticipantName = freezed,Object? otherParticipantPhoto = freezed,Object? productName = freezed,Object? productPhoto = freezed,Object? isOnline = null,}) {
  return _then(_ChatRoom(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as String?,lastMessageType: null == lastMessageType ? _self.lastMessageType : lastMessageType // ignore: cast_nullable_to_non_nullable
as String,lastMessageAttachmentUrl: freezed == lastMessageAttachmentUrl ? _self.lastMessageAttachmentUrl : lastMessageAttachmentUrl // ignore: cast_nullable_to_non_nullable
as String?,lastMessageAt: freezed == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as DateTime?,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,participantIds: freezed == participantIds ? _self._participantIds : participantIds // ignore: cast_nullable_to_non_nullable
as List<String>?,otherParticipantName: freezed == otherParticipantName ? _self.otherParticipantName : otherParticipantName // ignore: cast_nullable_to_non_nullable
as String?,otherParticipantPhoto: freezed == otherParticipantPhoto ? _self.otherParticipantPhoto : otherParticipantPhoto // ignore: cast_nullable_to_non_nullable
as String?,productName: freezed == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String?,productPhoto: freezed == productPhoto ? _self.productPhoto : productPhoto // ignore: cast_nullable_to_non_nullable
as String?,isOnline: null == isOnline ? _self.isOnline : isOnline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ChatMessage {

 String get id;@JsonKey(name: 'chat_id') String get chatId;@JsonKey(name: 'sender_id') String get senderId; String get content;@JsonKey(name: 'created_at') DateTime? get createdAt; bool get isRead; String get type;// text, image, file
@JsonKey(name: 'attachment_url') String? get attachmentUrl;
/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<ChatMessage> get copyWith => _$ChatMessageCopyWithImpl<ChatMessage>(this as ChatMessage, _$identity);

  /// Serializes this ChatMessage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.chatId, chatId) || other.chatId == chatId)&&(identical(other.senderId, senderId) || other.senderId == senderId)&&(identical(other.content, content) || other.content == content)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.isRead, isRead) || other.isRead == isRead)&&(identical(other.type, type) || other.type == type)&&(identical(other.attachmentUrl, attachmentUrl) || other.attachmentUrl == attachmentUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,chatId,senderId,content,createdAt,isRead,type,attachmentUrl);

@override
String toString() {
  return 'ChatMessage(id: $id, chatId: $chatId, senderId: $senderId, content: $content, createdAt: $createdAt, isRead: $isRead, type: $type, attachmentUrl: $attachmentUrl)';
}


}

/// @nodoc
abstract mixin class $ChatMessageCopyWith<$Res>  {
  factory $ChatMessageCopyWith(ChatMessage value, $Res Function(ChatMessage) _then) = _$ChatMessageCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'chat_id') String chatId,@JsonKey(name: 'sender_id') String senderId, String content,@JsonKey(name: 'created_at') DateTime? createdAt, bool isRead, String type,@JsonKey(name: 'attachment_url') String? attachmentUrl
});




}
/// @nodoc
class _$ChatMessageCopyWithImpl<$Res>
    implements $ChatMessageCopyWith<$Res> {
  _$ChatMessageCopyWithImpl(this._self, this._then);

  final ChatMessage _self;
  final $Res Function(ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? chatId = null,Object? senderId = null,Object? content = null,Object? createdAt = freezed,Object? isRead = null,Object? type = null,Object? attachmentUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,chatId: null == chatId ? _self.chatId : chatId // ignore: cast_nullable_to_non_nullable
as String,senderId: null == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,attachmentUrl: freezed == attachmentUrl ? _self.attachmentUrl : attachmentUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatMessage].
extension ChatMessagePatterns on ChatMessage {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessage value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessage():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessage value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'chat_id')  String chatId, @JsonKey(name: 'sender_id')  String senderId,  String content, @JsonKey(name: 'created_at')  DateTime? createdAt,  bool isRead,  String type, @JsonKey(name: 'attachment_url')  String? attachmentUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.chatId,_that.senderId,_that.content,_that.createdAt,_that.isRead,_that.type,_that.attachmentUrl);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'chat_id')  String chatId, @JsonKey(name: 'sender_id')  String senderId,  String content, @JsonKey(name: 'created_at')  DateTime? createdAt,  bool isRead,  String type, @JsonKey(name: 'attachment_url')  String? attachmentUrl)  $default,) {final _that = this;
switch (_that) {
case _ChatMessage():
return $default(_that.id,_that.chatId,_that.senderId,_that.content,_that.createdAt,_that.isRead,_that.type,_that.attachmentUrl);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'chat_id')  String chatId, @JsonKey(name: 'sender_id')  String senderId,  String content, @JsonKey(name: 'created_at')  DateTime? createdAt,  bool isRead,  String type, @JsonKey(name: 'attachment_url')  String? attachmentUrl)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.chatId,_that.senderId,_that.content,_that.createdAt,_that.isRead,_that.type,_that.attachmentUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMessage implements ChatMessage {
  const _ChatMessage({required this.id, @JsonKey(name: 'chat_id') required this.chatId, @JsonKey(name: 'sender_id') required this.senderId, required this.content, @JsonKey(name: 'created_at') this.createdAt, this.isRead = false, this.type = 'text', @JsonKey(name: 'attachment_url') this.attachmentUrl});
  factory _ChatMessage.fromJson(Map<String, dynamic> json) => _$ChatMessageFromJson(json);

@override final  String id;
@override@JsonKey(name: 'chat_id') final  String chatId;
@override@JsonKey(name: 'sender_id') final  String senderId;
@override final  String content;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey() final  bool isRead;
@override@JsonKey() final  String type;
// text, image, file
@override@JsonKey(name: 'attachment_url') final  String? attachmentUrl;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageCopyWith<_ChatMessage> get copyWith => __$ChatMessageCopyWithImpl<_ChatMessage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatMessageToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.chatId, chatId) || other.chatId == chatId)&&(identical(other.senderId, senderId) || other.senderId == senderId)&&(identical(other.content, content) || other.content == content)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.isRead, isRead) || other.isRead == isRead)&&(identical(other.type, type) || other.type == type)&&(identical(other.attachmentUrl, attachmentUrl) || other.attachmentUrl == attachmentUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,chatId,senderId,content,createdAt,isRead,type,attachmentUrl);

@override
String toString() {
  return 'ChatMessage(id: $id, chatId: $chatId, senderId: $senderId, content: $content, createdAt: $createdAt, isRead: $isRead, type: $type, attachmentUrl: $attachmentUrl)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageCopyWith<$Res> implements $ChatMessageCopyWith<$Res> {
  factory _$ChatMessageCopyWith(_ChatMessage value, $Res Function(_ChatMessage) _then) = __$ChatMessageCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'chat_id') String chatId,@JsonKey(name: 'sender_id') String senderId, String content,@JsonKey(name: 'created_at') DateTime? createdAt, bool isRead, String type,@JsonKey(name: 'attachment_url') String? attachmentUrl
});




}
/// @nodoc
class __$ChatMessageCopyWithImpl<$Res>
    implements _$ChatMessageCopyWith<$Res> {
  __$ChatMessageCopyWithImpl(this._self, this._then);

  final _ChatMessage _self;
  final $Res Function(_ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? chatId = null,Object? senderId = null,Object? content = null,Object? createdAt = freezed,Object? isRead = null,Object? type = null,Object? attachmentUrl = freezed,}) {
  return _then(_ChatMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,chatId: null == chatId ? _self.chatId : chatId // ignore: cast_nullable_to_non_nullable
as String,senderId: null == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,attachmentUrl: freezed == attachmentUrl ? _self.attachmentUrl : attachmentUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
