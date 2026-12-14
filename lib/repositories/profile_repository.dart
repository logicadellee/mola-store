import 'package:image_picker/image_picker.dart';

import '../models/profile_model.dart';
import '../services/profile_service.dart';

class ProfileRepository {
  final ProfileService _service;

  ProfileRepository({ProfileService? service})
      : _service = service ?? ProfileService();

  Future<ProfileModel> getProfile() async {
    final response = await _service.getProfile();

    if (response is! Map) {
      throw Exception('Format data profil tidak sesuai');
    }

    return ProfileModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String address,
    required String city,
  }) async {
    await _service.updateProfile(
      name: name,
      phone: phone,
      address: address,
      city: city,
    );
  }

  Future<String> uploadAvatar(XFile image) async {
    final response = await _service.uploadAvatar(image);

    if (response is! Map) {
      throw Exception('Respons upload tidak sesuai');
    }

    if (response['success'] == false) {
      throw Exception(
        response['message'] ?? 'Upload avatar gagal',
      );
    }

    final data = response['data'];

    if (data is! Map) {
      throw Exception('Data avatar tidak ditemukan');
    }

    final avatarUrl = ProfileModel.normalizeAvatarUrl(
          data['avatar_url'],
        ) ??
        ProfileModel.normalizeAvatarUrl(data['avatar']);

    if (avatarUrl == null) {
      throw Exception('URL foto profil tidak ditemukan');
    }

    return avatarUrl;
  }

  Future<void> deleteAvatar() async {
    final response = await _service.deleteAvatar();

    if (response is Map && response['success'] == false) {
      throw Exception(
        response['message'] ?? 'Gagal menghapus avatar',
      );
    }
  }
}