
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
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 55,
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Gagal mengambil riwayat',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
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
                      ],
                    ),
                  ),
                ),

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
    );
  }
}
