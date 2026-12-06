import 'dart:convert';

/// The signed-in account and the role/permission set attached to the current
/// session. Permissions come from `GET /auth/me` and are never inferred from
/// the role name in the client.
class AppUser {
  final String id;
  final String fullName;
  final String? phone;
  final String? email;
  final String? avatarUrl;
  final String? bio;
  final String? city;
  final String? country;
  final List<String> roles;
  final String? activeRole;
  final Set<String> permissions;

  const AppUser({
    required this.id,
    required this.fullName,
    this.phone,
    this.email,
    this.avatarUrl,
    this.bio,
    this.city,
    this.country,
    required this.roles,
    this.activeRole,
    required this.permissions,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final roleList = (json['roles'] as List<dynamic>? ?? const [])
        .map((role) => role.toString())
        .toList(growable: false);
    final permissionList = (json['permissions'] as List<dynamic>? ?? const [])
        .map((permission) => permission.toString())
        .toSet();
    return AppUser(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? 'ServiceBook user',
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      bio: json['bio']?.toString(),
      city: json['city']?.toString(),
      country: json['country']?.toString(),
      roles: roleList,
      activeRole: json['active_role']?.toString() ??
          (roleList.isNotEmpty ? roleList.first : null),
      permissions: permissionList,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'phone': phone,
        'email': email,
        'avatar_url': avatarUrl,
        'bio': bio,
        'city': city,
        'country': country,
        'roles': roles,
        'active_role': activeRole,
        'permissions': permissions.toList(),
      };

  static AppUser? tryDecode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  String get role => activeRole ?? (roles.isNotEmpty ? roles.first : 'client');

  bool get isClient => role == 'client';
  bool get isProvider => role == 'provider';
  bool get isSupport => role == 'support_agent';
  bool get isAdministrator => role == 'administrator';

  bool can(String permission) => permissions.contains(permission);

  bool hasRole(String code) => roles.contains(code);

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? fullName : parts.first;
  }

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  AppUser copyWith({String? activeRole}) => AppUser(
        id: id,
        fullName: fullName,
        phone: phone,
        email: email,
        avatarUrl: avatarUrl,
        bio: bio,
        city: city,
        country: country,
        roles: roles,
        activeRole: activeRole ?? this.activeRole,
        permissions: permissions,
      );
}
