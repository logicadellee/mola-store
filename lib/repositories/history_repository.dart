import '../models/history_model.dart';
import '../services/history_service.dart';

class HistoryRepository {
  // Mengambil daftar riwayat.
  Future<List<HistoryModel>> getHistories() async {
    final response = await HistoryService.getHistories();

    dynamic data = response;

    for (int i = 0; i < 5; i++) {
      if (data is List) break;

      if (data is! Map) break;

      final next =
          data['data'] ?? data['histories'] ?? data['history'] ?? data['items'];

      if (next == null) break;

      data = next;
    }

    if (data is! List) {
      throw const FormatException('Format daftar riwayat tidak sesuai');
    }

    return data.map<HistoryModel>((item) {
      if (item is! Map) {
        throw const FormatException('Format item riwayat tidak sesuai');
      }

      return HistoryModel.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  // Mengambil detail berdasarkan ID.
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
