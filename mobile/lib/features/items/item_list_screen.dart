import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../models/enums.dart';
import '../../repositories/item_repository.dart';
import '../../widgets/app_error_banner.dart';
import '../../widgets/item_card.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

class ItemListScreen extends StatefulWidget {
  const ItemListScreen({super.key});

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  ItemType? _type;
  ItemStatus? _status;
  bool _favorites = false;
  String _sort = 'updatedAt';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Minha lista')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ItemFormScreen())),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                AppErrorBanner(message: app.error),
                TextField(
                  controller: _search,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar por titulo'),
                  onSubmitted: (_) => _apply(),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    DropdownButton<ItemType?>(
                      value: _type,
                      hint: const Text('Tipo'),
                      items: [null, ...ItemType.values]
                          .map((type) => DropdownMenuItem(value: type, child: Text(type?.label ?? 'Todos')))
                          .toList(),
                      onChanged: (value) => setState(() => _type = value),
                    ),
                    DropdownButton<ItemStatus?>(
                      value: _status,
                      hint: const Text('Status'),
                      items: [null, ...ItemStatus.values]
                          .map((status) => DropdownMenuItem(value: status, child: Text(status?.label ?? 'Todos')))
                          .toList(),
                      onChanged: (value) => setState(() => _status = value),
                    ),
                    FilterChip(
                      selected: _favorites,
                      label: const Text('Favoritos'),
                      avatar: const Icon(Icons.favorite, size: 18),
                      onSelected: (value) => setState(() => _favorites = value),
                    ),
                    DropdownButton<String>(
                      value: _sort,
                      items: const [
                        DropdownMenuItem(value: 'updatedAt', child: Text('Atualizacao')),
                        DropdownMenuItem(value: 'createdAt', child: Text('Cadastro')),
                        DropdownMenuItem(value: 'title', child: Text('Titulo')),
                        DropdownMenuItem(value: 'rating', child: Text('Nota')),
                      ],
                      onChanged: (value) => setState(() => _sort = value ?? 'updatedAt'),
                    ),
                    FilledButton.icon(onPressed: _apply, icon: const Icon(Icons.tune), label: const Text('Filtrar')),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: app.loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () => context.read<AppState>().refresh(),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                      itemCount: app.items.length,
                      itemBuilder: (context, index) {
                        final item = app.items[index];
                        return ItemCard(
                          item: item,
                          onFavoriteChanged: (favorite) => context.read<AppState>().updateFavorite(item.id, favorite),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item))),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _apply() {
    context.read<AppState>().refresh(ItemFilters(
          type: _type,
          status: _status,
          favorite: _favorites ? true : null,
          search: _search.text,
          sort: _sort,
        ));
  }
}
