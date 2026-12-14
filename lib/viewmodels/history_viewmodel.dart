import 'package:flutter/foundation.dart';

import '../models/history_model.dart';
import '../repositories/history_repository.dart';

class HistoryViewModel extends ChangeNotifier {
  final HistoryRepository _repository;

  HistoryViewModel({HistoryRepository? repository})
    : _repository = repository ?? HistoryRepository();

  List<HistoryModel> _histories = [];

  final Set<String> _activities = {};

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _disposed = false;
  bool _newestFirst = true;
  bool _hasMore = false;

  int _currentPage = 1;
  int _requestId = 0;

  String? _errorMessage;
  String? _loadMoreError;

  String _keyword = '';
  String? _selectedFilter;

  DateTime? _dateFrom;
  DateTime? _dateTo;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  bool get newestFirst => _newestFirst;

  String? get errorMessage => _errorMessage;
  String? get loadMoreError => _loadMoreError;

  String get keyword => _keyword;
  String? get selectedFilter => _selectedFilter;

  DateTime? get dateFrom => _dateFrom;
  DateTime? get dateTo => _dateTo;

  int get currentPage => _currentPage;
  int get totalHistories => _histories.length;

  List<HistoryModel> get histories => List.unmodifiable(_histories);

  bool get hasFilter =>
      _keyword.isNotEmpty ||
      _selectedFilter != null ||
      _dateFrom != null ||
      _dateTo != null;

  List<String> get activityFilters => _activities.toList()..sort();

  List<HistoryModel> get filteredHistories {
    final result = _histories.where((history) {
      return _keyword.isEmpty ||
          history.searchableText.contains(_keyword.toLowerCase());
    }).toList();

    result.sort((a, b) {
      final dateA = DateTime.tryParse(a.createdAt ?? '');
      final dateB = DateTime.tryParse(b.createdAt ?? '');

      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;

      return _newestFirst ? dateB.compareTo(dateA) : dateA.compareTo(dateB);
    });

    return List.unmodifiable(result);
  }

  String? formatApiDate(DateTime? date) {
    if (date == null) return null;

    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }

  Future<HistoryPage> _requestPage(int page) {
    return _repository.getHistories(
      activity: _selectedFilter,
      dateFrom: formatApiDate(_dateFrom),
      dateTo: formatApiDate(_dateTo),
      page: page,
    );
  }

  void _collectActivities(List<HistoryModel> histories) {
    for (final history in histories) {
      final activity = history.activity.trim();

      if (activity.isNotEmpty && activity != '-') {
        _activities.add(activity);
      }
    }
  }

  Future<void> fetchHistories() async {
    if (_disposed) return;

    final requestId = ++_requestId;

    _isLoading = true;
    _isLoadingMore = false;
    _errorMessage = null;
    _loadMoreError = null;
    _hasMore = false;
    _currentPage = 1;
    _histories = [];

    _notify();

    try {
      final result = await _requestPage(1);

      if (_disposed || requestId != _requestId) return;

      _histories = result.histories;
      _currentPage = result.currentPage;
      _hasMore = result.hasMore;

      _collectActivities(result.histories);
    } catch (e) {
      if (_disposed || requestId != _requestId) return;

      _errorMessage = _cleanError(e);
    } finally {
      if (!_disposed && requestId == _requestId) {
        _isLoading = false;
        _notify();
      }
    }
  }

  Future<void> loadMore() async {
    if (_disposed || _isLoading || _isLoadingMore || !_hasMore) {
      return;
    }

    final requestId = _requestId;

    _isLoadingMore = true;
    _loadMoreError = null;

    _notify();

    try {
      final nextPage = _currentPage + 1;
      final result = await _requestPage(nextPage);

      if (_disposed || requestId != _requestId) return;

      final existingIds = _histories
          .map((history) => history.id)
          .whereType<int>()
          .toSet();

      final newHistories = result.histories.where((history) {
        if (history.id == null) return true;
        return existingIds.add(history.id!);
      }).toList();

      _histories = [..._histories, ...newHistories];

      _collectActivities(result.histories);

      _hasMore = result.hasMore && result.currentPage > _currentPage;

      _currentPage = result.currentPage;
    } catch (e) {
      if (_disposed || requestId != _requestId) return;

      _loadMoreError = _cleanError(e);
    } finally {
      if (!_disposed && requestId == _requestId) {
        _isLoadingMore = false;
        _notify();
      }
    }
  }

  void searchHistories(String value) {
    _keyword = value.trim();
    _notify();
  }

  Future<void> selectFilter(String? value) async {
    if (_selectedFilter == value) return;

    _selectedFilter = value;

    if (value != null) {
      _activities.add(value);
    }

    await fetchHistories();
  }

  Future<void> setDateRange(DateTime? from, DateTime? to) async {
    if (from != null && to != null && from.isAfter(to)) {
      throw ArgumentError('Tanggal awal tidak boleh melebihi tanggal akhir');
    }

    _dateFrom = from;
    _dateTo = to;

    await fetchHistories();
  }

  void toggleSort() {
    _newestFirst = !_newestFirst;
    _notify();
  }

  Future<void> resetFilters() async {
    _keyword = '';
    _selectedFilter = null;
    _dateFrom = null;
    _dateTo = null;
    _newestFirst = true;

    await fetchHistories();
  }

  Future<void> refresh() async {
    await fetchHistories();
  }

  String _cleanError(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '')
        .replaceFirst('FormatException: ', '')
        .replaceFirst('Invalid argument(s): ', '');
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
