import '../../models/enums.dart';
import '../../models/watch_item.dart';
import '../../services/api_client.dart';
import 'explore_result_model.dart';

class ExploreService {
  final ApiClient _client;

  ExploreService(this._client);

  Future<List<ExploreResult>> search({required String query, required String type}) async {
    final json = await _client.get('/explore/search', query: {
      'query': query,
      'type': type,
    }) as List<dynamic>;
    return json.map((item) => ExploreResult.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<WatchItem> addToList(ExploreResult result, ItemStatus status) async {
    final json = await _client.post('/items/from-external', {
      'source': result.source,
      'externalId': result.externalId,
      'mediaType': result.mediaType,
      'status': status.api,
    }) as Map<String, dynamic>;
    return WatchItem.fromJson(json);
  }
}
