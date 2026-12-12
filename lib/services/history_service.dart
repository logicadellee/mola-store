<<<<<<< HEAD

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
=======
import 'api_service.dart';

class HistoryService {
  // GET /histories
  static Future<dynamic> getHistories() async {
    return await ApiService.get('/histories', withToken: true);
  }

  // GET /histories/{id}
  static Future<dynamic> getHistoryDetail(int id) async {
    if (id <= 0) {
      throw ArgumentError('ID riwayat tidak valid');
    }

    return await ApiService.get('/histories/$id', withToken: true);
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
  }
}
