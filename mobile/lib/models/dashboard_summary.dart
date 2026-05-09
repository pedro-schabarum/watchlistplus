import 'watch_item.dart';

class DashboardSummary {
  final int total;
  final int pending;
  final int inProgress;
  final int completed;
  final int favorites;
  final double averageRating;
  final int completedThisMonth;
  final Map<String, int> byType;
  final Map<String, int> byStatus;
  final Map<String, int> favoriteDistribution;
  final List<WatchItem> topRated;

  DashboardSummary({
    required this.total,
    required this.pending,
    required this.inProgress,
    required this.completed,
    required this.favorites,
    required this.averageRating,
    required this.completedThisMonth,
    required this.byType,
    required this.byStatus,
    required this.favoriteDistribution,
    required this.topRated,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      total: (json['total'] as num).toInt(),
      pending: (json['pending'] as num).toInt(),
      inProgress: (json['inProgress'] as num).toInt(),
      completed: (json['completed'] as num).toInt(),
      favorites: (json['favorites'] as num).toInt(),
      averageRating: (json['averageRating'] as num).toDouble(),
      completedThisMonth: (json['completedThisMonth'] as num).toInt(),
      byType: _map(json['byType']),
      byStatus: _map(json['byStatus']),
      favoriteDistribution: _map(json['favoriteDistribution']),
      topRated: (json['topRated'] as List<dynamic>? ?? [])
          .map((item) => WatchItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  static Map<String, int> _map(dynamic json) =>
      (json as Map<String, dynamic>).map((key, value) => MapEntry(key, (value as num).toInt()));
}
