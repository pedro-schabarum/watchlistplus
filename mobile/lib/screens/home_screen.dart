import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../features/items/item_detail_screen.dart';
import '../features/items/item_form_screen.dart';
import '../repositories/item_repository.dart';
import '../widgets/app_error_banner.dart';
import '../widgets/item_card.dart';
import '../widgets/stat_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final summary = app.dashboard;
    final recent = app.items.take(5).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('WatchList+'),
        actions: [
          IconButton(tooltip: 'Sair', onPressed: context.read<AppState>().logout, icon: const Icon(Icons.logout)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ItemFormScreen())),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<AppState>().refresh(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppErrorBanner(message: app.error),
            TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Buscar rapidamente',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Buscar',
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () => context.read<AppState>().refresh(ItemFilters(search: _search.text)),
                ),
              ),
              onSubmitted: (value) => context.read<AppState>().refresh(ItemFilters(search: value)),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 640 ? 5 : 2;
                return GridView.count(
                  crossAxisCount: columns,
                  childAspectRatio: constraints.maxWidth > 640 ? 1.35 : 1.55,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    StatTile(label: 'Total', value: '${summary?.total ?? 0}', icon: Icons.library_books),
                    StatTile(label: 'Pendentes', value: '${summary?.pending ?? 0}', icon: Icons.schedule),
                    StatTile(label: 'Em andamento', value: '${summary?.inProgress ?? 0}', icon: Icons.play_circle),
                    StatTile(label: 'Concluidos', value: '${summary?.completed ?? 0}', icon: Icons.check_circle),
                    StatTile(label: 'Favoritos', value: '${summary?.favorites ?? 0}', icon: Icons.favorite),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Text('Recentes', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            if (app.loading) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
            if (!app.loading && recent.isEmpty) const Text('Nenhum item cadastrado ainda.'),
            for (final item in recent)
              ItemCard(
                item: item,
                onFavoriteChanged: (favorite) => context.read<AppState>().updateFavorite(item.id, favorite),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item))),
              ),
          ],
        ),
      ),
    );
  }
}
