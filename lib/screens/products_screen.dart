
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<dynamic> products = [];
  bool isLoading = true;
  String? errorMessage;
  int selectedIndex = 0;

  static const Color purple = Color(0xFF7952D6);

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.get('/products');

      List<dynamic> result = [];

      if (response is List) {
        result = response;
      } else if (response is Map) {
        final data = response['data'];

        if (data is List) {
          result = data;
        } else if (data is Map) {
          if (data['data'] is List) {
            result = data['data'];
          } else if (data['products'] is List) {
            result = data['products'];
          }
        } else if (response['products'] is List) {
          result = response['products'];
        }
      }

      if (!mounted) return;

      setState(() {
        products = result;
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

  String formatPrice(dynamic price) {
    final value = double.tryParse(price?.toString() ?? '0') ?? 0;

    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  // MENCOCOKKAN GAMBAR BERDASARKAN DATA PRODUK
  String? getLocalImage(dynamic product) {
    if (product is! Map) return null;

    final searchText = [
      product['name'],
      product['description'],
      product['category'],
      product['brand'],
    ].map((value) {
      if (value is Map) {
        return value.values.join(' ');
      }
      return value?.toString() ?? '';
    }).join(' ').toLowerCase();

    // ASUS
    if (searchText.contains('asus')) {
      return 'assets/images/asus.jpeg';
    }

    // BLOUSE WANITA
    if (searchText.contains('blouse')) {
      return 'assets/images/blousewanita.jpeg';
    }

    // JAKET HOODIE
    if (searchText.contains('hoodie') ||
        searchText.contains('jaket')) {
      return 'assets/images/jakethoodie.jpeg';
    }

    // KEMEJA PRIA
    if (searchText.contains('kemeja')) {
      return 'assets/images/kemejapria.jpeg';
    }

    // LENOVO
    if (searchText.contains('lenovo')) {
      return 'assets/images/lenovo.jpeg';
    }

    // SAMSUNG
    if (searchText.contains('samsung')) {
      return 'assets/images/samsung.jpeg';
    }

    // SEPATU
    if (searchText.contains('sepatu')) {
      return 'assets/images/sepatu.jpeg';
    }

    // SMART TV
    if (searchText.contains('smart tv') ||
        searchText.contains('smarttv') ||
        searchText.contains('televisi')) {
      return 'assets/images/smarttv.jpeg';
    }

    // TAS
    if (searchText.contains('tas')) {
      return 'assets/images/tas.jpeg';
    }

    // XIAOMI
    if (searchText.contains('xiaomi') ||
        searchText.contains('xiomi')) {
      return 'assets/images/xiomi.jpeg';
    }

    return null;
  }

  void openProductDetail(dynamic product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(
          product: product,
        ),
      ),
    );
  }

  void onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  Widget buildProductImage(String? imagePath) {
    if (imagePath == null) {
      return Container(
        width: double.infinity,
        color: const Color(0xFFF1EDF8),
        child: const Icon(
          Icons.shopping_bag_outlined,
          size: 65,
          color: Colors.grey,
        ),
      );
    }

    return Image.asset(
      imagePath,
      width: double.infinity,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: double.infinity,
          color: const Color(0xFFF1EDF8),
          child: const Icon(
            Icons.image_not_supported_outlined,
            size: 55,
            color: Colors.grey,
          ),
        );
      },
    );
  }

  Widget buildProductPage() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(15, 15, 15, 5),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Daftar Produk',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: fetchProducts,
                icon: const Icon(Icons.refresh),
                color: purple,
              ),
            ],
          ),
        ),
        Expanded(
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: purple,
                  ),
                )
              : errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 55,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 12),
                          const Text('Gagal mengambil produk'),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              errorMessage!,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          ElevatedButton(
                            onPressed: fetchProducts,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    )
                  : products.isEmpty
                      ? const Center(
                          child: Text('Belum ada produk tersedia'),
                        )
                      : RefreshIndicator(
                          onRefresh: fetchProducts,
                          child: GridView.builder(
                            padding: const EdgeInsets.all(15),
                            itemCount: products.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                              childAspectRatio: 0.68,
                            ),
                            itemBuilder: (context, index) {
                              final product = products[index];

                              final name =
                                  product['name']?.toString() ??
                                      'Nama Produk';

                              final price = product['price'] ?? 0;
                              final stock = product['stock'] ?? 0;

                              final imagePath =
                                  getLocalImage(product);

                              return Card(
                                color: Colors.white,
                                elevation: 2,
                                clipBehavior: Clip.antiAlias,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: InkWell(
                                  onTap: () =>
                                      openProductDetail(product),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: SizedBox(
                                          width: double.infinity,
                                          child: buildProductImage(
                                            imagePath,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              name,
                                              maxLines: 2,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                            const SizedBox(height: 7),
                                            Text(
                                              formatPrice(price),
                                              style: const TextStyle(
                                                color: purple,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              'Stok: $stock',
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            const Text(
                                              'Lihat Detail →',
                                              style: TextStyle(
                                                color: purple,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      buildProductPage(),
      const CartScreen(),
      const HistoryScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        title: const Text(
          'MOLA STORE',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onItemTapped,
        selectedItemColor: purple,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
            label: 'Produk',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart),
            label: 'Keranjang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            activeIcon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
