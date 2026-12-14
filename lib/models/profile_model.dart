import 'user_model.dart';

class ProfileModel {
  final UserModel user;
  final String phone;
  final String address;
  final String city;
  final String? avatarUrl;

  const ProfileModel({
    required this.user,
    required this.phone,
    required this.address,
    required this.city,
    this.avatarUrl,
  });

  static String? normalizeAvatarUrl(dynamic value) {
    if (value is Map) {
      value = value['url'] ?? value['path'];
    }

    if (value == null) return null;

    final path = value.toString().trim();

    if (path.isEmpty || path == 'null') {
      return null;
    }

    if (path.startsWith('https://') ||
        path.startsWith('http://')) {
      return path;
    }

    const baseUrl = 'https://mola.forloop.my.id';

    if (path.startsWith('/')) {
      return '$baseUrl$path';
    }

    if (path.startsWith('storage/')) {
      return '$baseUrl/$path';
    }

    return '$baseUrl/storage/$path';
  }

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'])
        : json;

    final userData = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'])
        : data;

    final profileData = data['profile'] is Map
        ? Map<String, dynamic>.from(data['profile'])
        : <String, dynamic>{};

    final merged = {
      ...userData,
      ...profileData,
    };

    final avatar = normalizeAvatarUrl(
          profileData['avatar_url'],
        ) ??
        normalizeAvatarUrl(userData['avatar_url']) ??
        normalizeAvatarUrl(data['avatar_url']) ??
        normalizeAvatarUrl(profileData['avatar']) ??
        normalizeAvatarUrl(userData['avatar']) ??
        normalizeAvatarUrl(data['avatar']);

    return ProfileModel(
      user: UserModel.fromJson(userData),
      phone: merged['phone']?.toString() ?? '',
      address: merged['address']?.toString() ?? '',
      city: merged['city']?.toString() ?? '',
      avatarUrl: avatar,
    );
  }

  ProfileModel withAvatar(String? newAvatarUrl) {
    return ProfileModel(
      user: user,
      phone: phone,
      address: address,
      city: city,
      avatarUrl: newAvatarUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      ...user.toJson(),
      'phone': phone,
      'address': address,
      'city': city,
      'avatar_url': avatarUrl,
    };
  }
}