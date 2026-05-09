import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../models/enums.dart';
import '../../services/api_client.dart';
import 'explore_repository.dart';
import 'explore_result_card.dart';
import 'explore_result_model.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();
  String _type = 'movie';
  bool _loading = false;
  String? _error;
  List<ExploreResult> _results = [];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explorar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Pesquisar filmes e series',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(tooltip: 'Pesquisar', onPressed: _searchTitles, icon: const Icon(Icons.arrow_forward)),
            ),
            onSubmitted: (_) => _searchTitles(),
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'movie', icon: Icon(Icons.movie), label: Text('Filmes')),
              ButtonSegment(value: 'tv', icon: Icon(Icons.live_tv), label: Text('Series')),
              ButtonSegment(value: 'all', icon: Icon(Icons.public), label: Text('Todos')),
            ],
            selected: {_type},
            onSelectionChanged: (value) => setState(() => _type = value.first),
          ),
          const SizedBox(height: 16),
          if (_error != null) _ErrorBox(message: _error!),
          if (_loading) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
          if (!_loading && _results.isEmpty && _error == null)
            const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(child: Text('Pesquise um titulo para descobrir filmes e series.')),
            ),
          for (final result in _results)
            ExploreResultCard(
              result: result,
              onAdd: () => _chooseStatusAndAdd(result),
            ),
        ],
      ),
    );
  }

  Future<void> _searchTitles() async {
    final query = _search.text.trim();
    if (query.length < 2) {
      setState(() {
        _error = 'Digite pelo menos 2 caracteres para pesquisar.';
        _results = [];
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repository = context.read<ExploreRepository>();
      final results = await repository.search(query: query, type: _type);
      setState(() {
        _results = results;
        _error = results.isEmpty ? 'Nenhum resultado encontrado.' : null;
      });
    } catch (exception) {
      setState(() => _error = _friendlyError(exception));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _chooseStatusAndAdd(ExploreResult result) async {
    final status = await showModalBottomSheet<ItemStatus>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(result.title), subtitle: const Text('Escolha o status inicial')),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Quero ver'),
              onTap: () => Navigator.pop(context, ItemStatus.planned),
            ),
            ListTile(
              leading: const Icon(Icons.play_circle),
              title: const Text('Em andamento'),
              onTap: () => Navigator.pop(context, ItemStatus.inProgress),
            ),
            ListTile(
              leading: const Icon(Icons.check_circle),
              title: const Text('Concluido'),
              onTap: () => Navigator.pop(context, ItemStatus.completed),
            ),
          ],
        ),
      ),
    );
    if (status == null || !mounted) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<ExploreRepository>().addToList(result, status);
      if (mounted) {
        await context.read<AppState>().refresh();
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Titulo adicionado a sua lista.')));
      }
    } catch (exception) {
      if (mounted) {
        setState(() => _error = _friendlyError(exception));
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _friendlyError(Object exception) {
    if (exception is ApiException && exception.statusCode == 401) {
      context.read<AppState>().logout();
      return 'Sua sessao expirou. Entre novamente.';
    }
    final message = exception.toString();
    if (message.contains('Esse titulo ja esta na sua lista')) {
      return 'Esse titulo ja esta na sua lista.';
    }
    return message;
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;

  const _ErrorBox({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message, style: const TextStyle(color: Colors.redAccent)),
    );
  }
}
