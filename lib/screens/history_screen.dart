import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/history_viewmodel.dart';
import '../widgets/history_card.dart';
import 'history_detail_screen.dart';

class HistoryScreen extends StatelessWidget {
  final bool embedded;

  const HistoryScreen({
    super.key,
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context) {
    final existingViewModel =
        context.watch<HistoryViewModel?>();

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

  const _HistoryView({
    required this.embedded,
  });

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  static const Color purple = Color(0xFF7952D6);

  final TextEditingController searchController =
      TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void openDetail(int id) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HistoryDetailScreen(historyId: id),
      ),
    );
  }

  void resetFilters() {
    searchController.clear();
    context.read<HistoryViewModel>().resetFilters();
  }

  Widget buildHeader(HistoryViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Riwayat Aktivitas',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${viewModel.totalHistories} riwayat',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Refresh riwayat',
            onPressed: viewModel.isLoading
                ? null
                : viewModel.refresh,
            icon: const Icon(
              Icons.refresh,
              color: purple,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSearch(HistoryViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: searchController,
        onChanged: viewModel.searchHistories,
        decoration: InputDecoration(
          hintText: 'Cari riwayat aktivitas...',
          prefixIcon: const Icon(
            Icons.search,
            color: purple,
          ),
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
          contentPadding: const EdgeInsets.symmetric(
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget buildFilters(HistoryViewModel viewModel) {
    return SizedBox(
      height: 55,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: <String?, String>{
          null: 'Semua',
          for (final activity in viewModel.activityFilters)
            activity: activity,
        }.entries.map((entry) {
          final selected =
              viewModel.selectedFilter == entry.key;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(entry.value),
              selected: selected,
              showCheckmark: false,
              selectedColor: purple,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: selected ? Colors.white : purple,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (_) {
                viewModel.selectFilter(entry.key);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget buildResultHeader(HistoryViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${viewModel.filteredHistories.length} '
              'riwayat ditemukan',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ),
          if (viewModel.hasFilter)
            TextButton(
              onPressed: resetFilters,
              child: const Text('Reset'),
            ),
          TextButton.icon(
            onPressed: viewModel.toggleSort,
            icon: const Icon(
              Icons.swap_vert,
              size: 18,
            ),
            label: Text(
              viewModel.newestFirst ? 'Terbaru' : 'Terlama',
            ),
          ),
        ],
      ),
    );
  }

  Widget buildError(HistoryViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red,
            ),
            const SizedBox(height: 14),
            const Text(
              'Gagal mengambil riwayat',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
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
      ),
    );
  }

  Widget buildEmpty(HistoryViewModel viewModel) {
    final hasFilter = viewModel.hasFilter;

    return RefreshIndicator(
      color: purple,
      onRefresh: viewModel.refresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: constraints.maxHeight,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          hasFilter
                              ? Icons.search_off
                              : Icons.history,
                          size: 75,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          hasFilter
                              ? 'Riwayat tidak ditemukan'
                              : 'Belum ada riwayat aktivitas',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          hasFilter
                              ? 'Coba kata kunci atau filter lain.'
                              : 'Riwayat aktivitas kamu '
                                  'akan muncul di sini.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                        if (hasFilter)
                          TextButton(
                            onPressed: resetFilters,
                            child: const Text('Reset Filter'),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget buildHistoryList(HistoryViewModel viewModel) {
    final histories = viewModel.filteredHistories;

    return RefreshIndicator(
      color: purple,
      onRefresh: viewModel.refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: histories.length,
        itemBuilder: (context, index) {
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
        },
      ),
    );
  }

  Widget buildContent(HistoryViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: purple,
        ),
      );
    }

    if (viewModel.errorMessage != null) {
      return buildError(viewModel);
    }

    if (viewModel.filteredHistories.isEmpty) {
      return buildEmpty(viewModel);
    }

    return buildHistoryList(viewModel);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HistoryViewModel>();

    final content = ColoredBox(
      color: const Color(0xFFF8F6FC),
      child: Column(
        children: [
          buildHeader(viewModel),
          buildSearch(viewModel),
          const SizedBox(height: 6),
          buildFilters(viewModel),
          buildResultHeader(viewModel),
          Expanded(
            child: buildContent(viewModel),
          ),
        ],
      ),
    );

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