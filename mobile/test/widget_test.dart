import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:watchlist_plus/core/app_state.dart';
import 'package:watchlist_plus/main.dart';
import 'package:watchlist_plus/repositories/auth_repository.dart';
import 'package:watchlist_plus/repositories/dashboard_repository.dart';
import 'package:watchlist_plus/repositories/item_repository.dart';
import 'package:watchlist_plus/services/api_client.dart';
import 'package:watchlist_plus/services/auth_storage.dart';

void main() {
  testWidgets('renders WatchList+ app', (tester) async {
    final storage = AuthStorage();
    final apiClient = ApiClient(storage: storage);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(
          authRepository: AuthRepository(apiClient),
          itemRepository: ItemRepository(apiClient),
          dashboardRepository: DashboardRepository(apiClient),
          storage: storage,
        ),
        child: const WatchListPlusApp(),
      ),
    );

    expect(find.text('WatchList+'), findsOneWidget);
  });
}
