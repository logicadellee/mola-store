import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../models/profile_model.dart';
import '../repositories/profile_repository.dart';

class ProfileViewModel extends ChangeNotifier {
  final ProfileRepository _repository;

  ProfileViewModel({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository();

  ProfileModel? _profile;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _isUploadingAvatar = false;
  bool _isDeletingAvatar = false;

  String? _errorMessage;
  Uint8List? _previewBytes;

  ProfileModel? get profile => _profile;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isUploadingAvatar => _isUploadingAvatar;
  bool get isDeletingAvatar => _isDeletingAvatar;

  String? get errorMessage => _errorMessage;
  Uint8List? get previewBytes => _previewBytes;

  bool get isBusy =>
      _isLoading ||
      _isSaving ||
      _isUploadingAvatar ||
      _isDeletingAvatar;

  Future<void> fetchProfile() async {
    if (isBusy) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _repository.getProfile();
    } catch (e) {
      _errorMessage =
          e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String address,
    required String city,
  }) async {
    if (isBusy) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.updateProfile(
        name: name,
        phone: phone,
        address: address,
        city: city,
      );

      _profile = await _repository.getProfile();

      return true;
    } catch (e) {
      _errorMessage =
          e.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> uploadAvatar(XFile image) async {
    if (isBusy || _profile == null) return false;

    _isUploadingAvatar = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Validasi format sesuai dokumentasi API.
      final extension =
          image.name.split('.').last.toLowerCase();

      const allowedExtensions = [
        'jpg',
        'jpeg',
        'png',
        'webp',
      ];

      if (!allowedExtensions.contains(extension)) {
        throw Exception(
          'Format foto harus JPG, JPEG, PNG, atau WEBP',
        );
      }

      // Validasi ukuran maksimal 2 MB.
      final fileSize = await image.length();

      if (fileSize > 2 * 1024 * 1024) {
        throw Exception('Ukuran foto maksimal 2 MB');
      }

      // Tampilkan preview selama proses upload.
      _previewBytes = await image.readAsBytes();
      notifyListeners();

      // Ambil URL foto langsung dari respons API.
      final avatarUrl =
          await _repository.uploadAvatar(image);

      // Tambahkan versi URL agar cache gambar diperbarui.
      final uri = Uri.parse(avatarUrl);

      final updatedUrl = uri.replace(
        queryParameters: {
          ...uri.queryParameters,
          'v': DateTime.now()
              .millisecondsSinceEpoch
              .toString(),
        },
      ).toString();

      // Perbarui foto tanpa menghapus data profil lain.
      _profile = _profile?.withAvatar(updatedUrl);

      if (kDebugMode) {
        debugPrint('Upload avatar berhasil');
        debugPrint('Avatar URL: $avatarUrl');
      }

      return true;
    } catch (e) {
      _errorMessage =
          e.toString().replaceFirst('Exception: ', '');

      if (kDebugMode) {
        debugPrint('Upload avatar gagal: $e');
      }

      return false;
    } finally {
      _previewBytes = null;
      _isUploadingAvatar = false;
      notifyListeners();
    }
  }

  Future<bool> deleteAvatar() async {
    if (isBusy) return false;

    _isDeletingAvatar = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteAvatar();

      _profile = _profile?.withAvatar(null);
      _previewBytes = null;

      return true;
    } catch (e) {
      _errorMessage =
          e.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      _isDeletingAvatar = false;
      notifyListeners();
    }
  }

  String getValue(String key) {
    final value = _profile?.toJson()[key];

    if (value == null || value.toString().isEmpty) {
      return '-';
    }

    return value.toString();
  }

  void clearProfile() {
    _profile = null;
    _previewBytes = null;
    _errorMessage = null;
    notifyListeners();
  }
}