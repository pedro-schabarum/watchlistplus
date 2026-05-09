import '../models/enums.dart';
import '../models/watch_item.dart';
import '../services/api_client.dart';

class ItemFilters {
  final ItemType? type;
  final ItemStatus? status;
  final bool? favorite;
  final double? minRating;
  final String? tag;
  final String? search;
  final String sort;

  const ItemFilters({
    this.type,
    this.status,
    this.favorite,
    this.minRating,
    this.tag,
    this.search,
    this.sort = 'updatedAt',
  });

  Map<String, String?> toQuery() => {
        'type': type?.api,
        'status': status?.api,
        'favorite': favorite?.toString(),
        'minRating': minRating?.toString(),
        'tag': tag,
        'search': search,
        'sort': sort,
      };
}

class ItemRepository {
  final ApiClient _client;

  ItemRepository(this._client);

  Future<List<WatchItem>> list([ItemFilters filters = const ItemFilters()]) async {
    final json = await _client.get('/items', query: filters.toQuery()) as List<dynamic>;
    return json.map((item) => WatchItem.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<WatchItem> get(int id) async {
    final json = await _client.get('/items/$id') as Map<String, dynamic>;
    return WatchItem.fromJson(json);
  }

  Future<WatchItem> create(WatchItem item) async {
    final json = await _client.post('/items', item.toPayload()) as Map<String, dynamic>;
    return WatchItem.fromJson(json);
  }

  Future<WatchItem> update(WatchItem item) async {
    final json = await _client.put('/items/${item.id}', item.toPayload()) as Map<String, dynamic>;
    return WatchItem.fromJson(json);
  }

  Future<void> delete(int id) => _client.delete('/items/$id');

  Future<WatchItem> updateFavorite(int id, bool favorite) async {
    final json = await _client.patch('/items/$id/favorite', {'favorite': favorite}) as Map<String, dynamic>;
    return WatchItem.fromJson(json);
  }

  Future<WatchItem> updateStatus(int id, ItemStatus status) async {
    final json = await _client.patch('/items/$id/status', {'status': status.api}) as Map<String, dynamic>;
    return WatchItem.fromJson(json);
  }
}
