<<<<<<< HEAD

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
=======
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../viewmodels/product_viewmodel.dart';
import '../widgets/product_card.dart';
import '../viewmodels/cart_viewmodel.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductViewModel()..initialize()),
        ChangeNotifierProvider(create: (_) => CartViewModel()..fetchCart()),
      ],
      child: const _ProductsView(),
    );
  }
}

class _ProductsView extends StatefulWidget {
  const _ProductsView();

  @override
  State<_ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<_ProductsView> {
  static const Color purple = Color(0xFF7952D6);

  final TextEditingController _searchController = TextEditingController();

  int selectedIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // MEMBUKA DETAIL PRODUK
  Future<void> openProductDetail(ProductModel product) async {
    final cartViewModel = context.read<CartViewModel>();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: cartViewModel,
          child: ProductDetailScreen(
            product: {
              ...product.toJson(),
              'id': product.id,
              'image_url': product.imageUrl,
              'category': {
                'id': product.categoryId,
                'name': product.categoryName,
              },
            },
          ),
        ),
      ),
    );

    if (!mounted) return;
    await context.read<ProductViewModel>().fetchProducts();
  }

  // MENJALANKAN PENCARIAN
  void searchProduct() {
    FocusScope.of(context).unfocus();

    context.read<ProductViewModel>().searchProducts(_searchController.text);
  }

  // RESET FILTER
  void resetFilters() {
    _searchController.clear();

    FocusScope.of(context).unfocus();

    context.read<ProductViewModel>().resetFilters();
  }

  // DIALOG FILTER HARGA
  Future<void> showPriceFilter() async {
    final viewModel = context.read<ProductViewModel>();

    final result = await showDialog<Map<String, double?>>(
      context: context,
      builder: (context) {
        return _PriceFilterDialog(
          minPrice: viewModel.minPrice,
          maxPrice: viewModel.maxPrice,
        );
      },
    );

    if (!mounted || result == null) return;

    try {
      await viewModel.setPriceFilter(
        minPrice: result['min'],
        maxPrice: result['max'],
      );

      if (mounted) {
        _searchController.text = viewModel.keyword;
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  // SEARCH BAR
  Widget buildSearchBar() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => searchProduct(),
      decoration: InputDecoration(
        hintText: 'Cari produk...',
        filled: true,
        fillColor: Colors.white,
        prefixIcon: const Icon(Icons.search, color: purple),
        suffixIcon: IconButton(
          tooltip: 'Cari produk',
          onPressed: searchProduct,
          icon: const Icon(Icons.arrow_forward, color: purple),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
        ),
      ),
    );
  }

<<<<<<< HEAD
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
=======
  // FILTER KATEGORI
  Widget buildCategoryFilter(ProductViewModel viewModel) {
    if (viewModel.isLoadingCategories) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: LinearProgressIndicator(),
      );
    }

    if (viewModel.categoryError != null) {
      return Row(
        children: [
          const Expanded(
            child: Text(
              'Kategori gagal dimuat',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: viewModel.fetchCategories,
            child: const Text('Coba lagi'),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Semua'),
              selected: viewModel.selectedCategoryId == null,
              onSelected: (_) async {
                await viewModel.selectCategory(null);

                if (mounted) {
                  _searchController.text = viewModel.keyword;
                }
              },
              selectedColor: purple.withAlpha(35),
            ),
          ),

          ...viewModel.categories.map((category) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(category.name),
                selected: viewModel.selectedCategoryId == category.id,
                selectedColor: purple.withAlpha(35),
                onSelected: (selected) async {
                  await viewModel.selectCategory(selected ? category.id : null);

                  if (mounted) {
                    _searchController.text = viewModel.keyword;
                  }
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  // HEADER PRODUK DAN FILTER
  Widget buildProductHeader(ProductViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
            children: [
              const Expanded(
                child: Text(
                  'Daftar Produk',
<<<<<<< HEAD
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
=======
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),

              IconButton(
                tooltip: 'Refresh',
                onPressed: viewModel.isLoading ? null : viewModel.refresh,
                icon: const Icon(Icons.refresh, color: purple),
              ),
            ],
          ),

          const SizedBox(height: 8),

          buildSearchBar(),

          const SizedBox(height: 12),

          buildCategoryFilter(viewModel),

          Row(
            children: [
              OutlinedButton.icon(
                onPressed: showPriceFilter,
                icon: const Icon(Icons.tune, size: 18),
                label: Text(
                  viewModel.minPrice != null || viewModel.maxPrice != null
                      ? 'Harga difilter'
                      : 'Filter Harga',
                ),
              ),

              const Spacer(),

              if (viewModel.hasFilter)
                TextButton(onPressed: resetFilters, child: const Text('Reset')),
            ],
          ),

          if (!viewModel.isLoading && viewModel.errorMessage == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(
                '${viewModel.products.length} produk ditampilkan',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
        ],
      ),
    );
  }

  // TAMPILAN ERROR
  Widget buildError(ProductViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 55),

            const SizedBox(height: 12),

            Text(
              viewModel.errorMessage ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 15),

            ElevatedButton.icon(
              onPressed: searchProduct,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // TAMPILAN JIKA PRODUK KOSONG
  Widget buildEmpty(ProductViewModel viewModel) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.inventory_2_outlined, size: 65, color: Colors.grey),

          const SizedBox(height: 12),

          const Text(
            'Produk tidak ditemukan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),

          const SizedBox(height: 8),

          const Text(
            'Coba gunakan kata kunci atau filter lain.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),

          if (viewModel.hasFilter)
            TextButton(
              onPressed: resetFilters,
              child: const Text('Reset Filter'),
            ),
        ],
      ),
    );
  }

  // TOMBOL PAGINATION
  Widget buildLoadMore(ProductViewModel viewModel) {
    if (viewModel.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (!viewModel.hasMore && viewModel.loadMoreError == null) {
      return const SizedBox(height: 20);
    }

    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          if (viewModel.loadMoreError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                viewModel.loadMoreError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),

          OutlinedButton.icon(
            onPressed: viewModel.loadMore,
            icon: const Icon(Icons.expand_more),
            label: Text(
              viewModel.loadMoreError != null
                  ? 'Coba Lagi'
                  : 'Muat Lebih Banyak',
            ),
          ),
        ],
      ),
    );
  }

  // GRID PRODUK
  Widget buildProductGrid(ProductViewModel viewModel) {
    return RefreshIndicator(
      onRefresh: viewModel.refresh,
      color: purple,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(15),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final product = viewModel.products[index];

                return ProductCard(
                  product: product,
                  onTap: () {
                    openProductDetail(product);
                  },
                );
              }, childCount: viewModel.products.length),
            ),
          ),

          SliverToBoxAdapter(child: buildLoadMore(viewModel)),
        ],
      ),
    );
  }

  // HALAMAN PRODUK
  Widget buildProductPage(ProductViewModel viewModel) {
    return Column(
      children: [
        buildProductHeader(viewModel),

        Expanded(
          child: viewModel.isLoading
              ? const Center(child: CircularProgressIndicator(color: purple))
              : viewModel.errorMessage != null
              ? buildError(viewModel)
              : viewModel.products.isEmpty
              ? buildEmpty(viewModel)
              : buildProductGrid(viewModel),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    final List<Widget> pages = [
      buildProductPage(),
      const CartScreen(),
      const HistoryScreen(),
=======
    final viewModel = context.watch<ProductViewModel>();

    final List<Widget> pages = [
      buildProductPage(viewModel),
      const CartScreen(embedded: true),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
<<<<<<< HEAD
=======

>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
      appBar: AppBar(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        title: const Text(
          'MOLA STORE',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
<<<<<<< HEAD
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onItemTapped,
=======

      body: IndexedStack(index: selectedIndex, children: pages),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });

          if (index == 1) {
            context.read<CartViewModel>().fetchCart();
          }
        },
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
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
<<<<<<< HEAD
=======

>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart),
            label: 'Keranjang',
          ),
<<<<<<< HEAD
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            activeIcon: Icon(Icons.history),
            label: 'Riwayat',
          ),
=======

>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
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
<<<<<<< HEAD
=======

// DIALOG FILTER HARGA
class _PriceFilterDialog extends StatefulWidget {
  final double? minPrice;
  final double? maxPrice;

  const _PriceFilterDialog({this.minPrice, this.maxPrice});

  @override
  State<_PriceFilterDialog> createState() => _PriceFilterDialogState();
}

class _PriceFilterDialogState extends State<_PriceFilterDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _minController;
  late final TextEditingController _maxController;

  @override
  void initState() {
    super.initState();

    _minController = TextEditingController(
      text: widget.minPrice?.toStringAsFixed(0) ?? '',
    );

    _maxController = TextEditingController(
      text: widget.maxPrice?.toStringAsFixed(0) ?? '',
    );
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  String? validatePrice(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return null;

    final price = double.tryParse(text);

    if (price == null || !price.isFinite || price < 0) {
      return 'Masukkan harga yang valid';
    }

    return null;
  }

  void applyFilter() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.pop(context, <String, double?>{
      'min': double.tryParse(_minController.text.trim()),
      'max': double.tryParse(_maxController.text.trim()),
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filter Harga'),

      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _minController,
                keyboardType: TextInputType.number,
                validator: validatePrice,
                decoration: const InputDecoration(
                  labelText: 'Harga Minimum',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: _maxController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  final error = validatePrice(value);

                  if (error != null) return error;

                  final min = double.tryParse(_minController.text.trim());

                  final max = double.tryParse(value?.trim() ?? '');

                  if (min != null && max != null && max < min) {
                    return 'Maksimum harus >= minimum';
                  }

                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Harga Maksimum',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context, <String, double?>{'min': null, 'max': null});
          },
          child: const Text('Reset'),
        ),

        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Batal'),
        ),

        ElevatedButton(onPressed: applyFilter, child: const Text('Terapkan')),
      ],
    );
  }
}
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
