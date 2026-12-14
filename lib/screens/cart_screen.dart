import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/cart_viewmodel.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_summary.dart';

class CartScreen extends StatelessWidget {
  final bool embedded;

  const CartScreen({super.key, this.embedded = false});

  static const Color purple = Color(0xFF7952D6);

  @override
  Widget build(BuildContext context) {
    final existingViewModel = context.watch<CartViewModel?>();

    if (existingViewModel != null) {
      return _CartView(embedded: embedded);
    }

    return ChangeNotifierProvider(
      create: (_) => CartViewModel()..fetchCart(),
      child: _CartView(embedded: embedded),
    );
  }
}

class _CartView extends StatelessWidget {
  final bool embedded;

  const _CartView({required this.embedded});

  static const Color purple = Color(0xFF7952D6);

  void showMessage(
    BuildContext context,
    String message, {
    bool isError = false,
    bool isWarning = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Colors.red
            : isWarning
            ? Colors.orange.shade800
            : Colors.green,
      ),
    );
  }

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
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Ya'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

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
    } else if (viewModel.needsRefresh) {
      showMessage(
        context,
        'Jumlah berhasil diubah. '
        'Silakan refresh keranjang.',
        isWarning: true,
      );
    }
  }

  Future<void> removeItem(BuildContext context, int id, String name) async {
    final confirmed = await showConfirmation(
      context,
      title: 'Hapus Produk',
      message: 'Hapus $name dari keranjang?',
    );

    if (!confirmed || !context.mounted) return;

    final viewModel = context.read<CartViewModel>();

    final success = await viewModel.removeItem(id);

    if (!context.mounted) return;

    showMessage(
      context,
      success
          ? viewModel.needsRefresh
                ? 'Produk dihapus. Silakan refresh.'
                : 'Produk berhasil dihapus'
          : viewModel.actionError ?? 'Gagal menghapus produk',
      isError: !success,
      isWarning: success && viewModel.needsRefresh,
    );
  }

  Future<void> clearCart(BuildContext context) async {
    final confirmed = await showConfirmation(
      context,
      title: 'Kosongkan Keranjang',
      message: 'Semua produk akan dihapus. Lanjutkan?',
    );

    if (!confirmed || !context.mounted) return;

    final viewModel = context.read<CartViewModel>();

    final success = await viewModel.clearCart();

    if (!context.mounted) return;

    showMessage(
      context,
      success
          ? viewModel.needsRefresh
                ? 'Keranjang dikosongkan. Silakan refresh.'
                : 'Keranjang berhasil dikosongkan'
          : viewModel.actionError ?? 'Gagal mengosongkan keranjang',
      isError: !success,
      isWarning: success && viewModel.needsRefresh,
    );
  }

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
                viewModel.isBusy || viewModel.isEmpty || viewModel.needsRefresh
                ? null
                : () => clearCart(context),
            icon: const Icon(Icons.delete_sweep_outlined, color: Colors.red),
          ),
        ],
      ),
    );
  }

  Widget buildWarning(CartViewModel viewModel) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber, color: Colors.orange),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Data perlu diperbarui',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(viewModel.errorMessage ?? 'Silakan refresh keranjang.'),
          TextButton.icon(
            onPressed: viewModel.isBusy ? null : viewModel.fetchCart,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh Sekarang'),
          ),
        ],
      ),
    );
  }

  Widget buildError(CartViewModel viewModel) {
    return RefreshIndicator(
      onRefresh: viewModel.fetchCart,
      color: purple,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 35),
          const Icon(Icons.error_outline, size: 60, color: Colors.red),
          const SizedBox(height: 14),
          const Text(
            'Gagal memuat keranjang',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            viewModel.errorMessage ?? 'Terjadi kesalahan',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton.icon(
              onPressed: viewModel.isBusy ? null : viewModel.fetchCart,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmpty(CartViewModel viewModel) {
    return RefreshIndicator(
      onRefresh: viewModel.fetchCart,
      color: purple,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: const [
          SizedBox(height: 70),
          Icon(Icons.shopping_cart_outlined, size: 85, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Keranjang masih kosong',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Yuk, tambahkan produk favoritmu!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget buildCartList(BuildContext context, CartViewModel viewModel) {
    final showWarning = viewModel.needsRefresh;

    return RefreshIndicator(
      onRefresh: viewModel.fetchCart,
      color: purple,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: viewModel.items.length + (showWarning ? 1 : 0),
        itemBuilder: (context, index) {
          if (showWarning && index == 0) {
            return buildWarning(viewModel);
          }

          final itemIndex = showWarning ? index - 1 : index;

          final item = viewModel.items[itemIndex];

          return CartItemCard(
            key: ValueKey(item.id),
            item: item,
            isBusy: viewModel.isBusy || viewModel.needsRefresh,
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

  Widget buildContent(BuildContext context, CartViewModel viewModel) {
    if (viewModel.isLoading && viewModel.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: purple));
    }

    if (viewModel.errorMessage != null && viewModel.isEmpty) {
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
          if (viewModel.isBusy) const LinearProgressIndicator(color: purple),
          Expanded(child: buildContent(context, viewModel)),
          if (!viewModel.isEmpty && !viewModel.needsRefresh)
            CartSummary(cart: viewModel.cart),
        ],
      ),
    );

    if (embedded) {
      return content;
    }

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
