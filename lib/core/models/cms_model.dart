import 'package:freezed_annotation/freezed_annotation.dart';

part 'cms_model.freezed.dart';
part 'cms_model.g.dart';

@freezed
abstract class Banner with _$Banner {
  const factory Banner({
    required String id,
    required String title,
    @JsonKey(name: 'image_url') required String imageUrl,
    @JsonKey(name: 'link_url') String? linkUrl,
    @JsonKey(name: 'link_type') @Default('url') String linkType,
    @JsonKey(name: 'sort_order') @Default(0) int sortOrder,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @Default('home_main') String position,
  }) = _Banner;

  factory Banner.fromJson(Map<String, dynamic> json) => _$BannerFromJson(json);
}

@freezed
abstract class Notification with _$Notification {
  const factory Notification({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @Default('system') String type,
    required String title,
    required String message,
    @JsonKey(name: 'related_id') String? relatedId,
    @JsonKey(name: 'related_type') String? relatedType,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
    @JsonKey(name: 'read_at') DateTime? readAt,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _Notification;

  factory Notification.fromJson(Map<String, dynamic> json) => _$NotificationFromJson(json);
}

@freezed
abstract class StaticPage with _$StaticPage {
  const factory StaticPage({
    required String id,
    required String title,
    required String slug,
    required String content,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
  }) = _StaticPage;

  factory StaticPage.fromJson(Map<String, dynamic> json) => _$StaticPageFromJson(json);
}

@freezed
abstract class Setting with _$Setting {
  const factory Setting({
    required String id,
    required String key,
    String? value,
    @Default('general') String group,
    @Default('string') String type,
  }) = _Setting;

  factory Setting.fromJson(Map<String, dynamic> json) => _$SettingFromJson(json);
}
