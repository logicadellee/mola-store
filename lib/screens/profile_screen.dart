import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/profile_viewmodel.dart';
import 'edit_profile_screen.dart';
import 'history_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color purple = Color(0xFF7952D6);

  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileViewModel>().fetchProfile();
      }
    });
  }

  // MENAMPILKAN NOTIFIKASI
  void showMessage(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : Colors.green,
      ),
    );
  }

  // MENGAMBIL DATA PROFIL
  Future<void> fetchProfile() {
    return context.read<ProfileViewModel>().fetchProfile();
  }

  // MEMILIH DAN UPLOAD FOTO PROFIL
  Future<void> pickAndUploadAvatar() async {
    final vm = context.read<ProfileViewModel>();
    final auth = context.read<AuthViewModel>();

    if (vm.isBusy || auth.isLoading) return;

    try {
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (image == null || !mounted) return;

      if (auth.isLoading || !auth.isLoggedIn) return;

      final success = await vm.uploadAvatar(image);

      if (!mounted) return;

      showMessage(
        success
            ? 'Foto profil berhasil diperbarui'
            : vm.errorMessage ?? 'Gagal mengunggah foto',
        error: !success,
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Gagal memilih foto: $e',
        error: true,
      );
    }
  }

  // DIALOG KONFIRMASI
  Future<bool> confirmAction({
    required String title,
    required String message,
    required String action,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(action),
          ),
        ],
      ),
    );

    return result == true;
  }

  // MENGHAPUS FOTO PROFIL
  Future<void> deleteAvatar() async {
    final vm = context.read<ProfileViewModel>();
    final auth = context.read<AuthViewModel>();

    if (vm.isBusy || auth.isLoading) return;

    final confirmed = await confirmAction(
      title: 'Hapus Foto Profil',
      message: 'Apakah kamu yakin ingin menghapus foto profil?',
      action: 'Hapus',
    );

    if (!confirmed || !mounted) return;

    if (vm.isBusy || auth.isLoading) return;

    final success = await vm.deleteAvatar();

    if (!mounted) return;

    showMessage(
      success
          ? 'Foto profil berhasil dihapus'
          : vm.errorMessage ?? 'Gagal menghapus foto',
      error: !success,
    );
  }

  // MEMBUKA HALAMAN EDIT PROFIL
  Future<void> openEditProfile() async {
    final vm = context.read<ProfileViewModel>();
    final profile = vm.profile;

    if (profile == null || vm.isBusy) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          profile: profile.toJson(),
        ),
      ),
    );

    if (result == true && mounted) {
      showMessage('Profil berhasil diperbarui');
    }
  }

  // MEMBUKA RIWAYAT AKTIVITAS
  Future<void> openHistory() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => const HistoryScreen(),
      ),
    );
  }

  // LOGOUT
  Future<void> logout() async {
    final auth = context.read<AuthViewModel>();
    final profile = context.read<ProfileViewModel>();

    if (auth.isLoading || profile.isBusy) return;

    final confirmed = await confirmAction(
      title: 'Konfirmasi Logout',
      message: 'Apakah kamu yakin ingin keluar dari akun ini?',
      action: 'Logout',
    );

    if (!confirmed || !mounted) return;

    if (auth.isLoading || profile.isBusy) return;

    final success = await auth.logout();

    if (!mounted) return;

    profile.clearProfile();

    if (!success) {
      showMessage(
        'Logout lokal selesai. Permintaan logout server gagal.',
        error: true,
      );
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  // IKON FOTO PROFIL DEFAULT
  Widget buildDefaultAvatar() {
    return const Center(
      child: Icon(
        Icons.person,
        size: 58,
        color: purple,
      ),
    );
  }

  // TAMPILAN FOTO PROFIL
  // Mendukung Flutter Web dan Android.
  Widget buildAvatar(
    ProfileViewModel vm,
    AuthViewModel auth,
  ) {
    final avatarUrl = vm.profile?.avatarUrl;

    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: purple.withValues(alpha: 0.12),
          ),
          child: ClipOval(
            child: vm.previewBytes != null
                ? Image.memory(
                    vm.previewBytes!,
                    width: 104,
                    height: 104,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return buildDefaultAvatar();
                    },
                  )
                : avatarUrl != null && avatarUrl.isNotEmpty
                    ? Image.network(
                        avatarUrl,
                        key: ValueKey(avatarUrl),
                        width: 104,
                        height: 104,
                        fit: BoxFit.cover,

                        // PERBAIKAN PEMUATAN GAMBAR FLUTTER WEB
                        webHtmlElementStrategy:
                            WebHtmlElementStrategy.fallback,

                        // TAMPILAN SAAT GAMBAR SEDANG DIMUAT
                        loadingBuilder: (
                          context,
                          child,
                          loadingProgress,
                        ) {
                          if (loadingProgress == null) {
                            return child;
                          }

                          return const Center(
                            child: SizedBox(
                              width: 25,
                              height: 25,
                              child: CircularProgressIndicator(
                                color: purple,
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        },

                        // TAMPILAN JIKA GAMBAR GAGAL DIMUAT
                        errorBuilder: (
                          context,
                          error,
                          stackTrace,
                        ) {
                          debugPrint(
                            'Gagal memuat avatar: $error',
                          );

                          return buildDefaultAvatar();
                        },
                      )
                    : buildDefaultAvatar(),
          ),
        ),

        // TOMBOL KAMERA
        Material(
          color: purple,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: vm.isBusy || auth.isLoading
                ? null
                : pickAndUploadAvatar,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: vm.isUploadingAvatar
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.camera_alt,
                      size: 19,
                      color: Colors.white,
                    ),
            ),
          ),
        ),
      ],
    );
  }

  // ITEM INFORMASI PROFIL
  Widget buildProfileItem(
    IconData icon,
    String title,
    String value,
  ) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          icon,
          color: purple,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
          ),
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

  // TAMPILAN KETIKA DATA PROFIL GAGAL DIMUAT
  Widget buildErrorState(
    ProfileViewModel vm,
    AuthViewModel auth,
  ) {
    return Center(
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
              vm.errorMessage ?? 'Profil belum dimuat',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: auth.isLoading || vm.isBusy
                  ? null
                  : fetchProfile,
              child: const Text('Coba Lagi'),
            ),
            TextButton(
              onPressed: auth.isLoading || vm.isBusy
                  ? null
                  : logout,
              child: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }

  // TAMPILAN UTAMA PROFILE SCREEN
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final auth = context.watch<AuthViewModel>();

    final isBusy = vm.isBusy || auth.isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        title: const Text('Profil Saya'),
        backgroundColor: const Color(0xFFF8F6FC),
        foregroundColor: purple,
        elevation: 0,
      ),
      body: vm.isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: purple,
              ),
            )
          : vm.profile == null
              ? buildErrorState(vm, auth)
              : RefreshIndicator(
                  color: purple,
                  onRefresh: () async {
                    if (!isBusy) {
                      await fetchProfile();
                    }
                  },
                  child: ListView(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      const SizedBox(height: 15),

                      // FOTO PROFIL
                      Center(
                        child: buildAvatar(vm, auth),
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

                      // NAMA PENGGUNA
                      Center(
                        child: Text(
                          vm.getValue('name'),
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 5),

                      // EMAIL PENGGUNA
                      Center(
                        child: Text(
                          vm.getValue('email'),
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

                      // INFORMASI NAMA
                      buildProfileItem(
                        Icons.person_outline,
                        'Nama Lengkap',
                        vm.getValue('name'),
                      ),

                      // INFORMASI EMAIL
                      buildProfileItem(
                        Icons.email_outlined,
                        'Email',
                        vm.getValue('email'),
                      ),

                      // INFORMASI NOMOR HP
                      buildProfileItem(
                        Icons.phone_outlined,
                        'Nomor HP',
                        vm.getValue('phone'),
                      ),

                      // INFORMASI ALAMAT
                      buildProfileItem(
                        Icons.location_on_outlined,
                        'Alamat',
                        vm.getValue('address'),
                      ),

                      // INFORMASI KOTA
                      buildProfileItem(
                        Icons.location_city_outlined,
                        'Kota',
                        vm.getValue('city'),
                      ),

                      const SizedBox(height: 15),

                      // TOMBOL EDIT PROFILE
                      ElevatedButton.icon(
                        onPressed:
                            isBusy ? null : openEditProfile,
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit Profile'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: purple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(15),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // TOMBOL HAPUS FOTO PROFIL
                      OutlinedButton.icon(
                        onPressed:
                            vm.profile?.avatarUrl != null &&
                                    !isBusy
                                ? deleteAvatar
                                : null,
                        icon: vm.isDeletingAvatar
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
                          vm.isDeletingAvatar
                              ? 'Menghapus Foto...'
                              : 'Hapus Foto Profil',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          padding: const EdgeInsets.all(14),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // TOMBOL REFRESH PROFIL
                      OutlinedButton.icon(
                        onPressed:
                            isBusy ? null : fetchProfile,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Muat Ulang Profil'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: purple,
                          padding: const EdgeInsets.all(14),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // TOMBOL RIWAYAT AKTIVITAS
                      OutlinedButton.icon(
                        onPressed:
                            isBusy ? null : openHistory,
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
                        onPressed: isBusy ? null : logout,
                        icon: auth.isLoading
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
                          auth.isLoading
                              ? 'Sedang Logout...'
                              : 'Logout',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(
                            color: Colors.red,
                          ),
                          padding: const EdgeInsets.all(15),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12),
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