import '../models/history_model.dart';
import '../services/history_service.dart';

class HistoryPage {
  final List<HistoryModel> histories;
  final int currentPage;
  final int lastPage;

  const HistoryPage({
    required this.histories,
    required this.currentPage,
    required this.lastPage,
  });

  bool get hasMore => currentPage < lastPage;
}

class HistoryRepository {
  Future<HistoryPage> getHistories({
    String? activity,
    String? dateFrom,
    String? dateTo,
    int page = 1,
  }) async {
    final response = await HistoryService.getHistories(
      activity: activity,
      dateFrom: dateFrom,
      dateTo: dateTo,
      page: page,
    );

    dynamic data = response;

    final metadata = <String, dynamic>{};

    for (int i = 0; i < 8; i++) {
      if (data is List) break;
      if (data is! Map) break;

      metadata.addAll(Map<String, dynamic>.from(data));

      if (data['meta'] is Map) {
        metadata.addAll(Map<String, dynamic>.from(data['meta']));
      }

      if (data['pagination'] is Map) {
        metadata.addAll(Map<String, dynamic>.from(data['pagination']));
      }

      final next =
          data['data'] ?? data['histories'] ?? data['history'] ?? data['items'];

      if (next == null) break;

      data = next;
    }

    if (data is! List) {
      throw const FormatException('Format daftar riwayat tidak sesuai');
    }

    final histories = data.map<HistoryModel>((item) {
      if (item is! Map) {
        throw const FormatException('Format item riwayat tidak sesuai');
      }

      return HistoryModel.fromJson(Map<String, dynamic>.from(item));
    }).toList();

    final currentPage = int.tryParse('${metadata['current_page']}') ?? page;

    final lastPage =
        int.tryParse('${metadata['last_page']}') ??
        (metadata['next_page_url'] != null ? currentPage + 1 : currentPage);

    return HistoryPage(
      histories: histories,
      currentPage: currentPage,
      lastPage: lastPage,
    );
  }

  Future<HistoryModel> getHistoryDetail(int id) async {
    final response = await HistoryService.getHistoryDetail(id);

    dynamic data = response;

    if (data is Map && data['data'] is Map) {
      data = data['data'];
    }

    if (data is Map && data['history'] is Map) {
      data = data['history'];
    }

    if (data is! Map || data.isEmpty) {
      throw const FormatException('Detail riwayat tidak tersedia');
    }

    return HistoryModel.fromJson(Map<String, dynamic>.from(data));
  }
}
