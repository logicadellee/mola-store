<<<<<<< HEAD

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/cart_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const Color purple = Color(0xFF7952D6);

  bool isLoading = true;
  String? errorMessage;

  List<dynamic> cartItems = [];

  // Menyimpan harga produk berdasarkan ID produk
  Map<int, double> productPrices = {};

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  // MENGAMBIL DATA PRODUK DARI API
  Future<void> loadProductPrices() async {
    final response = await ApiService.get('/products');

    List<dynamic> result = [];

    // Mengikuti struktur respons yang digunakan ProductsScreen
    if (response is List) {
      result = response;
    } else if (response is Map) {
      final data = response['data'];

      if (data is List) {
        result = data;
      } else if (data is Map && data['data'] is List) {
        result = data['data'];
      } else if (data is Map && data['products'] is List) {
        result = data['products'];
      } else if (response['products'] is List) {
        result = response['products'];
      }
    }

    final Map<int, double> prices = {};

    for (final product in result) {
      if (product is! Map) continue;

      final id = int.tryParse(
        '${product['id'] ?? product['product_id']}',
      );

      final rawPrice = product['price'];

      final price = rawPrice is num
          ? rawPrice.toDouble()
          : double.tryParse('$rawPrice');

      if (id != null && price != null) {
        prices[id] = price;
      }
    }

    productPrices = prices;
  }

  // MENGAMBIL DATA KERANJANG
  Future<void> loadCart() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await CartService.getCart();

      dynamic result = response;

      if (result is Map) {
        result = result['data'] ??
            result['cart'] ??
            result['items'] ??
            result;
      }

      if (result is Map) {
        result = result['items'] ??
            result['cart_items'] ??
            result['products'] ??
            [];
      }

      // Ambil harga produk dari endpoint yang sama
      // dengan halaman daftar produk.
      await loadProductPrices();

      if (!mounted) return;

      setState(() {
        cartItems = result is List ? result : [];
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

  // MENGAMBIL DATA PRODUK DALAM ITEM KERANJANG
  Map<String, dynamic> getProduct(dynamic item) {
    if (item is! Map) return {};

    final possibleKeys = [
      'product',
      'produk',
      'product_detail',
      'product_data',
    ];

    for (final key in possibleKeys) {
      final value = item[key];

      if (value is Map) {
        return Map<String, dynamic>.from(value);
      }
    }

    return Map<String, dynamic>.from(item);
  }

  // MENGAMBIL ID PRODUK
  int getProductId(dynamic item) {
    if (item is! Map) return 0;

    final product = getProduct(item);

    final value = product['id'] ??
        product['product_id'] ??
        item['product_id'] ??
        item['produk_id'];

    return int.tryParse('$value') ?? 0;
  }

  // MENGAMBIL ID ITEM KERANJANG
  int getItemId(dynamic item) {
    if (item is! Map) return 0;

    final value = item['cart_item_id'] ??
        item['item_id'] ??
        item['id'];

    return int.tryParse('$value') ?? 0;
  }

  // MENGAMBIL JUMLAH PRODUK
  int getQuantity(dynamic item) {
    if (item is! Map) return 1;

    return int.tryParse(
          '${item['quantity'] ?? item['qty'] ?? 1}',
        ) ??
        1;
  }

  // MENGAMBIL HARGA PRODUK
  // Menggunakan harga dari endpoint /products
  double getPrice(dynamic item) {
    if (item is! Map) return 0;

    final productId = getProductId(item);

    // Prioritas utama: harga dari API /products
    if (productPrices.containsKey(productId)) {
      return productPrices[productId]!;
    }

    // Cadangan jika ID produk tidak ditemukan
    final product = getProduct(item);
    final rawPrice = product['price'];

    if (rawPrice is num) {
      return rawPrice.toDouble();
    }

    return double.tryParse('$rawPrice') ?? 0;
  }

  // MENGAMBIL NAMA PRODUK
  String getName(dynamic item) {
    final product = getProduct(item);

    return '${product['name'] ??
        product['nama'] ??
        product['product_name'] ??
        'Produk'}';
  }

  // FORMAT RUPIAH
  String formatRupiah(double value) {
    final formatted = value.toStringAsFixed(0);

    final result = formatted.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $result';
  }

  // TOTAL BELANJA
  double get totalPrice {
    double total = 0;

    for (final item in cartItems) {
      total += getPrice(item) * getQuantity(item);
    }

    return total;
=======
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
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
  }

  // MENGUBAH JUMLAH PRODUK
  Future<void> changeQuantity(
<<<<<<< HEAD
    dynamic item,
    int newQuantity,
  ) async {
    if (newQuantity < 1) return;

    final id = getItemId(item);

    if (id == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID item keranjang tidak ditemukan'),
        ),
      );
      return;
    }

    try {
      await CartService.updateCart(
        cartItemId: id,
        quantity: newQuantity,
      );

      await loadCart();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah jumlah: $e'),
        ),
=======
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
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
      );
    }
  }

<<<<<<< HEAD
  // MENGHAPUS PRODUK
  Future<void> removeItem(dynamic item) async {
    final id = getItemId(item);

    if (id == 0) return;

    try {
      await CartService.removeFromCart(id);

      await loadCart();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk berhasil dihapus dari keranjang'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus produk: $e'),
        ),
      );
    }
  }

  // TAMPILAN ITEM KERANJANG
  Widget buildCartItem(dynamic item) {
    final name = getName(item);
    final price = getPrice(item);
    final quantity = getQuantity(item);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              price > 0
                  ? formatRupiah(price)
                  : 'Harga tidak tersedia dari API',
              style: TextStyle(
                color: price > 0 ? purple : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                IconButton(
                  onPressed: quantity > 1
                      ? () => changeQuantity(item, quantity - 1)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),

                Text(
                  '$quantity',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                IconButton(
                  onPressed: () => changeQuantity(item, quantity + 1),
                  icon: const Icon(Icons.add_circle_outline),
                ),

                const Spacer(),

                IconButton(
                  onPressed: () => removeItem(item),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Subtotal: ${formatRupiah(price * quantity)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
=======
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
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
            ),
          ],
        ),
      ),
    );
  }

<<<<<<< HEAD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text(
          'Keranjang Belanja',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: purple,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: loadCart,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: purple,
              ),
            )
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 55,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: loadCart,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : cartItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            size: 85,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            'Keranjang masih kosong',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Yuk, pilih produk yang kamu inginkan!',
                            style: TextStyle(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: cartItems.length,
                            itemBuilder: (context, index) {
                              return buildCartItem(
                                cartItems[index],
                              );
                            },
                          ),
                        ),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          color: Colors.white,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total Belanja',
                                style: TextStyle(fontSize: 15),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                formatRupiah(totalPrice),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: purple,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
    );
  }
}
=======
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
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
