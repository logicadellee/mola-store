import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category_model.dart';
import '../viewmodels/category_viewmodel.dart';
import 'category_form_screen.dart';
import 'category_detail_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CategoryViewModel()..fetchCategories(),
      child: const _CategoriesView(),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  const _CategoriesView();

  static const purple = Color(0xFF7952D6);

  Future<void> _openForm(
    BuildContext context, {
    CategoryModel? category,
  }) async {
    final vm = context.read<CategoryViewModel>();

    if (!vm.isAdmin || vm.isBusy) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: vm,
          child: CategoryFormScreen(category: category),
        ),
      ),
    );

    if (!context.mounted) return;

    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            category == null
                ? 'Kategori berhasil ditambahkan'
                : 'Kategori berhasil diperbarui',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _openDetail(BuildContext context, CategoryModel category) async {
    final vm = context.read<CategoryViewModel>();

    if (vm.isBusy) return;

    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: vm,
          child: CategoryDetailScreen(categoryId: category.id),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, CategoryModel category) async {
    final vm = context.read<CategoryViewModel>();

    if (!vm.isAdmin || vm.isBusy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kategori'),
        content: Text(
          'Hapus kategori "${category.name}"? '
          'Kategori yang masih memiliki produk '
          'tidak dapat dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final success = await vm.deleteCategory(category.id);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Kategori berhasil dihapus'
              : vm.actionError ?? 'Gagal menghapus kategori',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  Widget _categoryImage(CategoryModel category) {
    final url = category.imageUrl;

    const placeholder = Icon(Icons.category_outlined, color: purple, size: 30);

    return Container(
      width: 55,
      height: 55,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: purple.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: url != null && url.isNotEmpty
          ? Image.network(
              url,
              fit: BoxFit.cover,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              errorBuilder: (_, error, stackTrace) => placeholder,
            )
          : placeholder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CategoryViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        title: const Text('Kelola Kategori'),
        backgroundColor: purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: vm.isBusy ? null : vm.fetchCategories,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: vm.isAdmin
          ? FloatingActionButton.extended(
              backgroundColor: purple,
              foregroundColor: Colors.white,
              onPressed: vm.isBusy ? null : () => _openForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Kategori'),
            )
          : null,
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : vm.errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(vm.errorMessage!, textAlign: TextAlign.center),
                    TextButton(
                      onPressed: vm.fetchCategories,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          : !vm.isAdmin
          ? const Center(child: Text('Akses khusus admin'))
          : vm.categories.isEmpty
          ? const Center(child: Text('Belum ada kategori aktif'))
          : RefreshIndicator(
              onRefresh: vm.fetchCategories,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(15, 15, 15, 90),
                itemCount: vm.categories.length,
                itemBuilder: (context, index) {
                  final category = vm.categories[index];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: _categoryImage(category),
                      title: Text(
                        category.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        category.isActive ? 'Aktif' : 'Tidak Aktif',
                      ),
                      onTap: vm.isBusy
                          ? null
                          : () => _openDetail(context, category),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit',
                            onPressed: vm.isBusy
                                ? null
                                : () => _openForm(context, category: category),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: purple,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Hapus',
                            onPressed: vm.isBusy
                                ? null
                                : () => _delete(context, category),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
