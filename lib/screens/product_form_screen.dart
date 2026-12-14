import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../viewmodels/product_viewmodel.dart';

class ProductFormScreen extends StatefulWidget {
  final ProductModel? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  static const purple = Color(0xFF7952D6);

  final _key = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final List<TextEditingController> _fields;

  int? _category;
  bool _active = true;
  bool _picking = false;

  XFile? _image;
  Uint8List? _preview;

  @override
  void initState() {
    super.initState();

    final p = widget.product;

    _fields = [
      p?.name ?? '',
      p?.slug ?? '',
      p?.sku ?? '',
      p?.description ?? '',
      p?.price.toString() ?? '',
      p?.stock.toString() ?? '',
      p?.weight.toString() ?? '',
    ].map((s) => TextEditingController(text: s)).toList();

    _category = p?.categoryId;
    _active = p?.isActive ?? true;
  }

  @override
  void dispose() {
    for (final controller in _fields) {
      controller.dispose();
    }

    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_picking) return;

    setState(() => _picking = true);

    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
        maxHeight: 1200,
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
          .showSnackBar(SnackBar(content: Text('Gagal memilih gambar: $e')));
    } finally {
      if (mounted) {
        setState(() => _picking = false);
      }
    }
  }

  String? _validate(String? value, int index) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return 'Wajib diisi';

    if (index >= 4) {
      final number = index == 5 ? int.tryParse(text) : double.tryParse(text);

      if (number == null || !number.isFinite || number < 0) {
        return 'Angka tidak valid';
      }
    }

    return null;
  }

  Future<void> _save() async {
    final vm = context.read<ProductViewModel>();

    if (!vm.isAdmin ||
        vm.isSaving ||
        _picking ||
        !_key.currentState!.validate()) {
      return;
    }

    final matches = vm.categories.where((c) => c.id == _category);

    if (matches.isEmpty) return;

    final category = matches.first;

    final values = _fields.map((c) => c.text.trim()).toList();

    final product = ProductModel(
      id: widget.product?.id ?? 0,
      categoryId: category.id,
      categoryName: category.name,
      name: values[0],
      slug: values[1],
      sku: values[2],
      description: values[3],
      price: double.parse(values[4]),
      stock: int.parse(values[5]),
      weight: double.parse(values[6]),
      imageUrl: widget.product?.imageUrl,
      isActive: _active,
    );

    final success = widget.product == null
        ? await vm.createProduct(product, image: _image)
        : await vm.updateProduct(product, image: _image);

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.actionError ?? 'Gagal menyimpan produk'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _placeholder() {
    return const Center(
      child: Icon(Icons.image_outlined, size: 70, color: purple),
    );
  }

  Widget _buildImage(bool busy) {
    final url = widget.product?.imageUrl;

    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 190,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: purple.withAlpha(20),
            borderRadius: BorderRadius.circular(15),
          ),
          child: _preview != null
              ? Image.memory(
                  _preview!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, error, stackTrace) => _placeholder(),
                )
              : url != null && url.isNotEmpty
              ? Image.network(
                  url,
                  fit: BoxFit.contain,
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  errorBuilder: (_, error, stackTrace) => _placeholder(),
                )
              : _placeholder(),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: busy ? null : _pickImage,
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(_picking ? 'Memilih gambar...' : 'Pilih Gambar Produk'),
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
        const SizedBox(height: 15),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductViewModel>();
    final busy = vm.isSaving || _picking;

    const labels = [
      'Nama Produk',
      'Slug',
      'SKU',
      'Deskripsi',
      'Harga',
      'Stok',
      'Berat (kg)',
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        title: Text(widget.product == null ? 'Tambah Produk' : 'Edit Produk'),
      ),
      body: !vm.isAdmin
          ? const Center(child: Text('Akses khusus admin'))
          : Form(
              key: _key,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildImage(busy),

                  DropdownButtonFormField<int>(
                    initialValue: vm.categories.any((c) => c.id == _category)
                        ? _category
                        : null,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    items: vm.categories
                        .map(
                          (c) => DropdownMenuItem<int>(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        )
                        .toList(),
                    onChanged: busy
                        ? null
                        : (value) {
                            setState(() => _category = value);
                          },
                    validator: (value) =>
                        value == null ? 'Pilih kategori' : null,
                  ),

                  if (vm.categories.isEmpty)
                    TextButton(
                      onPressed: busy ? null : vm.fetchCategories,
                      child: const Text('Muat ulang kategori'),
                    ),

                  for (int i = 0; i < labels.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: TextFormField(
                        controller: _fields[i],
                        enabled: !busy,
                        maxLines: i == 3 ? 4 : 1,
                        keyboardType: i >= 4
                            ? TextInputType.numberWithOptions(decimal: i != 5)
                            : TextInputType.text,
                        decoration: InputDecoration(
                          labelText: labels[i],
                          border: const OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) => _validate(value, i),
                        onChanged: i == 0 && widget.product == null
                            ? (value) {
                                _fields[1].text = value
                                    .trim()
                                    .toLowerCase()
                                    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
                                    .replaceAll(RegExp(r'^-+|-+$'), '');
                              }
                            : null,
                      ),
                    ),

                  SwitchListTile(
                    title: const Text('Produk Aktif'),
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
                    child: vm.isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Simpan Produk'),
                  ),
                ],
              ),
            ),
    );
  }
}
