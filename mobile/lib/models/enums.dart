enum ItemType { movie, series, anime, book, game, other }

enum ItemStatus { planned, inProgress, completed, paused, abandoned }

extension ItemTypeLabel on ItemType {
  String get api => switch (this) {
        ItemType.movie => 'MOVIE',
        ItemType.series => 'SERIES',
        ItemType.anime => 'ANIME',
        ItemType.book => 'BOOK',
        ItemType.game => 'GAME',
        ItemType.other => 'OTHER',
      };

  String get label => switch (this) {
        ItemType.movie => 'Filme',
        ItemType.series => 'Serie',
        ItemType.anime => 'Anime',
        ItemType.book => 'Livro',
        ItemType.game => 'Jogo',
        ItemType.other => 'Outro',
      };
}

extension ItemStatusLabel on ItemStatus {
  String get api => switch (this) {
        ItemStatus.planned => 'PLANNED',
        ItemStatus.inProgress => 'IN_PROGRESS',
        ItemStatus.completed => 'COMPLETED',
        ItemStatus.paused => 'PAUSED',
        ItemStatus.abandoned => 'ABANDONED',
      };

  String get label => switch (this) {
        ItemStatus.planned => 'Quero consumir',
        ItemStatus.inProgress => 'Em andamento',
        ItemStatus.completed => 'Concluido',
        ItemStatus.paused => 'Pausado',
        ItemStatus.abandoned => 'Abandonado',
      };
}

ItemType itemTypeFromApi(String value) =>
    ItemType.values.firstWhere((type) => type.api == value, orElse: () => ItemType.other);

ItemStatus itemStatusFromApi(String value) =>
    ItemStatus.values.firstWhere((status) => status.api == value, orElse: () => ItemStatus.planned);
