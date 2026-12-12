<<<<<<< HEAD

=======
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
<<<<<<< HEAD
=======
import 'history_screen.dart';
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;
  bool isLoading = true;
  bool isUploadingAvatar = false;
  bool isDeletingAvatar = false;
  bool isLoggingOut = false;

  String? errorMessage;
  Uint8List? previewBytes;

  final ImagePicker picker = ImagePicker();

  static const Color purple = Color(0xFF7952D6);

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  // AMBIL DATA PROFIL
  Future<void> fetchProfile() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
<<<<<<< HEAD
      final response = await ApiService.get(
        '/profile',
        withToken: true,
      );
=======
      final response = await ApiService.get('/profile', withToken: true);
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62

      dynamic data = response;

      if (data is Map && data['data'] != null) {
        data = data['data'];
      }

      if (data is Map && data['user'] != null) {
        data = data['user'];
      }

      if (data is Map) {
        profile = Map<String, dynamic>.from(data);
      } else {
        throw Exception('Format data profil tidak sesuai');
      }
    } catch (e) {
      errorMessage = e.toString();
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // AMBIL URL FOTO PROFIL
  String? getAvatarUrl() {
    final possibleKeys = [
      'avatar_url',
      'avatar',
      'profile_photo_url',
      'photo_url',
      'image',
    ];

    for (final key in possibleKeys) {
      dynamic value = profile?[key];

      if (value is Map) {
        value = value['url'] ?? value['path'];
      }

      if (value != null && value.toString().isNotEmpty) {
        final url = value.toString();

        if (url.startsWith('http')) {
          return url;
        }

        if (url.startsWith('/')) {
          return 'https://mola.forloop.my.id$url';
        }
      }
    }

    return null;
  }

  // PILIH DAN UPLOAD FOTO
  Future<void> pickAndUploadAvatar() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        previewBytes = bytes;
        isUploadingAvatar = true;
      });

      await ApiService.uploadAvatar(image);

      if (!mounted) return;

      setState(() {
        previewBytes = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil diperbarui'),
          backgroundColor: Colors.green,
        ),
      );

      await fetchProfile();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        previewBytes = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengunggah foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUploadingAvatar = false;
        });
      }
    }
  }

  // HAPUS FOTO PROFIL
  Future<void> deleteAvatar() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Foto Profil'),
<<<<<<< HEAD
        content: const Text(
          'Apakah kamu yakin ingin menghapus foto profil?',
        ),
=======
        content: const Text('Apakah kamu yakin ingin menghapus foto profil?'),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      isDeletingAvatar = true;
    });

    try {
      await ApiService.deleteAvatar();

      if (!mounted) return;

      setState(() {
        previewBytes = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );

      await fetchProfile();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isDeletingAvatar = false;
        });
      }
    }
  }

  // EDIT PROFIL
  Future<void> openEditProfile() async {
    if (profile == null) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
<<<<<<< HEAD
        builder: (context) => EditProfileScreen(
          profile: profile!,
        ),
=======
        builder: (context) => EditProfileScreen(profile: profile!),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
      ),
    );

    if (result == true) {
      fetchProfile();
    }
  }

  // LOGOUT
  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
<<<<<<< HEAD
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun ini?',
        ),
=======
        content: const Text('Apakah kamu yakin ingin keluar dari akun ini?'),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      isLoggingOut = true;
    });

    String? logoutError;

    try {
      await AuthService.logout();
    } catch (e) {
      logoutError = e.toString();
    }

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
<<<<<<< HEAD
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
=======
      MaterialPageRoute(builder: (context) => const LoginScreen()),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
      (route) => false,
    );

    if (logoutError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Token lokal dihapus, tetapi permintaan logout server gagal: $logoutError',
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  // AMBIL NILAI PROFIL
  String getValue(String key) {
    final value = profile?[key];

    if (value == null || value.toString().isEmpty) {
      return '-';
    }

    return value.toString();
  }

  // TAMPILAN FOTO PROFIL
  Widget buildAvatar() {
    final avatarUrl = getAvatarUrl();

    ImageProvider? imageProvider;

    if (previewBytes != null) {
      imageProvider = MemoryImage(previewBytes!);
    } else if (avatarUrl != null) {
      imageProvider = NetworkImage(avatarUrl);
    }

    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        CircleAvatar(
          radius: 52,
          backgroundColor: purple.withValues(alpha: 0.1),
          backgroundImage: imageProvider,
          child: imageProvider == null
<<<<<<< HEAD
              ? const Icon(
                  Icons.person,
                  size: 58,
                  color: purple,
                )
=======
              ? const Icon(Icons.person, size: 58, color: purple)
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
              : null,
        ),
        Material(
          color: purple,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: isUploadingAvatar || isDeletingAvatar
                ? null
                : pickAndUploadAvatar,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: isUploadingAvatar
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
<<<<<<< HEAD
                  : const Icon(
                      Icons.camera_alt,
                      size: 19,
                      color: Colors.white,
                    ),
=======
                  : const Icon(Icons.camera_alt, size: 19, color: Colors.white),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
            ),
          ),
        ),
      ],
    );
  }

  // ITEM INFORMASI PROFIL
<<<<<<< HEAD
  Widget buildProfileItem(
    IconData icon,
    String title,
    String value,
  ) {
=======
  Widget buildProfileItem(IconData icon, String title, String value) {
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: purple),
        title: Text(
          title,
<<<<<<< HEAD
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
          ),
=======
          style: const TextStyle(fontSize: 13, color: Colors.grey),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      body: isLoading
<<<<<<< HEAD
          ? const Center(
              child: CircularProgressIndicator(
                color: purple,
              ),
            )
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 45,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: fetchProfile,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: fetchProfile,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const SizedBox(height: 15),

                      Center(
                        child: buildAvatar(),
                      ),

                      const SizedBox(height: 10),

                      const Center(
                        child: Text(
                          'Ketuk ikon kamera untuk mengganti foto',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      Center(
                        child: Text(
                          getValue('name'),
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 5),

                      Center(
                        child: Text(
                          getValue('email'),
                          style: const TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'Informasi Akun',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      buildProfileItem(
                        Icons.person_outline,
                        'Nama Lengkap',
                        getValue('name'),
                      ),

                      buildProfileItem(
                        Icons.email_outlined,
                        'Email',
                        getValue('email'),
                      ),

                      buildProfileItem(
                        Icons.phone_outlined,
                        'Nomor HP',
                        getValue('phone'),
                      ),

                      buildProfileItem(
                        Icons.location_on_outlined,
                        'Alamat',
                        getValue('address'),
                      ),

                      buildProfileItem(
                        Icons.location_city_outlined,
                        'Kota',
                        getValue('city'),
                      ),

                      const SizedBox(height: 15),

                      ElevatedButton.icon(
                        onPressed: openEditProfile,
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit Profile'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: purple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      OutlinedButton.icon(
                        onPressed: getAvatarUrl() != null &&
                                !isDeletingAvatar &&
                                !isUploadingAvatar
                            ? deleteAvatar
                            : null,
                        icon: isDeletingAvatar
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.red,
                                ),
                              )
                            : const Icon(Icons.delete_outline),
                        label: Text(
                          isDeletingAvatar
                              ? 'Menghapus Foto...'
                              : 'Hapus Foto Profil',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          padding: const EdgeInsets.all(14),
                        ),
                      ),

                      const SizedBox(height: 10),

                      OutlinedButton.icon(
                        onPressed: fetchProfile,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Muat Ulang Profil'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: purple,
                          padding: const EdgeInsets.all(14),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // TOMBOL LOGOUT
                      OutlinedButton.icon(
                        onPressed: isLoggingOut ? null : logout,
                        icon: isLoggingOut
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.red,
                                ),
                              )
                            : const Icon(Icons.logout),
                        label: Text(
                          isLoggingOut
                              ? 'Sedang Logout...'
                              : 'Logout',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.all(15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
    );
  }
}
=======
          ? const Center(child: CircularProgressIndicator(color: purple))
          : errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 45,
                    ),
                    const SizedBox(height: 12),
                    Text(errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: fetchProfile,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: fetchProfile,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SizedBox(height: 15),

                  Center(child: buildAvatar()),

                  const SizedBox(height: 10),

                  const Center(
                    child: Text(
                      'Ketuk ikon kamera untuk mengganti foto',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),

                  const SizedBox(height: 15),

                  Center(
                    child: Text(
                      getValue('name'),
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 5),

                  Center(
                    child: Text(
                      getValue('email'),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Informasi Akun',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  buildProfileItem(
                    Icons.person_outline,
                    'Nama Lengkap',
                    getValue('name'),
                  ),

                  buildProfileItem(
                    Icons.email_outlined,
                    'Email',
                    getValue('email'),
                  ),

                  buildProfileItem(
                    Icons.phone_outlined,
                    'Nomor HP',
                    getValue('phone'),
                  ),

                  buildProfileItem(
                    Icons.location_on_outlined,
                    'Alamat',
                    getValue('address'),
                  ),

                  buildProfileItem(
                    Icons.location_city_outlined,
                    'Kota',
                    getValue('city'),
                  ),

                  const SizedBox(height: 15),

                  ElevatedButton.icon(
                    onPressed: openEditProfile,
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit Profile'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  OutlinedButton.icon(
                    onPressed:
                        getAvatarUrl() != null &&
                            !isDeletingAvatar &&
                            !isUploadingAvatar
                        ? deleteAvatar
                        : null,
                    icon: isDeletingAvatar
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.red,
                            ),
                          )
                        : const Icon(Icons.delete_outline),
                    label: Text(
                      isDeletingAvatar
                          ? 'Menghapus Foto...'
                          : 'Hapus Foto Profil',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.all(14),
                    ),
                  ),

                  const SizedBox(height: 10),

                  OutlinedButton.icon(
                    onPressed: fetchProfile,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Muat Ulang Profil'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: purple,
                      padding: const EdgeInsets.all(14),
                    ),
                  ),

                  const SizedBox(height: 25),

                  OutlinedButton.icon(
                    onPressed: isLoggingOut
                        ? null
                        : () => Navigator.push<void>(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const HistoryScreen(),
                            ),
                          ),
                    icon: const Icon(Icons.history),
                    label: const Text('Riwayat Aktivitas'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: purple,
                      padding: const EdgeInsets.all(14),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // TOMBOL LOGOUT
                  OutlinedButton.icon(
                    onPressed: isLoggingOut ? null : logout,
                    icon: isLoggingOut
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.red,
                            ),
                          )
                        : const Icon(Icons.logout),
                    label: Text(isLoggingOut ? 'Sedang Logout...' : 'Logout'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.all(15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
