
import 'api_service.dart';

class HistoryService {
  // Mengambil seluruh riwayat aktivitas
  static Future<dynamic> getHistories() async {
    return await ApiService.get(
      '/histories',
      withToken: true,
    );
  }

  // Mengambil detail riwayat berdasarkan ID
  static Future<dynamic> getHistoryDetail(int id) async {
    return await ApiService.get(
      '/histories/$id',
      withToken: true,
    );
  }
}
