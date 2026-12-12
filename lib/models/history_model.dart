class HistoryModel {
  final int? id;
  final String title;
  final String description;
  final String activity;
  final String? createdAt;
  final Map<String, dynamic> rawData;

  HistoryModel({
    required this.id,
    required this.title,
    required this.description,
    required this.activity,
    required this.createdAt,
    required Map<String, dynamic> rawData,
  }) : rawData = Map.unmodifiable(rawData);

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    final id = int.tryParse('${json['id'] ?? json['history_id'] ?? ''}');

    return HistoryModel(
      id: id != null && id > 0 ? id : null,

      title: _getValue(json, [
        'title',
        'name',
        'activity',
        'description',
      ], fallback: 'Riwayat Aktivitas'),

      description: _getValue(json, ['description', 'message', 'detail']),

      activity: _getValue(json, ['activity', 'action', 'type']),

      createdAt: (json['created_at'] ?? json['date'])?.toString(),

      rawData: json,
    );
  }

  static String _getValue(
    Map<String, dynamic> json,
    List<String> keys, {
    String fallback = '-',
  }) {
    for (final key in keys) {
      final value = json[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return fallback;
  }

  String get formattedDate {
    if (createdAt == null || createdAt!.isEmpty) {
      return '-';
    }

    final date = DateTime.tryParse(createdAt!);

    if (date == null) {
      return createdAt!;
    }

    final local = date.toLocal();

    final day = local.day.toString().padLeft(2, '0');

    final month = local.month.toString().padLeft(2, '0');

    final hour = local.hour.toString().padLeft(2, '0');

    final minute = local.minute.toString().padLeft(2, '0');

    return '$day-$month-${local.year} '
        '$hour:$minute';
  }

  bool get hasValidId => id != null;

  // Digunakan untuk pencarian lokal.
  String get searchableText {
    return '$title $description $activity $formattedDate'.toLowerCase();
  }
}
