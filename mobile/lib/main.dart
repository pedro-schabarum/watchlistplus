import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_state.dart';
import 'core/theme.dart';
import 'features/auth/auth_gate.dart';
import 'features/explore/explore_repository.dart';
import 'features/explore/explore_service.dart';
import 'repositories/auth_repository.dart';
import 'repositories/dashboard_repository.dart';
import 'repositories/item_repository.dart';
import 'services/api_client.dart';
import 'services/auth_storage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = AuthStorage();
  final apiClient = ApiClient(storage: storage);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppState(
            authRepository: AuthRepository(apiClient),
            itemRepository: ItemRepository(apiClient),
            dashboardRepository: DashboardRepository(apiClient),
            storage: storage,
          )..restoreSession(),
        ),
        Provider(create: (_) => ExploreRepository(ExploreService(apiClient))),
      ],
      child: const WatchListPlusApp(),
    ),
  );
}

class WatchListPlusApp extends StatelessWidget {
  const WatchListPlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WatchList+',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const AuthGate(),
    );
  }
}
