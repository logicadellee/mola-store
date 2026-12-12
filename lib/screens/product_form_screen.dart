import 'package:flutter/material.dart';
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
  final _key = GlobalKey<FormState>();
  late final List<TextEditingController> _fields;
  int? _category;
  bool _active = true;
  static const purple = Color(0xFF7952D6);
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
    for (final c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validate(String? value, int i) {
    final s = value?.trim() ?? '';
    if (s.isEmpty) return 'Wajib diisi';
    if (i >= 4) {
      final n = i == 5 ? int.tryParse(s) : double.tryParse(s);
      if (n == null || !n.isFinite || n < 0) return 'Angka tidak valid';
    }
    return null;
  }

  Future<void> _save() async {
    final vm = context.read<ProductViewModel>();
    if (!vm.isAdmin || vm.isSaving || !_key.currentState!.validate()) return;
    final matches = vm.categories.where((c) => c.id == _category);
    if (matches.isEmpty) return;
    final c = matches.first;
    final v = _fields.map((c) => c.text.trim()).toList();
    final p = ProductModel(
      id: widget.product?.id ?? 0,
      categoryId: c.id,
      categoryName: c.name,
      name: v[0],
      slug: v[1],
      sku: v[2],
      description: v[3],
      price: double.parse(v[4]),
      stock: int.parse(v[5]),
      weight: double.parse(v[6]),
      imageUrl: widget.product?.imageUrl,
      isActive: _active,
    );
    final ok = widget.product == null
        ? await vm.createProduct(p)
        : await vm.updateProduct(p);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.actionError ?? 'Gagal menyimpan produk')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductViewModel>();
    const labels = [
      'Nama Produk',
      'Slug',
      'SKU',
      'Deskripsi',
      'Harga',
      'Stok',
      'Berat',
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
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        )
                        .toList(),
                    onChanged: vm.isSaving
                        ? null
                        : (v) => setState(() => _category = v),
                    validator: (v) => v == null ? 'Pilih kategori' : null,
                  ),
                  if (vm.categories.isEmpty)
                    TextButton(
                      onPressed: vm.fetchCategories,
                      child: const Text('Muat ulang kategori'),
                    ),
                  for (int i = 0; i < labels.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: TextFormField(
                        controller: _fields[i],
                        enabled: !vm.isSaving,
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
                        validator: (v) => _validate(v, i),
                        onChanged: i == 0 && widget.product == null
                            ? (v) => _fields[1].text = v
                                  .trim()
                                  .toLowerCase()
                                  .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
                                  .replaceAll(RegExp(r'^-+|-+$'), '')
                            : null,
                      ),
                    ),
                  SwitchListTile(
                    title: const Text('Produk Aktif'),
                    value: _active,
                    onChanged: vm.isSaving
                        ? null
                        : (v) => setState(() => _active = v),
                  ),
                  ElevatedButton(
                    onPressed: vm.isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(vm.isSaving ? 'Menyimpan...' : 'Simpan Produk'),
                  ),
                ],
              ),
            ),
    );
  }
}
