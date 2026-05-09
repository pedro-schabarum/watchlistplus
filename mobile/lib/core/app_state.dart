import 'package:flutter/foundation.dart';

import '../models/dashboard_summary.dart';
import '../models/user.dart';
import '../models/watch_item.dart';
import '../repositories/auth_repository.dart';
import '../repositories/dashboard_repository.dart';
import '../repositories/item_repository.dart';
import '../services/api_client.dart';
import '../services/auth_storage.dart';

class AppState extends ChangeNotifier {
  final AuthRepository authRepository;
  final ItemRepository itemRepository;
  final DashboardRepository dashboardRepository;
  final AuthStorage storage;

  AppState({
    required this.authRepository,
    required this.itemRepository,
    required this.dashboardRepository,
    required this.storage,
  });

  AppUser? user;
  bool restoring = true;
  bool loading = false;
  String? error;
  List<WatchItem> items = [];
  DashboardSummary? dashboard;

  bool get authenticated => user != null;

  Future<void> restoreSession() async {
    final token = await storage.getToken();
    if (token != null) {
      try {
        user = await authRepository.me();
        await _loadMainData();
      } catch (_) {
        await storage.clear();
        user = null;
      }
    }
    restoring = false;
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    await _auth(() => authRepository.register(name, email, password));
  }

  Future<void> login(String email, String password) async {
    await _auth(() => authRepository.login(email, password));
  }

  Future<void> _auth(Future<AuthSession> Function() action) async {
    await _run(() async {
      final session = await action();
      user = session.user;
      await storage.saveToken(session.token);
      await _loadMainData();
    });
  }

  Future<void> logout() async {
    await storage.clear();
    user = null;
    items = [];
    dashboard = null;
    notifyListeners();
  }

  Future<void> refresh([ItemFilters filters = const ItemFilters()]) async {
    await _run(() async {
      await _loadMainData(filters);
    });
  }

  Future<void> saveItem(WatchItem item, {bool creating = false}) async {
    await _run(() async {
      if (creating) {
        await itemRepository.create(item);
      } else {
        await itemRepository.update(item);
      }
      await _loadMainData();
    });
  }

  Future<void> deleteItem(int id) async {
    await _run(() async {
      await itemRepository.delete(id);
      await _loadMainData();
    });
  }

  Future<void> updateFavorite(int id, bool favorite) async {
    await _run(() async {
      await itemRepository.updateFavorite(id, favorite);
      await _loadMainData();
    });
  }

  Future<void> _loadMainData([ItemFilters filters = const ItemFilters()]) async {
    items = await itemRepository.list(filters);
    dashboard = await dashboardRepository.summary();
  }

  Future<void> _run(Future<void> Function() work) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await work();
    } catch (exception) {
      if (exception is ApiException && exception.statusCode == 401) {
        await storage.clear();
        user = null;
        items = [];
        dashboard = null;
      }
      error = exception.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
