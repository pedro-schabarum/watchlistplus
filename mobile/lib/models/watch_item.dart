import 'enums.dart';

class WatchItem {
  final int id;
  final String title;
  final ItemType type;
  final ItemStatus status;
  final double? rating;
  final bool favorite;
  final DateTime? startDate;
  final DateTime? finishDate;
  final int? currentSeason;
  final int? currentEpisode;
  final int? currentPage;
  final int? totalPages;
  final double? playedHours;
  final int? completionPercentage;
  final String? notes;
  final String? externalLink;
  final String? coverUrl;
  final String? source;
  final String? externalId;
  final String? mediaType;
  final String? originalTitle;
  final String? overview;
  final int? releaseYear;
  final String? backdropUrl;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  WatchItem({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    required this.favorite,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    this.rating,
    this.startDate,
    this.finishDate,
    this.currentSeason,
    this.currentEpisode,
    this.currentPage,
    this.totalPages,
    this.playedHours,
    this.completionPercentage,
    this.notes,
    this.externalLink,
    this.coverUrl,
    this.source,
    this.externalId,
    this.mediaType,
    this.originalTitle,
    this.overview,
    this.releaseYear,
    this.backdropUrl,
  });

  factory WatchItem.fromJson(Map<String, dynamic> json) {
    return WatchItem(
      id: json['id'] as int,
      title: json['title'] as String,
      type: itemTypeFromApi(json['type'] as String),
      status: itemStatusFromApi(json['status'] as String),
      rating: (json['rating'] as num?)?.toDouble(),
      favorite: json['favorite'] as bool,
      startDate: _date(json['startDate']),
      finishDate: _date(json['finishDate']),
      currentSeason: json['currentSeason'] as int?,
      currentEpisode: json['currentEpisode'] as int?,
      currentPage: json['currentPage'] as int?,
      totalPages: json['totalPages'] as int?,
      playedHours: (json['playedHours'] as num?)?.toDouble(),
      completionPercentage: json['completionPercentage'] as int?,
      notes: json['notes'] as String?,
      externalLink: json['externalLink'] as String?,
      coverUrl: json['coverUrl'] as String?,
      source: json['source'] as String?,
      externalId: json['externalId'] as String?,
      mediaType: json['mediaType'] as String?,
      originalTitle: json['originalTitle'] as String?,
      overview: json['overview'] as String?,
      releaseYear: (json['releaseYear'] as num?)?.toInt(),
      backdropUrl: json['backdropUrl'] as String?,
      tags: (json['tags'] as List<dynamic>? ?? []).cast<String>(),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'title': title,
      'type': type.api,
      'status': status.api,
      'rating': rating,
      'favorite': favorite,
      'startDate': _formatDate(startDate),
      'finishDate': _formatDate(finishDate),
      'currentSeason': currentSeason,
      'currentEpisode': currentEpisode,
      'currentPage': currentPage,
      'totalPages': totalPages,
      'playedHours': playedHours,
      'completionPercentage': completionPercentage,
      'notes': notes,
      'externalLink': externalLink,
      'coverUrl': coverUrl,
      'tags': tags,
    };
  }

  static DateTime? _date(dynamic value) => value == null ? null : DateTime.tryParse(value as String);
  static String? _formatDate(DateTime? value) => value?.toIso8601String().split('T').first;
}
