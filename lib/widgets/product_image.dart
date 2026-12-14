import 'package:flutter/material.dart';

import '../models/product_model.dart';

class ProductImage extends StatelessWidget {
  final ProductModel product;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.product,
    this.fit = BoxFit.contain,
  });

  // MENCOCOKKAN GAMBAR LOKAL
  String? getLocalImage() {
    final searchText = [
      product.name,
      product.description,
      product.categoryName,
    ].join(' ').toLowerCase();

    if (searchText.contains('asus')) {
      return 'assets/images/asus.jpeg';
    }

    if (searchText.contains('blouse')) {
      return 'assets/images/blousewanita.jpeg';
    }

    if (searchText.contains('hoodie') || searchText.contains('jaket')) {
      return 'assets/images/jakethoodie.jpeg';
    }

    if (searchText.contains('kemeja')) {
      return 'assets/images/kemejapria.jpeg';
    }

    if (searchText.contains('lenovo')) {
      return 'assets/images/lenovo.jpeg';
    }

    if (searchText.contains('samsung')) {
      return 'assets/images/samsung.jpeg';
    }

    if (searchText.contains('sepatu')) {
      return 'assets/images/sepatu.jpeg';
    }

    if (searchText.contains('smart tv') ||
        searchText.contains('smarttv') ||
        searchText.contains('televisi')) {
      return 'assets/images/smarttv.jpeg';
    }

    if (searchText.contains('tas')) {
      return 'assets/images/tas.jpeg';
    }

    if (searchText.contains('xiaomi') || searchText.contains('xiomi')) {
      return 'assets/images/xiomi.jpeg';
    }

    return null;
  }

  // TAMPILAN JIKA GAMBAR TIDAK TERSEDIA
  Widget buildPlaceholder() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF1EDF8),
      child: const Center(
        child: Icon(Icons.shopping_bag_outlined, size: 55, color: Colors.grey),
      ),
    );
  }

  // MENAMPILKAN GAMBAR LOKAL
  Widget buildLocalImage() {
    final imagePath = getLocalImage();

    if (imagePath == null) {
      return buildPlaceholder();
    }

    return Image.asset(
      imagePath,
      width: double.infinity,
      height: double.infinity,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return buildPlaceholder();
      },
    );
  }

  // MENAMPILKAN GAMBAR DARI API
  @override
  Widget build(BuildContext context) {
    final imageUrl = product.imageUrl;

    if (imageUrl == null || imageUrl.isEmpty) {
      return buildLocalImage();
    }

    return Image.network(
      imageUrl,
      key: ValueKey(imageUrl),
      width: double.infinity,
      height: double.infinity,
      fit: fit,

      // MENGATASI MASALAH GAMBAR PADA FLUTTER WEB
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,

      errorBuilder: (context, error, stackTrace) {
        debugPrint('Gagal memuat gambar produk: $error');
        return buildLocalImage();
      },

      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }

        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      },
    );
  }
}
