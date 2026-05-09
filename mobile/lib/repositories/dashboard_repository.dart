import '../models/dashboard_summary.dart';
import '../services/api_client.dart';

class DashboardRepository {
  final ApiClient _client;

  DashboardRepository(this._client);

  Future<DashboardSummary> summary() async {
    final json = await _client.get('/dashboard/summary') as Map<String, dynamic>;
    return DashboardSummary.fromJson(json);
  }
}
