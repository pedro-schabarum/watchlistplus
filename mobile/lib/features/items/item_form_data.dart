import '../../models/enums.dart';
import '../../models/watch_item.dart';

class ItemFormData {
  static const int maxTags = 12;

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
  final List<String> tags;

  ItemFormData({
    required this.title,
    required this.type,
    required this.status,
    required this.favorite,
    required this.tags,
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
  });

  List<String> validate() {
    final errors = <String>[];
    if (title.trim().isEmpty) {
      errors.add('Informe o titulo.');
    }
    if (rating != null && (rating! < 0 || rating! > 10)) {
      errors.add('A nota deve ficar entre 0 e 10.');
    }
    if (completionPercentage != null && (completionPercentage! < 0 || completionPercentage! > 100)) {
      errors.add('A porcentagem deve ficar entre 0 e 100.');
    }
    if (currentPage != null && totalPages != null && currentPage! > totalPages!) {
      errors.add('A pagina atual nao pode ser maior que o total.');
    }
    if (finishDate != null && startDate != null && finishDate!.isBefore(startDate!)) {
      errors.add('A conclusao nao pode ser anterior ao inicio.');
    }
    if (tags.length > maxTags) {
      errors.add('Use no maximo $maxTags tags.');
    }
    if (!_isValidUrl(externalLink)) {
      errors.add('Informe um link externo valido.');
    }
    if (!_isValidUrl(coverUrl)) {
      errors.add('Informe uma URL de capa valida.');
    }
    return errors;
  }

  WatchItem toWatchItem({WatchItem? existing}) {
    final now = DateTime.now();
    return WatchItem(
      id: existing?.id ?? 0,
      title: title.trim(),
      type: type,
      status: status,
      rating: rating,
      favorite: favorite,
      startDate: startDate,
      finishDate: finishDate,
      currentSeason: currentSeason,
      currentEpisode: currentEpisode,
      currentPage: currentPage,
      totalPages: totalPages,
      playedHours: playedHours,
      completionPercentage: completionPercentage,
      notes: notes,
      externalLink: externalLink,
      coverUrl: coverUrl,
      tags: tags,
      createdAt: existing?.createdAt ?? now,
      updatedAt: existing?.updatedAt ?? now,
    );
  }

  static int? parseInt(String value) => value.trim().isEmpty ? null : int.tryParse(value.trim());

  static double? parseDouble(String value) {
    return value.trim().isEmpty ? null : double.tryParse(value.trim().replaceAll(',', '.'));
  }

  static DateTime? parseDate(String value) => value.trim().isEmpty ? null : DateTime.tryParse(value.trim());

  static String? blankToNull(String value) => value.trim().isEmpty ? null : value.trim();

  static List<String> parseTags(String value) {
    return value
        .split(',')
        .map((tag) => tag.trim().toLowerCase())
        .where((tag) => tag.isNotEmpty)
        .toSet()
        .toList();
  }

  static String formatDate(DateTime? value) => value == null ? '' : value.toIso8601String().split('T').first;

  static bool _isValidUrl(String? value) {
    if (value == null || value.isEmpty) {
      return true;
    }
    final uri = Uri.tryParse(value);
    return uri != null && uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;
  }
}
