import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../models/watch_item.dart';

class ItemCard extends StatelessWidget {
  final WatchItem item;
  final VoidCallback onTap;
  final ValueChanged<bool> onFavoriteChanged;

  const ItemCard({super.key, required this.item, required this.onTap, required this.onFavoriteChanged});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Cover(item: item),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _Chip(icon: _typeIcon(item.type), label: item.type.label),
                        _Chip(icon: _statusIcon(item.status), label: item.status.label),
                        if (item.rating != null) _Chip(icon: Icons.star_rate_rounded, label: item.rating!.toStringAsFixed(1)),
                      ],
                    ),
                    if (item.tags.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(item.tags.map((tag) => '#$tag').join(' '), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Favoritar',
                onPressed: () => onFavoriteChanged(!item.favorite),
                icon: Icon(item.favorite ? Icons.favorite : Icons.favorite_border),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _typeIcon(ItemType type) => switch (type) {
        ItemType.movie => Icons.movie,
        ItemType.series => Icons.live_tv,
        ItemType.anime => Icons.auto_awesome,
        ItemType.book => Icons.menu_book,
        ItemType.game => Icons.sports_esports,
        ItemType.other => Icons.bookmark,
      };

  IconData _statusIcon(ItemStatus status) => switch (status) {
        ItemStatus.planned => Icons.schedule,
        ItemStatus.inProgress => Icons.play_circle,
        ItemStatus.completed => Icons.check_circle,
        ItemStatus.paused => Icons.pause_circle,
        ItemStatus.abandoned => Icons.cancel,
      };
}

class _Cover extends StatelessWidget {
  final WatchItem item;

  const _Cover({required this.item});

  @override
  Widget build(BuildContext context) {
    final url = item.coverUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 64,
        height: 88,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: url == null || url.isEmpty
            ? Icon(Icons.image, color: Theme.of(context).colorScheme.primary)
            : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Chip({required this.icon, required this.label});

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
