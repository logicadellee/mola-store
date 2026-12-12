<<<<<<< HEAD

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/cart_service.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final dynamic product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
=======
import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'cart_screen.dart';

import 'package:provider/provider.dart';

import '../viewmodels/cart_viewmodel.dart';

class ProductDetailScreen extends StatefulWidget {
  final dynamic product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const Color purple = Color(0xFF7952D6);

  Map<String, dynamic>? detail;
  bool isLoading = true;
  bool isAddingToCart = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final id = widget.product['id'] ?? widget.product['product_id'];

      if (id == null) {
        throw Exception('ID produk tidak ditemukan');
      }

      final response = await ApiService.get('/products/$id');

      Map<String, dynamic> result;

      if (response is Map) {
        dynamic data = response['data'] ?? response;

        if (data is Map && data['product'] is Map) {
          data = data['product'];
        }

        if (data is Map) {
          result = Map<String, dynamic>.from(data);
        } else {
          throw Exception('Format data produk tidak sesuai');
        }
      } else {
        throw Exception('Format data produk tidak sesuai');
      }

      if (!mounted) return;

      setState(() {
        detail = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> addToCart() async {
<<<<<<< HEAD
    final product = detail ?? widget.product;

    final id = int.tryParse(
      '${product['id'] ?? product['product_id'] ?? ''}',
    );

    final stock = int.tryParse('${product['stock'] ?? 0}') ?? 0;

    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID produk tidak ditemukan'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maaf, stok produk sedang habis'),
          backgroundColor: Colors.orange,
        ),
      );
=======
    if (isAddingToCart) return;

    final product = detail ?? widget.product;
    final id = int.tryParse('${product['id'] ?? product['product_id'] ?? ''}');
    final stock = int.tryParse('${product['stock'] ?? 0}') ?? 0;

    if (id == null || id <= 0) {
      showCartMessage('ID produk tidak valid', isError: true);
      return;
    }
    if (stock <= 0) {
      showCartMessage('Maaf, stok produk sedang habis', isError: true);
      return;
    }

    final cartViewModel = context.read<CartViewModel?>();
    if (cartViewModel == null) {
      showCartMessage('Keranjang belum tersedia', isError: true);
      return;
    }
    if (cartViewModel.isBusy) {
      showCartMessage('Keranjang sedang diproses. Coba lagi.', isError: true);
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
      return;
    }

    setState(() => isAddingToCart = true);
<<<<<<< HEAD

    try {
      await CartService.addToCart(
        productId: id,
        quantity: 1,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk berhasil ditambahkan ke keranjang!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menambahkan produk: $e'),
          backgroundColor: Colors.red,
        ),
      );
=======
    try {
      final success = await cartViewModel.addToCart(
        productId: id,
        quantity: 1,
        stock: stock,
      );
      if (!mounted) return;
      showCartMessage(
        success
            ? 'Produk berhasil ditambahkan ke keranjang!'
            : cartViewModel.actionError ?? 'Gagal menambahkan produk',
        isError: !success,
      );
    } catch (e) {
      if (!mounted) return;
      showCartMessage('Gagal menambahkan produk: $e', isError: true);
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
    } finally {
      if (mounted) {
        setState(() => isAddingToCart = false);
      }
    }
  }

<<<<<<< HEAD
  String formatPrice(dynamic price) {
    final value = double.tryParse(price.toString()) ?? 0;

    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  String? getImage() {
    final image = detail?['image_url'] ??
        detail?['image'] ??
        detail?['photo'];
=======
  void showCartMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  String formatPrice(dynamic price) {
    final value = double.tryParse(price.toString()) ?? 0;

    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')}';
  }

  String? getImage() {
    final image = detail?['image_url'] ?? detail?['image'] ?? detail?['photo'];
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62

    if (image == null || image.toString().isEmpty) {
      return null;
    }

    final imageUrl = image.toString();

    if (imageUrl.startsWith('http')) {
      return imageUrl;
    }

    if (imageUrl.startsWith('/')) {
      return 'https://mola.forloop.my.id$imageUrl';
    }

    return 'https://mola.forloop.my.id/storage/$imageUrl';
  }

  void openCart() {
<<<<<<< HEAD
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CartScreen(),
=======
    final cartViewModel = context.read<CartViewModel?>();
    if (cartViewModel == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CartScreen()),
      );
      return;
    }

    cartViewModel.fetchCart();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: cartViewModel,
          child: const CartScreen(),
        ),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = detail ?? widget.product;
<<<<<<< HEAD

    final name = product['name']?.toString() ?? 'Nama Produk';
    final description =
        product['description']?.toString() ??
        'Tidak ada deskripsi produk.';
=======
    final cartBusy = context.watch<CartViewModel?>()?.isBusy ?? false;

    final name = product['name']?.toString() ?? 'Nama Produk';
    final description =
        product['description']?.toString() ?? 'Tidak ada deskripsi produk.';
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
    final price = product['price'] ?? 0;
    final stock = int.tryParse('${product['stock'] ?? 0}') ?? 0;

    final imageUrl = getImage();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        title: const Text('Detail Produk'),
        backgroundColor: purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: openCart,
            icon: const Icon(Icons.shopping_cart_outlined),
            tooltip: 'Keranjang Belanja',
          ),
        ],
      ),
      body: isLoading
<<<<<<< HEAD
          ? const Center(
              child: CircularProgressIndicator(color: purple),
            )
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: fetchDetail,
                          child: const Text('Coba Lagi'),
=======
          ? const Center(child: CircularProgressIndicator(color: purple))
          : errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: fetchDetail,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 300,
                    color: Colors.white,
                    child: imageUrl == null
                        ? const Icon(
                            Icons.shopping_bag_outlined,
                            size: 100,
                            color: Colors.grey,
                          )
                        : Image.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.image_not_supported,
                                size: 80,
                                color: Colors.grey,
                              );
                            },
                          ),
                  ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          formatPrice(price),
                          style: const TextStyle(
                            color: purple,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(height: 30),
                        const Text(
                          'Deskripsi Produk',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            const Icon(
                              Icons.inventory_2_outlined,
                              color: purple,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              stock > 0
                                  ? 'Stok tersedia: $stock'
                                  : 'Stok habis',
                              style: TextStyle(
                                fontSize: 15,
                                color: stock > 0 ? Colors.black87 : Colors.red,
                              ),
                            ),
                          ],
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
                        ),
                      ],
                    ),
                  ),
<<<<<<< HEAD
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 300,
                        color: Colors.white,
                        child: imageUrl == null
                            ? const Icon(
                                Icons.shopping_bag_outlined,
                                size: 100,
                                color: Colors.grey,
                              )
                            : Image.network(
                                imageUrl,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.image_not_supported,
                                    size: 80,
                                    color: Colors.grey,
                                  );
                                },
                              ),
                      ),
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              formatPrice(price),
                              style: const TextStyle(
                                color: purple,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Divider(height: 30),
                            const Text(
                              'Deskripsi Produk',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              description,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                const Icon(
                                  Icons.inventory_2_outlined,
                                  color: purple,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  stock > 0
                                      ? 'Stok tersedia: $stock'
                                      : 'Stok habis',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: stock > 0
                                        ? Colors.black87
                                        : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
=======
                ],
              ),
            ),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
      bottomNavigationBar: !isLoading && errorMessage == null
          ? Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
<<<<<<< HEAD
                    onPressed: isAddingToCart || stock <= 0
=======
                    onPressed: isAddingToCart || cartBusy || stock <= 0
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
                        ? null
                        : addToCart,
                    icon: isAddingToCart
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.add_shopping_cart),
                    label: Text(
                      isAddingToCart
                          ? 'Menambahkan...'
                          : stock <= 0
<<<<<<< HEAD
                              ? 'Stok Habis'
                              : 'Tambah ke Keranjang',
=======
                          ? 'Stok Habis'
                          : 'Tambah ke Keranjang',
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      disabledBackgroundColor: Colors.grey,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
