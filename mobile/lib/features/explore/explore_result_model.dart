class ExploreResult {
  final String externalId;
  final String source;
  final String mediaType;
  final String title;
  final String? originalTitle;
  final String? overview;
  final DateTime? releaseDate;
  final int? year;
  final String? posterUrl;
  final String? backdropUrl;
  final double? popularity;
  final double? voteAverage;

  ExploreResult({
    required this.externalId,
    required this.source,
    required this.mediaType,
    required this.title,
    this.originalTitle,
    this.overview,
    this.releaseDate,
    this.year,
    this.posterUrl,
    this.backdropUrl,
    this.popularity,
    this.voteAverage,
  });

  factory ExploreResult.fromJson(Map<String, dynamic> json) {
    return ExploreResult(
      externalId: json['externalId'] as String,
      source: json['source'] as String,
      mediaType: json['mediaType'] as String,
      title: json['title'] as String,
      originalTitle: json['originalTitle'] as String?,
      overview: json['overview'] as String?,
      releaseDate: _date(json['releaseDate']),
      year: (json['year'] as num?)?.toInt(),
      posterUrl: json['posterUrl'] as String?,
      backdropUrl: json['backdropUrl'] as String?,
      popularity: (json['popularity'] as num?)?.toDouble(),
      voteAverage: (json['voteAverage'] as num?)?.toDouble(),
    );
  }

  static DateTime? _date(dynamic value) => value == null ? null : DateTime.tryParse(value as String);
}
