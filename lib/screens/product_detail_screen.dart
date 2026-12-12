import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../viewmodels/product_detail_viewmodel.dart';
import '../viewmodels/product_viewmodel.dart';
import '../viewmodels/cart_viewmodel.dart';
import '../widgets/product_image.dart';
import 'product_form_screen.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final dynamic product;
  const ProductDetailScreen({super.key, required this.product});
  @override
  Widget build(BuildContext context) {
    final source = product;
    final id = source is ProductModel
        ? source.id
        : source is Map
        ? int.tryParse('${source['id'] ?? source['product_id']}') ?? 0
        : 0;
    return ChangeNotifierProvider(
      create: (_) => ProductDetailViewModel()..fetchProductDetail(id),
      child: _Detail(id: id),
    );
  }
}

class _Detail extends StatefulWidget {
  final int id;
  const _Detail({required this.id});
  @override
  State<_Detail> createState() => _DetailState();
}

class _DetailState extends State<_Detail> {
  static const purple = Color(0xFF7952D6);
  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> add(ProductModel p) async {
    final cart = context.read<CartViewModel?>();
    if (cart == null || cart.isBusy || !p.isAvailable) return;
    final ok = await cart.addToCart(
      productId: p.id,
      quantity: 1,
      stock: p.stock,
    );
    if (mounted) {
      message(
        ok
            ? 'Produk berhasil ditambahkan ke keranjang'
            : cart.actionError ?? 'Gagal menambahkan produk',
      );
    }
  }

  Future<void> openCart() async {
    final cart = context.read<CartViewModel?>();
    if (cart != null) await cart.fetchCart();
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => cart == null
            ? const CartScreen()
            : ChangeNotifierProvider.value(
                value: cart,
                child: const CartScreen(),
              ),
      ),
    );
  }

  Future<void> edit(ProductModel p) async {
    final vm = context.read<ProductViewModel?>();
    if (vm == null || !vm.isAdmin || vm.isSaving) return;
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: vm,
          child: ProductFormScreen(product: p),
        ),
      ),
    );
    if (!mounted || ok != true) return;
    message('Produk berhasil diperbarui');
    await context.read<ProductDetailViewModel>().fetchProductDetail(p.id);
  }

  Future<void> remove(ProductModel p) async {
    final vm = context.read<ProductViewModel?>();
    if (vm == null || !vm.isAdmin || vm.isSaving) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Hapus ${p.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (!mounted || yes != true) return;
    final ok = await vm.deleteProduct(p.id);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      message(vm.actionError ?? 'Gagal menghapus produk');
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<ProductDetailViewModel>();
    final vm = context.watch<ProductViewModel?>();
    final cart = context.watch<CartViewModel?>();
    final p = detail.product;
    final admin = vm?.isAdmin ?? false;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        title: const Text('Detail Produk'),
        backgroundColor: purple,
        foregroundColor: Colors.white,
        actions: [
          if (admin && p != null) ...[
            IconButton(
              tooltip: 'Edit Produk',
              onPressed: vm!.isSaving ? null : () => edit(p),
              icon: const Icon(Icons.edit),
            ),
            IconButton(
              tooltip: 'Hapus Produk',
              onPressed: vm.isSaving == true ? null : () => remove(p),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
          IconButton(
            onPressed: openCart,
            icon: const Icon(Icons.shopping_cart_outlined),
          ),
        ],
      ),
      body: detail.isLoading
          ? const Center(child: CircularProgressIndicator())
          : p == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(detail.errorMessage ?? 'Produk tidak ditemukan'),
                  TextButton(
                    onPressed: () => detail.fetchProductDetail(widget.id),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () => detail.fetchProductDetail(widget.id),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    height: 300,
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    child: ProductImage(product: p),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.categoryName),
                          Text(
                            p.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            p.formattedPrice,
                            style: const TextStyle(
                              fontSize: 24,
                              color: purple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text('Stok: ${p.stock}'),
                          Text('SKU: ${p.sku}'),
                          const Divider(),
                          const Text(
                            'Deskripsi Produk',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(p.description),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: p == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: !p.isAvailable || cart == null || cart.isBusy
                      ? null
                      : () => add(p),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(55),
                  ),
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: Text(
                    !p.isAvailable
                        ? 'Produk Tidak Tersedia'
                        : cart?.isBusy == true
                        ? 'Mohon Tunggu...'
                        : 'Tambah ke Keranjang',
                  ),
                ),
              ),
            ),
    );
  }
}
