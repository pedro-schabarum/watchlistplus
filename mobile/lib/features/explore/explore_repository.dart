import '../../models/enums.dart';
import '../../models/watch_item.dart';
import 'explore_result_model.dart';
import 'explore_service.dart';

class ExploreRepository {
  final ExploreService _service;

  ExploreRepository(this._service);

  Future<List<ExploreResult>> search({required String query, required String type}) {
    return _service.search(query: query, type: type);
  }

  Future<WatchItem> addToList(ExploreResult result, ItemStatus status) {
    return _service.addToList(result, status);
  }
}
