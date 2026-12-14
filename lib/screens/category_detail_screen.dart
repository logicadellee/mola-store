import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/category_viewmodel.dart';

class CategoryDetailScreen extends StatefulWidget {
  final int categoryId;

  const CategoryDetailScreen({super.key, required this.categoryId});

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  static const purple = Color(0xFF7952D6);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CategoryViewModel>().fetchDetail(widget.categoryId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CategoryViewModel>();
    final category = vm.selectedCategory;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        title: const Text('Detail Kategori'),
      ),
      body: vm.isLoadingDetail
          ? const Center(child: CircularProgressIndicator())
          : category == null || category.id != widget.categoryId
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(vm.detailError ?? 'Memuat kategori...'),
                  TextButton(
                    onPressed: () {
                      vm.fetchDetail(widget.categoryId);
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: purple.withAlpha(20),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: category.imageUrl != null
                      ? Image.network(
                          category.imageUrl!,
                          fit: BoxFit.contain,
                          webHtmlElementStrategy:
                              WebHtmlElementStrategy.fallback,
                          errorBuilder: (_, error, stackTrace) => const Icon(
                            Icons.category,
                            size: 70,
                            color: purple,
                          ),
                        )
                      : const Icon(Icons.category, size: 70, color: purple),
                ),

                const SizedBox(height: 20),

                Text(
                  category.name,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                Card(
                  child: ListTile(
                    leading: const Icon(Icons.tag),
                    title: const Text('Slug'),
                    subtitle: Text(category.slug),
                  ),
                ),

                Card(
                  child: ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Deskripsi'),
                    subtitle: Text(
                      category.description.isEmpty ? '-' : category.description,
                    ),
                  ),
                ),

                Card(
                  child: ListTile(
                    leading: Icon(
                      category.isActive ? Icons.check_circle : Icons.cancel,
                      color: category.isActive ? Colors.green : Colors.red,
                    ),
                    title: const Text('Status'),
                    subtitle: Text(category.isActive ? 'Aktif' : 'Tidak Aktif'),
                  ),
                ),
              ],
            ),
    );
  }
}
