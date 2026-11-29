// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cms_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Banner _$BannerFromJson(Map<String, dynamic> json) => _Banner(
  id: json['id'] as String,
  title: json['title'] as String,
  imageUrl: json['image_url'] as String,
  linkUrl: json['link_url'] as String?,
  linkType: json['link_type'] as String? ?? 'url',
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
  isActive: json['is_active'] as bool? ?? true,
  position: json['position'] as String? ?? 'home_main',
);

Map<String, dynamic> _$BannerToJson(_Banner instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'image_url': instance.imageUrl,
  'link_url': instance.linkUrl,
  'link_type': instance.linkType,
  'sort_order': instance.sortOrder,
  'is_active': instance.isActive,
  'position': instance.position,
};

_Notification _$NotificationFromJson(Map<String, dynamic> json) =>
    _Notification(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      type: json['type'] as String? ?? 'system',
      title: json['title'] as String,
      message: json['message'] as String,
      relatedId: json['related_id'] as String?,
      relatedType: json['related_type'] as String?,
      isRead: json['is_read'] as bool? ?? false,
      readAt: json['read_at'] == null
          ? null
          : DateTime.parse(json['read_at'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$NotificationToJson(_Notification instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'type': instance.type,
      'title': instance.title,
      'message': instance.message,
      'related_id': instance.relatedId,
      'related_type': instance.relatedType,
      'is_read': instance.isRead,
      'read_at': instance.readAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
    };

_StaticPage _$StaticPageFromJson(Map<String, dynamic> json) => _StaticPage(
  id: json['id'] as String,
  title: json['title'] as String,
  slug: json['slug'] as String,
  content: json['content'] as String,
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$StaticPageToJson(_StaticPage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'slug': instance.slug,
      'content': instance.content,
      'is_active': instance.isActive,
    };

_Setting _$SettingFromJson(Map<String, dynamic> json) => _Setting(
  id: json['id'] as String,
  key: json['key'] as String,
  value: json['value'] as String?,
  group: json['group'] as String? ?? 'general',
  type: json['type'] as String? ?? 'string',
);

Map<String, dynamic> _$SettingToJson(_Setting instance) => <String, dynamic>{
  'id': instance.id,
  'key': instance.key,
  'value': instance.value,
  'group': instance.group,
  'type': instance.type,
};
