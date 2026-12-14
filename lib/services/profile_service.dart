import 'package:image_picker/image_picker.dart';

import 'api_service.dart';

class ProfileService {
  Future<dynamic> getProfile() {
    return ApiService.get('/profile', withToken: true);
  }

  Future<dynamic> updateProfile({
    required String name,
    required String phone,
    required String address,
    required String city,
  }) {
    return ApiService.put('/profile', {
      'name': name,
      'phone': phone,
      'address': address,
      'city': city,
    }, withToken: true);
  }

  Future<dynamic> uploadAvatar(XFile image) {
    return ApiService.uploadAvatar(image);
  }

  Future<dynamic> deleteAvatar() {
    return ApiService.deleteAvatar();
  }
}
