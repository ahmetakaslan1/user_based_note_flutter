import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../product/models/note.dart';
import '../provider/notes_provider.dart';
import '../../categories/provider/categories_provider.dart';
import '../../tags/provider/tags_provider.dart';

class NoteDetailScreen extends ConsumerStatefulWidget {
  final Note note;

  const NoteDetailScreen({super.key, required this.note});

  @override
  ConsumerState<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends ConsumerState<NoteDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late Category? _selectedCategory;
  late List<Tag> _selectedTags;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);
    _contentController = TextEditingController(text: widget.note.content);
    _selectedCategory = widget.note.category;
    _selectedTags = List.from(widget.note.tags);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _handleUpdate() async {
    await ref
        .read(notesProvider.notifier)
        .updateNote(
          widget.note.id,
          _titleController.text,
          _contentController.text,
          categoryId: _selectedCategory?.id,
          tagIds: _selectedTags.map((tag) => tag.id).toList(),
        );

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Not güncellendi!')));
      setState(() => _isEditing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notesState = ref.watch(notesProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final tagsAsync = ref.watch(tagsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Notu Düzenle' : 'Not Detayı'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
            ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: notesState.isLoading ? null : _handleUpdate,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (notesState.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    notesState.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Başlık',
                  border: OutlineInputBorder(),
                ),
                enabled: _isEditing,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _isEditing ? null : Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              if (_isEditing)
                categoriesAsync.when(
                  data: (categories) => DropdownButtonFormField<Category>(
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedCategory,
                    items: [
                      const DropdownMenuItem<Category>(
                        value: null,
                        child: Text('Kategori Yok'),
                      ),
                      ...categories.map((cat) {
                        return DropdownMenuItem(
                          value: cat,
                          child: Text(cat.name),
                        );
                      }),
                    ],
                    onChanged: (value) =>
                        setState(() => _selectedCategory = value),
                  ),
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) => const SizedBox.shrink(),
                )
              else if (_selectedCategory != null)
                Chip(
                  label: Text(_selectedCategory!.name),
                  backgroundColor:
                      _selectedCategory!.color != null &&
                          _selectedCategory!.color!.isNotEmpty
                      ? Color(
                          int.parse(
                            _selectedCategory!.color!.replaceFirst('#', '0xFF'),
                          ),
                        )
                      : null,
                ),
              const SizedBox(height: 16),
              if (_isEditing)
                tagsAsync.when(
                  data: (tags) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Etiketler:'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: tags.map((tag) {
                          final isSelected = _selectedTags.any(
                            (t) => t.id == tag.id,
                          );
                          return FilterChip(
                            label: Text(tag.name),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedTags.add(tag);
                                } else {
                                  _selectedTags.removeWhere(
                                    (t) => t.id == tag.id,
                                  );
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) => const SizedBox.shrink(),
                )
              else if (_selectedTags.isNotEmpty)
                Wrap(
                  spacing: 8,
                  children: _selectedTags
                      .map((tag) => Chip(label: Text(tag.name)))
                      .toList(),
                ),
              const SizedBox(height: 16),
              SizedBox(
                height: 300,
                child: TextField(
                  controller: _contentController,
                  decoration: const InputDecoration(
                    labelText: 'İçerik',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  enabled: _isEditing,
                  style: TextStyle(color: _isEditing ? null : Colors.black87),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
