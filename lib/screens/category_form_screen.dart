import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/category_model.dart';
import '../viewmodels/category_viewmodel.dart';

class CategoryFormScreen extends StatefulWidget {
  final CategoryModel? category;

  const CategoryFormScreen({super.key, this.category});

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  static const purple = Color(0xFF7952D6);

  final _key = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _slug;
  late final TextEditingController _description;

  final _picker = ImagePicker();

  bool _active = true;
  bool _picking = false;

  XFile? _image;
  Uint8List? _preview;

  @override
  void initState() {
    super.initState();

    final category = widget.category;

    _name = TextEditingController(text: category?.name ?? '');

    _slug = TextEditingController(text: category?.slug ?? '');

    _description = TextEditingController(text: category?.description ?? '');

    _active = category?.isActive ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _slug.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_picking) return;

    setState(() => _picking = true);

    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1000,
        maxHeight: 1000,
      );

      if (image == null || !mounted) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _image = image;
        _preview = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() => _picking = false);
      }
    }
  }

  Future<void> _save() async {
    final vm = context.read<CategoryViewModel>();

    if (!vm.isAdmin ||
        vm.isBusy ||
        _picking ||
        !_key.currentState!.validate()) {
      return;
    }

    final category = CategoryModel(
      id: widget.category?.id ?? 0,
      name: _name.text.trim(),
      slug: _slug.text.trim(),
      description: _description.text.trim(),
      isActive: _active,
      imageUrl: widget.category?.imageUrl,
    );

    final success = widget.category == null
        ? await vm.createCategory(category, image: _image)
        : await vm.updateCategory(category, image: _image);

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.actionError ?? 'Gagal menyimpan kategori'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _placeholder() {
    return const Center(
      child: Icon(Icons.category_outlined, size: 65, color: purple),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CategoryViewModel>();
    final busy = vm.isBusy || _picking;
    final url = widget.category?.imageUrl;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        title: Text(
          widget.category == null ? 'Tambah Kategori' : 'Edit Kategori',
        ),
      ),
      body: !vm.isAdmin
          ? const Center(child: Text('Akses khusus admin'))
          : Form(
              key: _key,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    height: 180,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: purple.withAlpha(20),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: _preview != null
                        ? Image.memory(_preview!, fit: BoxFit.contain)
                        : url != null && url.isNotEmpty
                        ? Image.network(
                            url,
                            fit: BoxFit.contain,
                            webHtmlElementStrategy:
                                WebHtmlElementStrategy.fallback,
                            errorBuilder: (_, error, stackTrace) =>
                                _placeholder(),
                          )
                        : _placeholder(),
                  ),

                  const SizedBox(height: 10),

                  OutlinedButton.icon(
                    onPressed: busy ? null : _pickImage,
                    icon: const Icon(Icons.image),
                    label: const Text('Pilih Gambar'),
                  ),

                  if (_image != null)
                    TextButton(
                      onPressed: busy
                          ? null
                          : () {
                              setState(() {
                                _image = null;
                                _preview = null;
                              });
                            },
                      child: const Text('Batalkan gambar baru'),
                    ),

                  const SizedBox(height: 20),

                  TextFormField(
                    controller: _name,
                    enabled: !busy,
                    decoration: const InputDecoration(
                      labelText: 'Nama Kategori',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nama wajib diisi'
                        : null,
                    onChanged: widget.category == null
                        ? (value) {
                            _slug.text = value
                                .trim()
                                .toLowerCase()
                                .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
                                .replaceAll(RegExp(r'^-+|-+$'), '');
                          }
                        : null,
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _slug,
                    enabled: !busy,
                    decoration: const InputDecoration(
                      labelText: 'Slug',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Slug wajib diisi'
                        : null,
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _description,
                    enabled: !busy,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  SwitchListTile(
                    title: const Text('Kategori Aktif'),
                    value: _active,
                    onChanged: busy
                        ? null
                        : (value) {
                            setState(() => _active = value);
                          },
                  ),

                  ElevatedButton(
                    onPressed: busy ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(15),
                    ),
                    child: Text(
                      vm.isSaving ? 'Menyimpan...' : 'Simpan Kategori',
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
