import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/history_viewmodel.dart';
import '../widgets/history_card.dart';
import 'history_detail_screen.dart';

class HistoryScreen extends StatelessWidget {
  final bool embedded;

  const HistoryScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final existingViewModel = context.watch<HistoryViewModel?>();

    final content = _HistoryView(embedded: embedded);

    if (existingViewModel != null) {
      return content;
    }

    return ChangeNotifierProvider(
      create: (_) => HistoryViewModel()..fetchHistories(),
      child: content,
    );
  }
}

class _HistoryView extends StatefulWidget {
  final bool embedded;

  const _HistoryView({required this.embedded});

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  static const Color purple = Color(0xFF7952D6);

  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void openDetail(int id) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HistoryDetailScreen(historyId: id)),
    );
  }

  Future<void> resetFilters() async {
    searchController.clear();

    await context.read<HistoryViewModel>().resetFilters();
  }

  String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> selectDateRange(HistoryViewModel viewModel) async {
    final now = DateTime.now();

    final result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: viewModel.dateFrom != null && viewModel.dateTo != null
          ? DateTimeRange(start: viewModel.dateFrom!, end: viewModel.dateTo!)
          : null,
      helpText: 'Pilih Rentang Tanggal',
      saveText: 'Terapkan',
    );

    if (result == null || !mounted) return;

    await viewModel.setDateRange(result.start, result.end);
  }

  Future<void> selectActivity(HistoryViewModel viewModel) async {
    final controller = TextEditingController(
      text: viewModel.selectedFilter ?? '',
    );

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Filter Aktivitas'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Jenis aktivitas',
              hintText: 'Contoh: login',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, controller.text.trim()),
              child: const Text('Terapkan'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result == null || !mounted) return;

    await viewModel.selectFilter(result.isEmpty ? null : result);
  }

  Widget buildHeader(HistoryViewModel viewModel) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Riwayat Aktivitas',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              Text(
                '${viewModel.totalHistories} riwayat dimuat',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Refresh riwayat',
          onPressed: viewModel.isLoading ? null : viewModel.refresh,
          icon: const Icon(Icons.refresh, color: purple),
        ),
      ],
    );
  }

  Widget buildSearch(HistoryViewModel viewModel) {
    return TextField(
      controller: searchController,
      onChanged: viewModel.searchHistories,
      decoration: InputDecoration(
        hintText: 'Cari riwayat aktivitas...',
        prefixIcon: const Icon(Icons.search, color: purple),
        suffixIcon: viewModel.keyword.isNotEmpty
            ? IconButton(
                onPressed: () {
                  searchController.clear();
                  viewModel.searchHistories('');
                },
                icon: const Icon(Icons.close),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget buildActivityFilters(HistoryViewModel viewModel) {
    final filters = <String?, String>{
      null: 'Semua',
      for (final activity in viewModel.activityFilters) activity: activity,
    };

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: filters.entries.map((entry) {
          final selected = viewModel.selectedFilter == entry.key;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(entry.value),
              selected: selected,
              showCheckmark: false,
              selectedColor: purple,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(color: selected ? Colors.white : purple),
              onSelected: viewModel.isLoading
                  ? null
                  : (_) => viewModel.selectFilter(entry.key),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget buildDateFilter(HistoryViewModel viewModel) {
    final from = viewModel.dateFrom;
    final to = viewModel.dateTo;

    final hasDate = from != null && to != null;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: viewModel.isLoading
              ? null
              : () => selectDateRange(viewModel),
          icon: const Icon(Icons.calendar_month, size: 18),
          label: Text(
            hasDate
                ? '${formatDate(from)} - ${formatDate(to)}'
                : 'Filter Tanggal',
          ),
        ),
        OutlinedButton.icon(
          onPressed: viewModel.isLoading
              ? null
              : () => selectActivity(viewModel),
          icon: const Icon(Icons.filter_list),
          label: const Text('Aktivitas'),
        ),
        if (hasDate)
          TextButton.icon(
            onPressed: viewModel.isLoading
                ? null
                : () => viewModel.setDateRange(null, null),
            icon: const Icon(Icons.close),
            label: const Text('Hapus Tanggal'),
          ),
      ],
    );
  }

  Widget buildResultHeader(HistoryViewModel viewModel) {
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '${viewModel.filteredHistories.length} ditemukan',
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
        if (viewModel.hasFilter)
          TextButton(
            onPressed: viewModel.isLoading ? null : resetFilters,
            child: const Text('Reset'),
          ),
        TextButton.icon(
          onPressed: viewModel.toggleSort,
          icon: const Icon(Icons.swap_vert),
          label: Text(viewModel.newestFirst ? 'Terbaru' : 'Terlama'),
        ),
      ],
    );
  }

  Widget buildError(HistoryViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.error_outline, size: 60, color: Colors.red),
          const SizedBox(height: 14),
          const Text(
            'Gagal mengambil riwayat',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            viewModel.errorMessage ?? 'Terjadi kesalahan',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: viewModel.refresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget buildEmpty(HistoryViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        children: [
          Icon(
            viewModel.hasFilter ? Icons.search_off : Icons.history,
            size: 75,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            viewModel.hasFilter
                ? 'Riwayat tidak ditemukan'
                : 'Belum ada riwayat aktivitas',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            viewModel.hasMore
                ? 'Coba muat halaman berikutnya.'
                : 'Riwayat aktivitas akan muncul di sini.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget buildLoadMore(HistoryViewModel viewModel) {
    if (viewModel.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator(color: purple)),
      );
    }

    if (!viewModel.hasMore) {
      return const SizedBox(height: 20);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          if (viewModel.loadMoreError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                viewModel.loadMoreError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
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

  Widget buildContent(HistoryViewModel viewModel) {
    final histories = viewModel.filteredHistories;

    return ColoredBox(
      color: const Color(0xFFF8F6FC),
      child: RefreshIndicator(
        color: purple,
        onRefresh: viewModel.refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildHeader(viewModel),
                    const SizedBox(height: 12),
                    buildSearch(viewModel),
                    const SizedBox(height: 8),
                    buildActivityFilters(viewModel),
                    buildDateFilter(viewModel),
                    buildResultHeader(viewModel),
                  ],
                ),
              ),
            ),
            if (viewModel.isLoading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(
                    child: CircularProgressIndicator(color: purple),
                  ),
                ),
              )
            else if (viewModel.errorMessage != null)
              SliverToBoxAdapter(child: buildError(viewModel))
            else ...[
              if (histories.isEmpty)
                SliverToBoxAdapter(child: buildEmpty(viewModel))
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final history = histories[index];

                      return HistoryCard(
                        history: history,
                        onTap: () {
                          final id = history.id;

                          if (id != null) {
                            openDetail(id);
                          }
                        },
                      );
                    }, childCount: histories.length),
                  ),
                ),
              SliverToBoxAdapter(child: buildLoadMore(viewModel)),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HistoryViewModel>();

    final content = buildContent(viewModel);

    if (widget.embedded) {
      return content;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat'),
        backgroundColor: purple,
        foregroundColor: Colors.white,
      ),
      body: content,
    );
  }
}
