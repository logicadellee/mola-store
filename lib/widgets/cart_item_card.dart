import 'package:flutter/material.dart';

import '../models/cart_item_model.dart';

class CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final bool isBusy;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  const CartItemCard({
    super.key,
    required this.item,
    required this.isBusy,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  static const Color purple = Color(0xFF7952D6);

  String? getLocalImage() {
    final name = item.name.toLowerCase();

    if (name.contains('asus')) {
      return 'assets/images/asus.jpeg';
    }

    if (name.contains('blouse')) {
      return 'assets/images/blousewanita.jpeg';
    }

    if (name.contains('hoodie') || name.contains('jaket')) {
      return 'assets/images/jakethoodie.jpeg';
    }

    if (name.contains('kemeja')) {
      return 'assets/images/kemejapria.jpeg';
    }

    if (name.contains('lenovo')) {
      return 'assets/images/lenovo.jpeg';
    }

    if (name.contains('samsung')) {
      return 'assets/images/samsung.jpeg';
    }

    if (name.contains('sepatu')) {
      return 'assets/images/sepatu.jpeg';
    }

    if (name.contains('smart tv') ||
        name.contains('smarttv') ||
        name.contains('televisi')) {
      return 'assets/images/smarttv.jpeg';
    }

    if (name.contains('tas')) {
      return 'assets/images/tas.jpeg';
    }

    if (name.contains('xiaomi') || name.contains('xiomi')) {
      return 'assets/images/xiomi.jpeg';
    }

    return null;
  }

  Widget buildPlaceholder() {
    return const Center(
      child: Icon(Icons.shopping_bag_outlined, size: 40, color: Colors.grey),
    );
  }

  Widget buildLocalImage() {
    final path = getLocalImage();

    if (path == null) {
      return buildPlaceholder();
    }

    return Image.asset(
      path,
      width: 69,
      height: 69,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return buildPlaceholder();
      },
    );
  }

  Widget buildImage() {
    final imageUrl = item.imageUrl;

    return Container(
      width: 85,
      height: 85,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EDF8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: imageUrl == null || imageUrl.isEmpty
          ? buildLocalImage()
          : Image.network(
              imageUrl,
              key: ValueKey(imageUrl),
              width: 69,
              height: 69,
              fit: BoxFit.contain,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              loadingBuilder: (context, child, progress) {
                if (progress == null) {
                  return child;
                }

                return const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: purple,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return buildLocalImage();
              },
            ),
    );
  }

  Widget buildQuantityButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: 36,
      height: 36,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          foregroundColor: purple,
          side: const BorderSide(color: Color(0xFFDCD3EF)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }

  Widget buildQuantityControls() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        buildQuantityButton(
          icon: Icons.remove,
          onPressed: isBusy || !item.canDecrease ? null : onDecrease,
        ),
        SizedBox(
          width: 42,
          child: Text(
            '${item.quantity}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        buildQuantityButton(
          icon: Icons.add,
          onPressed: isBusy || !item.canIncrease ? null : onIncrease,
        ),
      ],
    );
  }

  Widget buildSubtotal() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Text(
          'Subtotal',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        Text(
          item.formattedSubtotal,
          textAlign: TextAlign.end,
          style: const TextStyle(fontWeight: FontWeight.bold, color: purple),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildImage(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.formattedPrice,
                        style: const TextStyle(
                          color: purple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.stock == null
                            ? 'Stok belum tersedia'
                            : 'Stok: ${item.stock}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Hapus produk',
                  onPressed: isBusy ? null : onRemove,
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 250) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: buildQuantityControls(),
                      ),
                      const SizedBox(height: 10),
                      buildSubtotal(),
                    ],
                  );
                }

                return Row(
                  children: [
                    buildQuantityControls(),
                    const SizedBox(width: 12),
                    Expanded(child: buildSubtotal()),
                  ],
                );
              },
            ),
            if (item.stock != null && item.quantity > item.stock!)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  'Jumlah barang melebihi stok tersedia',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
