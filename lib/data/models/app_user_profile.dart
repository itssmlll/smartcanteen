import 'user_role.dart';

class AppUserProfile {
  const AppUserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.phone,
    this.avatarUrl,
    this.campusId,
    this.isDemo = false,
  });

  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  final String? phone;
  final String? avatarUrl;
  final String? campusId;
  final bool isDemo;

  factory AppUserProfile.fromJson(Map<String, dynamic> json) {
    return AppUserProfile(
      id: json['id'] as String,
      fullName: (json['full_name'] as String?) ?? 'Pengguna Kampus',
      email: (json['email'] as String?) ?? '',
      role: UserRole.fromString(json['role'] as String?),
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      campusId: json['campus_id'] as String?,
      isDemo: (json['is_demo'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
    'email': email,
    'role': role.value,
    'phone': phone,
    'avatar_url': avatarUrl,
    'campus_id': campusId,
    'is_demo': isDemo,
  };
}
