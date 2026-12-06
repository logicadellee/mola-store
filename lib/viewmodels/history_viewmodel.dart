import 'package:flutter/foundation.dart';

import '../models/history_model.dart';
import '../repositories/history_repository.dart';

class HistoryViewModel extends ChangeNotifier {
  final HistoryRepository _repository;

  HistoryViewModel({HistoryRepository? repository})
    : _repository = repository ?? HistoryRepository();

  List<HistoryModel> _histories = [];

  bool _isLoading = false;
  bool _disposed = false;
  bool _newestFirst = true;

  String? _errorMessage;

  String _keyword = '';
  String? _selectedFilter;

  // GETTERS
  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  String get keyword => _keyword;

  String? get selectedFilter => _selectedFilter;

  bool get newestFirst => _newestFirst;

  int get totalHistories => _histories.length;

  List<HistoryModel> get histories => List.unmodifiable(_histories);

  bool get hasFilter => _keyword.isNotEmpty || _selectedFilter != null;

  // Jenis aktivitas berdasarkan data yang benar-benar diterima.
  List<String> get activityFilters =>
      _histories
          .map((history) => history.activity)
          .where((activity) => activity != '-')
          .toSet()
          .toList()
        ..sort();

  // HASIL PENCARIAN DAN FILTER
  List<HistoryModel> get filteredHistories {
    final result = _histories.where((history) {
      final matchesKeyword =
          _keyword.isEmpty ||
          history.searchableText.contains(_keyword.toLowerCase());

      final matchesFilter =
          _selectedFilter == null || history.activity == _selectedFilter;

      return matchesKeyword && matchesFilter;
    }).toList();

    result.sort((a, b) {
      final dateA = DateTime.tryParse(a.createdAt ?? '');

      final dateB = DateTime.tryParse(b.createdAt ?? '');

      if (dateA == null && dateB == null) {
        return 0;
      }

      if (dateA == null) return 1;

      if (dateB == null) return -1;

      return _newestFirst ? dateB.compareTo(dateA) : dateA.compareTo(dateB);
    });

    return List.unmodifiable(result);
  }

  // MENGAMBIL DATA DARI API
  Future<void> fetchHistories() async {
    if (_disposed || _isLoading) return;

    _isLoading = true;
    _errorMessage = null;

    _notify();

    try {
      final result = await _repository.getHistories();

      if (_disposed) return;

      _histories = result;
      if (!activityFilters.contains(_selectedFilter)) {
        _selectedFilter = null;
      }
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

  // PENCARIAN
  void searchHistories(String value) {
    _keyword = value.trim();
    _notify();
  }

  // FILTER AKTIVITAS
  void selectFilter(String? value) {
    if (value != null && !activityFilters.contains(value)) {
      return;
    }

    _selectedFilter = value;
    _notify();
  }

  // URUTKAN TANGGAL
  void toggleSort() {
    _newestFirst = !_newestFirst;
    _notify();
  }

  // RESET FILTER
  void resetFilters() {
    _keyword = '';
    _selectedFilter = null;
    _newestFirst = true;

    _notify();
  }

  // REFRESH
  Future<void> refresh() async {
    await fetchHistories();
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
