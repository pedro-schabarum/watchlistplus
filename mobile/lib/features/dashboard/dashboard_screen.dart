import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../models/enums.dart';
import '../../widgets/stat_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final data = app.dashboard;
    return Scaffold(
      appBar: AppBar(title: const Text('Analise')),
      body: data == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => context.read<AppState>().refresh(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GridView.count(
                    crossAxisCount: MediaQuery.sizeOf(context).width > 640 ? 4 : 2,
                    childAspectRatio: 1.55,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      StatTile(label: 'Media notas', value: data.averageRating.toStringAsFixed(1), icon: Icons.star),
                      StatTile(label: 'Concluidos no mes', value: '${data.completedThisMonth}', icon: Icons.event_available),
                      StatTile(label: 'Favoritos', value: '${data.favorites}', icon: Icons.favorite),
                      StatTile(label: 'Total', value: '${data.total}', icon: Icons.library_books),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _Section(title: 'Por tipo', values: data.byType, labels: {for (final type in ItemType.values) type.api: type.label}),
                  _Section(title: 'Por status', values: data.byStatus, labels: {for (final status in ItemStatus.values) status.api: status.label}),
                  _Section(title: 'Favoritos', values: data.favoriteDistribution, labels: const {'favorites': 'Favoritos', 'notFavorites': 'Nao favoritos'}),
                  const SizedBox(height: 16),
                  Text('Top 5 avaliados', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  for (final item in data.topRated)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.workspace_premium),
                      title: Text(item.title),
                      trailing: Text(item.rating?.toStringAsFixed(1) ?? '-'),
                    ),
                ],
              ),
            ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Map<String, int> values;
  final Map<String, String> labels;

  const _Section({required this.title, required this.values, required this.labels});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final entry in values.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(child: Text(labels[entry.key] ?? entry.key)),
                    Text('${entry.value}'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
