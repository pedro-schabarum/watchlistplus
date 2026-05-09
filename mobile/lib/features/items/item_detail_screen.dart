import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../models/enums.dart';
import '../../models/watch_item.dart';
import 'item_form_screen.dart';

class ItemDetailScreen extends StatelessWidget {
  final WatchItem item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final originalItem = item;
    final matches = app.items.where((candidate) => candidate.id == originalItem.id);
    final currentItem = matches.isEmpty ? null : matches.first;
    final selectedItem = currentItem ?? item;
    final dateFormat = DateFormat('dd/MM/yyyy');
    return Scaffold(
      appBar: AppBar(
        title: Text(selectedItem.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Favoritar',
            onPressed: () => context.read<AppState>().updateFavorite(selectedItem.id, !selectedItem.favorite),
            icon: Icon(selectedItem.favorite ? Icons.favorite : Icons.favorite_border),
          ),
          IconButton(
            tooltip: 'Editar',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ItemFormScreen(item: selectedItem))),
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            tooltip: 'Excluir',
            onPressed: () => _confirmDelete(context),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (selectedItem.coverUrl != null && selectedItem.coverUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(selectedItem.coverUrl!, height: 320, fit: BoxFit.cover),
            ),
          const SizedBox(height: 16),
          Text(selectedItem.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(selectedItem.type.label)),
              Chip(label: Text(selectedItem.status.label)),
              if (selectedItem.rating != null) Chip(label: Text('Nota ${selectedItem.rating!.toStringAsFixed(1)}')),
              if (selectedItem.favorite) const Chip(label: Text('Favorito')),
            ],
          ),
          const SizedBox(height: 16),
          _Info(label: 'Inicio', value: selectedItem.startDate == null ? '-' : dateFormat.format(selectedItem.startDate!)),
          _Info(label: 'Conclusao', value: selectedItem.finishDate == null ? '-' : dateFormat.format(selectedItem.finishDate!)),
          if (selectedItem.releaseYear != null) _Info(label: 'Ano', value: '${selectedItem.releaseYear}'),
          if (selectedItem.source != null) _Info(label: 'Fonte', value: selectedItem.source!),
          if (selectedItem.originalTitle != null) _Info(label: 'Titulo original', value: selectedItem.originalTitle!),
          _Info(label: 'Temporada/Episodio', value: '${selectedItem.currentSeason ?? '-'} / ${selectedItem.currentEpisode ?? '-'}'),
          _Info(label: 'Paginas', value: '${selectedItem.currentPage ?? '-'} / ${selectedItem.totalPages ?? '-'}'),
          _Info(label: 'Jogo', value: '${selectedItem.playedHours ?? '-'} h, ${selectedItem.completionPercentage ?? '-'}%'),
          if (selectedItem.externalLink != null) _Info(label: 'Link', value: selectedItem.externalLink!),
          if (selectedItem.tags.isNotEmpty) _Info(label: 'Tags', value: selectedItem.tags.join(', ')),
          if (selectedItem.overview != null && selectedItem.overview!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Sinopse', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(selectedItem.overview!),
          ],
          if (selectedItem.notes != null) ...[
            const SizedBox(height: 16),
            Text('Observacoes', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(selectedItem.notes!),
          ],
          const SizedBox(height: 16),
          Text('Historico simples', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text('Criado em ${dateFormat.format(selectedItem.createdAt)}. Atualizado em ${dateFormat.format(selectedItem.updatedAt)}.'),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir item?'),
        content: const Text('Esta acao remove o item apenas da sua conta.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await context.read<AppState>().deleteItem(item.id);
      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  }
}

class _Info extends StatelessWidget {
  final String label;
  final String value;

  const _Info({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
