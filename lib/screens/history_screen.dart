<<<<<<< HEAD

import 'package:flutter/material.dart';
import '../services/history_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const Color purple = Color(0xFF7952D6);

  bool isLoading = true;
  String? errorMessage;
  List<dynamic> histories = [];

  @override
  void initState() {
    super.initState();
    loadHistories();
  }

  // MENGAMBIL DATA RIWAYAT
  Future<void> loadHistories() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await HistoryService.getHistories();

      dynamic data = response;

      if (data is Map) {
        data = data['data'] ??
            data['histories'] ??
            data['history'] ??
            [];
      }

      if (data is Map) {
        data = data['data'] ??
            data['histories'] ??
            data['items'] ??
            [];
      }

      if (!mounted) return;

      setState(() {
        histories = data is List ? data : [];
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

  // FORMAT TANGGAL
  String formatDate(dynamic date) {
    if (date == null || date.toString().isEmpty) {
      return '-';
    }

    try {
      final parsed = DateTime.parse(date.toString()).toLocal();

      final day = parsed.day.toString().padLeft(2, '0');
      final month = parsed.month.toString().padLeft(2, '0');
      final year = parsed.year;

      return '$day-$month-$year';
    } catch (_) {
      return date.toString();
    }
  }

  // FORMAT RUPIAH
  String formatPrice(dynamic price) {
    if (price == null) return '-';

    double value;

    if (price is num) {
      value = price.toDouble();
    } else {
      String raw = price.toString()
          .replaceAll('Rp', '')
          .replaceAll('rp', '')
          .replaceAll(' ', '')
          .trim();

      if (raw.contains('.') && !raw.contains(',')) {
        raw = raw.replaceAll('.', '');
      } else if (raw.contains('.') && raw.contains(',')) {
        raw = raw.replaceAll('.', '').replaceAll(',', '.');
      } else if (raw.contains(',')) {
        raw = raw.replaceAll(',', '.');
      }

      value = double.tryParse(raw) ?? 0;
    }

    final formatted = value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  // MENGAMBIL NILAI DARI BEBERAPA KEMUNGKINAN KEY
  String getValue(dynamic item, List<String> keys) {
    if (item is! Map) return '-';

    for (final key in keys) {
      final value = item[key];

      if (value != null && value.toString().isNotEmpty) {
        return value.toString();
      }
    }

    return '-';
  }

  // MEMBUKA DETAIL RIWAYAT
  void openDetail(dynamic history) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HistoryDetailScreen(
          history: history,
        ),
      ),
    );
  }

  // TAMPILAN KARTU RIWAYAT
  Widget buildHistoryItem(dynamic item) {
    final title = getValue(
      item,
      ['title', 'name', 'activity', 'description'],
    );

    final date = getValue(
      item,
      ['created_at', 'date', 'updated_at'],
    );

    final amount = getValue(
      item,
      ['total', 'amount', 'price'],
    );

    final status = getValue(
      item,
      ['status', 'payment_status'],
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),

        leading: CircleAvatar(
          backgroundColor: purple.withValues(alpha: 0.12),
          child: const Icon(
            Icons.receipt_long,
            color: purple,
          ),
        ),

        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tanggal: ${formatDate(date)}'),

              if (amount != '-')
                Text('Total: ${formatPrice(amount)}'),

              if (status != '-')
                Text('Status: $status'),
            ],
          ),
        ),

        trailing: const Icon(
          Icons.chevron_right,
          color: purple,
        ),

        onTap: () => openDetail(item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),

      appBar: AppBar(
        title: const Text(
          'Riwayat Aktivitas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: loadHistories,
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
=======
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

  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // MEMBUKA DETAIL RIWAYAT
  void openDetail(int id) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HistoryDetailScreen(historyId: id)),
    );
  }

  // RESET PENCARIAN DAN FILTER
  void resetFilters() {
    searchController.clear();

    context.read<HistoryViewModel>().resetFilters();
  }

  // HEADER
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
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                Text(
                  '${viewModel.totalHistories} riwayat',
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
      ),
    );
  }

  // SEARCH BAR
  Widget buildSearch(HistoryViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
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

          contentPadding: const EdgeInsets.symmetric(vertical: 14),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // FILTER AKTIVITAS
  Widget buildFilters(HistoryViewModel viewModel) {
    return SizedBox(
      height: 55,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children:
            <String?, String>{
              null: 'Semua',
              for (final activity in viewModel.activityFilters)
                activity: activity,
            }.entries.map((entry) {
              final selected = viewModel.selectedFilter == entry.key;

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

  // JUMLAH HASIL DAN SORTING
  Widget buildResultHeader(HistoryViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${viewModel.filteredHistories.length} '
              'riwayat ditemukan',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),

          if (viewModel.hasFilter)
            TextButton(onPressed: resetFilters, child: const Text('Reset')),

          TextButton.icon(
            onPressed: viewModel.toggleSort,
            icon: const Icon(Icons.swap_vert, size: 18),
            label: Text(viewModel.newestFirst ? 'Terbaru' : 'Terlama'),
          ),
        ],
      ),
    );
  }

  // TAMPILAN ERROR
  Widget buildError(HistoryViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),

            const SizedBox(height: 14),

            const Text(
              'Gagal mengambil riwayat',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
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

  // TAMPILAN KOSONG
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
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
<<<<<<< HEAD
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 55,
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Gagal mengambil riwayat',
                          style: TextStyle(
=======
                        Icon(
                          hasFilter ? Icons.search_off : Icons.history,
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
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
<<<<<<< HEAD
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 12),

                        ElevatedButton(
                          onPressed: loadHistories,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : histories.isEmpty
                  ? RefreshIndicator(
                      onRefresh: loadHistories,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.5,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.history,
                                  size: 85,
                                  color: Colors.grey[400],
                                ),

                                const SizedBox(height: 12),

                                const Text(
                                  'Belum ada riwayat aktivitas',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  'Riwayat aktivitas kamu akan muncul di sini.',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: loadHistories,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(12),
                        itemCount: histories.length,
                        itemBuilder: (context, index) {
                          return buildHistoryItem(
                            histories[index],
                          );
                        },
                      ),
                    ),
    );
  }
}

// HALAMAN DETAIL RIWAYAT
class HistoryDetailScreen extends StatelessWidget {
  final dynamic history;

  const HistoryDetailScreen({
    super.key,
    required this.history,
  });

  static const Color purple = Color(0xFF7952D6);

  String formatKey(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final data = history is Map
        ? Map<String, dynamic>.from(history)
        : <String, dynamic>{};

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),

      appBar: AppBar(
        title: const Text(
          'Detail Riwayat',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: purple,
        foregroundColor: Colors.white,
      ),

      body: data.isEmpty
          ? const Center(
              child: Text('Detail riwayat tidak tersedia'),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.receipt_long,
                          color: purple,
                          size: 35,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Informasi Riwayat',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
=======
                          hasFilter
                              ? 'Coba kata kunci atau filter lain.'
                              : 'Riwayat aktivitas kamu '
                                    'akan muncul di sini.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.grey),
                        ),

                        if (hasFilter)
                          TextButton(
                            onPressed: resetFilters,
                            child: const Text('Reset Filter'),
                          ),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
                      ],
                    ),
                  ),
                ),
<<<<<<< HEAD

                const SizedBox(height: 8),

                ...data.entries.map((entry) {
                  final value = entry.value;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatKey(entry.key),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: purple,
                              fontSize: 12,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            value is Map || value is List
                                ? value.toString()
                                : value?.toString() ?? '-',
                            style: const TextStyle(fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
=======
              ),
            ],
          );
        },
      ),
    );
  }

  // DAFTAR RIWAYAT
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

  // MENENTUKAN TAMPILAN
  Widget buildContent(HistoryViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator(color: purple));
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

          Expanded(child: buildContent(viewModel)),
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
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
    );
  }
}
