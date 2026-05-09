import 'package:flutter/material.dart';

import 'explore_result_model.dart';

class ExploreResultCard extends StatelessWidget {
  final ExploreResult result;
  final VoidCallback onAdd;

  const ExploreResultCard({super.key, required this.result, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 78,
                height: 116,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: result.posterUrl == null
                    ? const Icon(Icons.movie)
                    : Image.network(result.posterUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(result.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _MetaChip(icon: result.mediaType == 'TV' ? Icons.live_tv : Icons.movie, label: result.mediaType == 'TV' ? 'Serie' : 'Filme'),
                      if (result.year != null) _MetaChip(icon: Icons.calendar_today, label: '${result.year}'),
                      if (result.voteAverage != null) _MetaChip(icon: Icons.star, label: result.voteAverage!.toStringAsFixed(1)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    result.overview?.isNotEmpty == true ? result.overview! : 'Sem sinopse disponivel.',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: onAdd,
                      icon: const Icon(Icons.playlist_add),
                      label: const Text('Adicionar'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
