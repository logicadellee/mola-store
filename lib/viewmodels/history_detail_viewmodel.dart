import 'package:flutter/foundation.dart';

import '../models/history_model.dart';
import '../repositories/history_repository.dart';

class HistoryDetailViewModel extends ChangeNotifier {
  final HistoryRepository _repository;

  HistoryDetailViewModel({HistoryRepository? repository})
    : _repository = repository ?? HistoryRepository();

  HistoryModel? _history;

  bool _isLoading = false;
  bool _disposed = false;

  String? _errorMessage;

  // GETTERS
  HistoryModel? get history => _history;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  // MENGAMBIL DETAIL RIWAYAT
  Future<void> fetchDetail(int id) async {
    if (_disposed || _isLoading) return;

    if (id <= 0) {
      _errorMessage = 'ID riwayat tidak valid';
      _notify();
      return;
    }

    _isLoading = true;
    _errorMessage = null;

    _notify();

    try {
      final result = await _repository.getHistoryDetail(id);

      if (_disposed) return;

      _history = result;
    } catch (e) {
      if (_disposed) return;

      _errorMessage = e
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('FormatException: ', '');
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
