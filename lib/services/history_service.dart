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
  }
}
