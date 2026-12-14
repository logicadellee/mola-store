import 'api_service.dart';

class HistoryService {
  static Future<dynamic> getHistories({
    String? activity,
    String? dateFrom,
    String? dateTo,
    int page = 1,
  }) async {
    if (page < 1) {
      throw ArgumentError('Halaman tidak valid');
    }

    final query = <String, String>{'page': page.toString()};

    if (activity != null && activity.trim().isNotEmpty) {
      query['activity'] = activity.trim();
    }

    if (dateFrom != null && dateFrom.isNotEmpty) {
      query['date_from'] = dateFrom;
    }

    if (dateTo != null && dateTo.isNotEmpty) {
      query['date_to'] = dateTo;
    }

    final endpoint = Uri(path: '/histories', queryParameters: query).toString();

    return ApiService.get(endpoint, withToken: true);
  }

  static Future<dynamic> getHistoryDetail(int id) async {
    if (id <= 0) {
      throw ArgumentError('ID riwayat tidak valid');
    }

    return ApiService.get('/histories/$id', withToken: true);
  }
}
