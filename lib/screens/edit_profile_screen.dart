<<<<<<< HEAD

import 'package:flutter/material.dart';
=======
import 'package:flutter/material.dart';

>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
import '../services/api_service.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> profile;

<<<<<<< HEAD
  const EditProfileScreen({
    super.key,
    required this.profile,
  });
=======
  const EditProfileScreen({super.key, required this.profile});
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color purple = Color(0xFF7952D6);

  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController addressController;
  late TextEditingController cityController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.profile['name']?.toString() ?? '',
    );
    phoneController = TextEditingController(
      text: widget.profile['phone']?.toString() ?? '',
    );
    addressController = TextEditingController(
      text: widget.profile['address']?.toString() ?? '',
    );
    cityController = TextEditingController(
      text: widget.profile['city']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    cityController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
<<<<<<< HEAD
      await ApiService.put(
        '/profile',
        {
          'name': nameController.text.trim(),
          'phone': phoneController.text.trim(),
          'address': addressController.text.trim(),
          'city': cityController.text.trim(),
        },
        withToken: true,
      );
=======
      await ApiService.put('/profile', {
        'name': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'address': addressController.text.trim(),
        'city': cityController.text.trim(),
      }, withToken: true);
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui profil: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget buildInput(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: purple),
          filled: true,
          fillColor: Colors.white,
<<<<<<< HEAD
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
=======
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.black12),
          ),
        ),
<<<<<<< HEAD
        validator: validator ??
=======
        validator:
            validator ??
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
            (value) {
              if (value == null || value.trim().isEmpty) {
                return '$label tidak boleh kosong';
              }
              return null;
            },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: purple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 42,
                  backgroundColor: Color(0xFFE9E0FA),
<<<<<<< HEAD
                  child: Icon(
                    Icons.person,
                    size: 50,
                    color: purple,
                  ),
=======
                  child: Icon(Icons.person, size: 50, color: purple),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
                ),
              ),
              const SizedBox(height: 25),

              buildInput(
                'Nama Lengkap',
                nameController,
                Icons.person_outline,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama tidak boleh kosong';
                  }
                  if (value.trim().length < 3) {
                    return 'Nama minimal 3 karakter';
                  }
                  return null;
                },
              ),

              buildInput(
                'Nomor HP',
                phoneController,
                Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nomor HP tidak boleh kosong';
                  }
                  if (!RegExp(r'^[0-9+]+$').hasMatch(value.trim())) {
                    return 'Nomor HP hanya boleh berisi angka dan +';
                  }
                  if (value.trim().length < 8) {
                    return 'Nomor HP terlalu pendek';
                  }
                  return null;
                },
              ),

              buildInput(
                'Alamat',
                addressController,
                Icons.location_on_outlined,
                maxLines: 2,
              ),

<<<<<<< HEAD
              buildInput(
                'Kota',
                cityController,
                Icons.location_city_outlined,
              ),
=======
              buildInput('Kota', cityController, Icons.location_city_outlined),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62

              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: isSaving ? null : saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isSaving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Simpan Perubahan',
<<<<<<< HEAD
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
=======
                        style: TextStyle(fontWeight: FontWeight.bold),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
