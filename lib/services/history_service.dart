import 'api_service.dart';

class HistoryService {
  // GET HISTORIES
  static Future<dynamic> getHistories() async {
    return ApiService.get('/histories', withToken: true);
  }

  // GET HISTORY DETAIL
  static Future<dynamic> getHistoryDetail(int id) async {
    if (id <= 0) {
      throw ArgumentError('ID riwayat tidak valid');
    }

    return ApiService.get('/histories/$id', withToken: true);
  }
}
