import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../viewmodels/product_viewmodel.dart';
import '../viewmodels/cart_viewmodel.dart';
import '../widgets/product_card.dart';

import 'product_detail_screen.dart';
import 'product_form_screen.dart';
import 'cart_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'categories_screen.dart';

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
    final cart = context.read<CartViewModel>();
    final vm = context.read<ProductViewModel>();

    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: cart),
            ChangeNotifierProvider.value(value: vm),
          ],
          child: ProductDetailScreen(product: product),
        ),
      ),
    );

    if (!mounted) return;

    if (deleted == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // MEMBUKA HALAMAN KELOLA KATEGORI
  Future<void> openCategories() async {
    final vm = context.read<ProductViewModel>();

    if (!vm.isAdmin || vm.isSaving) return;

    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const CategoriesScreen()),
    );

    if (!mounted) return;

    await vm.fetchCategories();

    if (!mounted) return;

    if (vm.selectedCategoryId != null &&
        !vm.categories.any(
          (category) => category.id == vm.selectedCategoryId,
        )) {
      await vm.selectCategory(null);
    } else {
      await vm.fetchProducts();
    }

    if (mounted) {
      _searchController.text = vm.keyword;
    }
  }

  // MEMBUKA FORM TAMBAH PRODUK
  Future<void> openProductForm() async {
    final vm = context.read<ProductViewModel>();

    if (!vm.isAdmin || vm.isSaving) return;

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: vm,
          child: const ProductFormScreen(),
        ),
      ),
    );

    if (!mounted || saved != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Produk berhasil ditambahkan'),
        backgroundColor: Colors.green,
      ),
    );
  }

  // PENCARIAN PRODUK
  void searchProduct() {
    FocusScope.of(context).unfocus();

    context.read<ProductViewModel>().searchProducts(_searchController.text);
  }

  // RESET SEMUA FILTER
  void resetFilters() {
    _searchController.clear();

    FocusScope.of(context).unfocus();

    context.read<ProductViewModel>().resetFilters();
  }

  // MEMBUKA FILTER HARGA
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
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
        ),
      ),
    );
  }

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
              selectedColor: purple.withAlpha(35),
              onSelected: (_) async {
                await viewModel.selectCategory(null);

                if (mounted) {
                  _searchController.text = viewModel.keyword;
                }
              },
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

  // HEADER HALAMAN PRODUK
  Widget buildProductHeader(ProductViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daftar Produk',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),

              IconButton(
                tooltip: 'Refresh',
                onPressed: viewModel.isLoading || viewModel.isSaving
                    ? null
                    : viewModel.refresh,
                icon: const Icon(Icons.refresh, color: purple),
              ),
            ],
          ),

          const SizedBox(height: 8),

          if (viewModel.isLoadingRole)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: LinearProgressIndicator(),
            ),

          if (viewModel.roleError != null)
            TextButton(
              onPressed: viewModel.fetchRole,
              child: const Text('Role gagal dimuat - coba lagi'),
            ),

          // MENU KHUSUS ADMIN
          if (viewModel.isAdmin)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: purple.withAlpha(18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: purple.withAlpha(45)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.admin_panel_settings,
                      color: purple,
                      size: 28,
                    ),

                    const SizedBox(width: 10),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mode Admin',
                            style: TextStyle(
                              color: purple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Kelola produk dan kategori',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      tooltip: 'Kelola Kategori',
                      onPressed: viewModel.isSaving ? null : openCategories,
                      icon: const Icon(Icons.category_outlined, color: purple),
                    ),
                  ],
                ),
              ),
            ),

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
              onPressed: viewModel.fetchProducts,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // TAMPILAN PRODUK KOSONG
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

  // PAGINATION PRODUK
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

  // GRID DAFTAR PRODUK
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

          SizedBoxSliver(height: viewModel.isAdmin ? 70 : 10),
        ],
      ),
    );
  }

  // HALAMAN UTAMA PRODUK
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
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProductViewModel>();

    final List<Widget> pages = [
      buildProductPage(viewModel),
      const CartScreen(embedded: true),
      const HistoryScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),

      // APP BAR
      appBar: AppBar(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        title: const Text(
          'MOLA STORE',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (selectedIndex == 0 && viewModel.isAdmin)
            IconButton(
              tooltip: 'Kelola Kategori',
              onPressed: viewModel.isSaving ? null : openCategories,
              icon: const Icon(Icons.category_outlined),
            ),
        ],
      ),

      // TOMBOL TAMBAH PRODUK KHUSUS ADMIN
      floatingActionButton: selectedIndex == 0 && viewModel.isAdmin
          ? FloatingActionButton.extended(
              onPressed: viewModel.isSaving ? null : openProductForm,
              backgroundColor: purple,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Produk'),
            )
          : null,

      // MENAMPILKAN HALAMAN SESUAI NAVIGASI
      body: IndexedStack(index: selectedIndex, children: pages),

      // NAVIGASI BAWAH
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

// MEMBERIKAN JARAK DI BAGIAN BAWAH GRID
class SizedBoxSliver extends StatelessWidget {
  final double height;

  const SizedBoxSliver({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(child: SizedBox(height: height));
  }
}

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

  // VALIDASI INPUT HARGA
  String? validatePrice(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return null;

    final price = double.tryParse(text);

    if (price == null || !price.isFinite || price < 0) {
      return 'Masukkan harga yang valid';
    }

    return null;
  }

  // MENERAPKAN FILTER HARGA
  void applyFilter() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final min = double.tryParse(_minController.text.trim());

    final max = double.tryParse(_maxController.text.trim());

    if (min != null && max != null && max < min) {
      return;
    }

    Navigator.pop(context, <String, double?>{'min': min, 'max': max});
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

                  if (error != null) {
                    return error;
                  }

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
