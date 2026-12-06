import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/cart_viewmodel.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_summary.dart';

class CartScreen extends StatelessWidget {
  final bool embedded;

  const CartScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final existingViewModel = context.watch<CartViewModel?>();

    final content = _CartView(embedded: embedded);

    // Menggunakan ViewModel yang sudah tersedia.
    if (existingViewModel != null) {
      return content;
    }

    // Cadangan jika dibuka tanpa Provider induk.
    return ChangeNotifierProvider(
      create: (_) => CartViewModel()..fetchCart(),
      child: content,
    );
  }
}

class _CartView extends StatelessWidget {
  final bool embedded;

  const _CartView({required this.embedded});

  static const Color purple = Color(0xFF7952D6);

  // MENAMPILKAN NOTIFIKASI
  void showMessage(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  // DIALOG KONFIRMASI
  Future<bool> showConfirmation(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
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
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  // MENGUBAH JUMLAH PRODUK
  Future<void> changeQuantity(
    BuildContext context,
    Future<bool> Function() action,
  ) async {
    final viewModel = context.read<CartViewModel>();

    final success = await action();

    if (!context.mounted) return;

    if (!success) {
      showMessage(
        context,
        viewModel.actionError ?? 'Gagal mengubah jumlah produk',
        isError: true,
      );
    }
  }

  // MENGHAPUS SATU PRODUK
  Future<void> removeItem(BuildContext context, int id, String name) async {
    final confirmed = await showConfirmation(
      context,
      title: 'Hapus Produk',
      message:
          'Apakah kamu yakin ingin menghapus '
          '$name dari keranjang?',
    );

    if (!confirmed || !context.mounted) return;

    final viewModel = context.read<CartViewModel>();

    final success = await viewModel.removeItem(id);

    if (!context.mounted) return;

    showMessage(
      context,
      success
          ? 'Produk berhasil dihapus'
          : viewModel.actionError ?? 'Gagal menghapus produk',
      isError: !success,
    );
  }

  // MENGOSONGKAN KERANJANG
  Future<void> clearCart(BuildContext context) async {
    final confirmed = await showConfirmation(
      context,
      title: 'Kosongkan Keranjang',
      message:
          'Seluruh produk akan dihapus dari '
          'keranjang. Lanjutkan?',
    );

    if (!confirmed || !context.mounted) return;

    final viewModel = context.read<CartViewModel>();

    final success = await viewModel.clearCart();

    if (!context.mounted) return;

    showMessage(
      context,
      success
          ? 'Keranjang berhasil dikosongkan'
          : viewModel.actionError ?? 'Gagal mengosongkan keranjang',
      isError: !success,
    );
  }

  // HEADER KERANJANG
  Widget buildHeader(BuildContext context, CartViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Keranjang Belanja',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                Text(
                  '${viewModel.totalQuantity} barang',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),

          IconButton(
            tooltip: 'Refresh keranjang',
            onPressed: viewModel.isBusy ? null : viewModel.fetchCart,
            icon: const Icon(Icons.refresh, color: purple),
          ),

          IconButton(
            tooltip: 'Kosongkan keranjang',
            onPressed:
                viewModel.isBusy ||
                    viewModel.isEmpty ||
                    viewModel.errorMessage != null
                ? null
                : () => clearCart(context),
            icon: const Icon(Icons.delete_sweep_outlined, color: Colors.red),
          ),
        ],
      ),
    );
  }

  // TAMPILAN ERROR
  Widget buildError(CartViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),

            const SizedBox(height: 14),

            const Text(
              'Gagal memuat keranjang',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text(
              viewModel.errorMessage ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: viewModel.isBusy ? null : viewModel.fetchCart,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // TAMPILAN KERANJANG KOSONG
  Widget buildEmpty(CartViewModel viewModel) {
    return RefreshIndicator(
      onRefresh: viewModel.fetchCart,
      color: purple,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: constraints.maxHeight,
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 85,
                        color: Colors.grey,
                      ),

                      SizedBox(height: 16),

                      Text(
                        'Keranjang masih kosong',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 8),

                      Text(
                        'Yuk, tambahkan produk '
                        'favoritmu!',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // DAFTAR ITEM KERANJANG
  Widget buildCartList(BuildContext context, CartViewModel viewModel) {
    return RefreshIndicator(
      onRefresh: viewModel.fetchCart,
      color: purple,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: viewModel.items.length,
        itemBuilder: (context, index) {
          final item = viewModel.items[index];

          return CartItemCard(
            key: ValueKey(item.id),
            item: item,
            isBusy: viewModel.isBusy,

            onIncrease: () {
              changeQuantity(context, () => viewModel.increaseQuantity(item));
            },

            onDecrease: () {
              changeQuantity(context, () => viewModel.decreaseQuantity(item));
            },

            onRemove: () {
              removeItem(context, item.id, item.name);
            },
          );
        },
      ),
    );
  }

  // MENENTUKAN STATE TAMPILAN
  Widget buildContent(BuildContext context, CartViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator(color: purple));
    }

    if (viewModel.errorMessage != null) {
      return buildError(viewModel);
    }

    if (viewModel.isEmpty) {
      return buildEmpty(viewModel);
    }

    return buildCartList(context, viewModel);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CartViewModel>();

    final content = ColoredBox(
      color: const Color(0xFFF8F6FC),
      child: Column(
        children: [
          buildHeader(context, viewModel),

          if (viewModel.isUpdating)
            const LinearProgressIndicator(color: purple),

          Expanded(child: buildContent(context, viewModel)),

          if (!viewModel.isEmpty &&
              !viewModel.isLoading &&
              viewModel.errorMessage == null)
            CartSummary(cart: viewModel.cart),
        ],
      ),
    );

    // Jika ditampilkan pada bottom navigation,
    // tidak perlu Scaffold tambahan.
    if (embedded) {
      return content;
    }

    // Jika dibuka dari Detail Produk.
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang'),
        backgroundColor: purple,
        foregroundColor: Colors.white,
      ),
      body: content,
    );
  }
}
