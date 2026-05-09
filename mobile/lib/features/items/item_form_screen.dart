import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../models/enums.dart';
import '../../models/watch_item.dart';
import '../../widgets/app_error_banner.dart';
import 'item_form_data.dart';

class ItemFormScreen extends StatefulWidget {
  final WatchItem? item;

  const ItemFormScreen({super.key, this.item});

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _rating;
  late final TextEditingController _season;
  late final TextEditingController _episode;
  late final TextEditingController _currentPage;
  late final TextEditingController _totalPages;
  late final TextEditingController _playedHours;
  late final TextEditingController _percentage;
  late final TextEditingController _startDate;
  late final TextEditingController _finishDate;
  late final TextEditingController _notes;
  late final TextEditingController _link;
  late final TextEditingController _cover;
  late final TextEditingController _tags;
  ItemType _type = ItemType.movie;
  ItemStatus _status = ItemStatus.planned;
  bool _favorite = false;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _title = TextEditingController(text: item?.title ?? '');
    _rating = TextEditingController(text: item?.rating?.toString() ?? '');
    _season = TextEditingController(text: item?.currentSeason?.toString() ?? '');
    _episode = TextEditingController(text: item?.currentEpisode?.toString() ?? '');
    _currentPage = TextEditingController(text: item?.currentPage?.toString() ?? '');
    _totalPages = TextEditingController(text: item?.totalPages?.toString() ?? '');
    _playedHours = TextEditingController(text: item?.playedHours?.toString() ?? '');
    _percentage = TextEditingController(text: item?.completionPercentage?.toString() ?? '');
    _startDate = TextEditingController(text: ItemFormData.formatDate(item?.startDate));
    _finishDate = TextEditingController(text: ItemFormData.formatDate(item?.finishDate));
    _notes = TextEditingController(text: item?.notes ?? '');
    _link = TextEditingController(text: item?.externalLink ?? '');
    _cover = TextEditingController(text: item?.coverUrl ?? '');
    _tags = TextEditingController(text: item?.tags.join(', ') ?? '');
    _type = item?.type ?? ItemType.movie;
    _status = item?.status ?? ItemStatus.planned;
    _favorite = item?.favorite ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _rating.dispose();
    _season.dispose();
    _episode.dispose();
    _currentPage.dispose();
    _totalPages.dispose();
    _playedHours.dispose();
    _percentage.dispose();
    _startDate.dispose();
    _finishDate.dispose();
    _notes.dispose();
    _link.dispose();
    _cover.dispose();
    _tags.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final editing = widget.item != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Editar item' : 'Novo item')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppErrorBanner(message: app.error),
            TextFormField(controller: _title, decoration: const InputDecoration(labelText: 'Titulo'), validator: _required),
            const SizedBox(height: 12),
            _ResponsivePair(
              first: DropdownButtonFormField<ItemType>(
                    initialValue: _type,
                    decoration: const InputDecoration(labelText: 'Tipo'),
                    items: ItemType.values.map((type) => DropdownMenuItem(value: type, child: Text(type.label))).toList(),
                    onChanged: (value) => setState(() => _type = value ?? ItemType.movie),
                  ),
              second: DropdownButtonFormField<ItemStatus>(
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: ItemStatus.values.map((status) => DropdownMenuItem(value: status, child: Text(status.label))).toList(),
                    onChanged: (value) => setState(() => _status = value ?? ItemStatus.planned),
                  ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _rating,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Nota 0 a 10'),
              validator: _ratingValidator,
            ),
            SwitchListTile(value: _favorite, onChanged: (value) => setState(() => _favorite = value), title: const Text('Favorito')),
            const SizedBox(height: 8),
            _ResponsivePair(
              first: TextFormField(controller: _startDate, decoration: const InputDecoration(labelText: 'Inicio yyyy-mm-dd'), validator: _dateValidator),
              second: TextFormField(controller: _finishDate, decoration: const InputDecoration(labelText: 'Conclusao yyyy-mm-dd'), validator: _dateValidator),
            ),
            const SizedBox(height: 8),
            Text('Progresso', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _ResponsivePair(
              first: TextFormField(controller: _season, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Temporada'), validator: _nonNegativeIntValidator),
              second: TextFormField(controller: _episode, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Episodio'), validator: _nonNegativeIntValidator),
            ),
            const SizedBox(height: 12),
            _ResponsivePair(
              first: TextFormField(controller: _currentPage, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Pagina atual'), validator: _nonNegativeIntValidator),
              second: TextFormField(controller: _totalPages, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total paginas'), validator: _nonNegativeIntValidator),
            ),
            const SizedBox(height: 12),
            _ResponsivePair(
              first: TextFormField(controller: _playedHours, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Horas jogadas'), validator: _nonNegativeDoubleValidator),
              second: TextFormField(controller: _percentage, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '% concluido'), validator: _percentageValidator),
            ),
            const SizedBox(height: 12),
            TextFormField(controller: _cover, decoration: const InputDecoration(labelText: 'URL da capa')),
            const SizedBox(height: 12),
            TextFormField(controller: _link, decoration: const InputDecoration(labelText: 'Link externo')),
            const SizedBox(height: 12),
            TextFormField(controller: _tags, decoration: const InputDecoration(labelText: 'Tags separadas por virgula')),
            const SizedBox(height: 12),
            TextFormField(controller: _notes, minLines: 3, maxLines: 6, decoration: const InputDecoration(labelText: 'Observacoes')),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: app.loading ? null : _save,
              icon: app.loading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty ? 'Campo obrigatorio.' : null;

  String? _dateValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return ItemFormData.parseDate(value) == null ? 'Use yyyy-mm-dd.' : null;
  }

  String? _ratingValidator(String? value) {
    final parsed = ItemFormData.parseDouble(value ?? '');
    if ((value ?? '').trim().isEmpty) {
      return null;
    }
    if (parsed == null || parsed < 0 || parsed > 10) {
      return 'Use um valor de 0 a 10.';
    }
    return null;
  }

  String? _percentageValidator(String? value) {
    final parsed = ItemFormData.parseInt(value ?? '');
    if ((value ?? '').trim().isEmpty) {
      return null;
    }
    if (parsed == null || parsed < 0 || parsed > 100) {
      return 'Use 0 a 100.';
    }
    return null;
  }

  String? _nonNegativeIntValidator(String? value) {
    final parsed = ItemFormData.parseInt(value ?? '');
    if ((value ?? '').trim().isEmpty) {
      return null;
    }
    return parsed == null || parsed < 0 ? 'Use numero positivo.' : null;
  }

  String? _nonNegativeDoubleValidator(String? value) {
    final parsed = ItemFormData.parseDouble(value ?? '');
    if ((value ?? '').trim().isEmpty) {
      return null;
    }
    return parsed == null || parsed < 0 ? 'Use numero positivo.' : null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final base = widget.item;
    final data = ItemFormData(
      title: _title.text.trim(),
      type: _type,
      status: _status,
      rating: ItemFormData.parseDouble(_rating.text),
      favorite: _favorite,
      currentSeason: ItemFormData.parseInt(_season.text),
      currentEpisode: ItemFormData.parseInt(_episode.text),
      currentPage: ItemFormData.parseInt(_currentPage.text),
      totalPages: ItemFormData.parseInt(_totalPages.text),
      playedHours: ItemFormData.parseDouble(_playedHours.text),
      completionPercentage: ItemFormData.parseInt(_percentage.text),
      notes: ItemFormData.blankToNull(_notes.text),
      externalLink: ItemFormData.blankToNull(_link.text),
      coverUrl: ItemFormData.blankToNull(_cover.text),
      tags: ItemFormData.parseTags(_tags.text),
      startDate: ItemFormData.parseDate(_startDate.text),
      finishDate: ItemFormData.parseDate(_finishDate.text),
    );
    final errors = data.validate();
    if (errors.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errors.first)));
      return;
    }
    final item = data.toWatchItem(existing: base);
    await context.read<AppState>().saveItem(item, creating: base == null);
    if (mounted && context.read<AppState>().error == null) {
      Navigator.pop(context);
    }
  }

}

class _ResponsivePair extends StatelessWidget {
  final Widget first;
  final Widget second;

  const _ResponsivePair({required this.first, required this.second});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 420) {
          return Column(
            children: [
              first,
              const SizedBox(height: 12),
              second,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: first),
            const SizedBox(width: 12),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}
