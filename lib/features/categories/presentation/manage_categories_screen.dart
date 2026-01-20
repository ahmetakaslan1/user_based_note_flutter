import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/categories_provider.dart';
import '../data/categories_repository.dart';
import '../../../product/models/note.dart';

class ManageCategoriesScreen extends ConsumerStatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  ConsumerState<ManageCategoriesScreen> createState() =>
      _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState
    extends ConsumerState<ManageCategoriesScreen> {
  final _nameController = TextEditingController();
  final _colorController = TextEditingController(text: '#6200EE');
  bool _isLoading = false;
  Category? _editingCategory;

  @override
  void dispose() {
    _nameController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  Future<void> _saveCategory() async {
    if (_nameController.text.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final colorValue = _colorController.text.trim();
      if (_editingCategory == null) {
        await CategoriesRepository().createCategory(
          _nameController.text,
          color: colorValue.isNotEmpty ? colorValue : null,
        );
      } else {
        await CategoriesRepository().updateCategory(
          _editingCategory!.id,
          _nameController.text,
          color: colorValue.isNotEmpty ? colorValue : null,
        );
      }
      _nameController.clear();
      _colorController.text = '#6200EE';
      _editingCategory = null;
      ref.invalidate(categoriesProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _editingCategory == null
                  ? 'Kategori oluşturuldu!'
                  : 'Kategori güncellendi!',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteCategory(int id) async {
    try {
      await CategoriesRepository().deleteCategory(id);
      ref.invalidate(categoriesProvider);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Kategori silindi!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  void _startEdit(Category category) {
    setState(() {
      _editingCategory = category;
      _nameController.text = category.name;
      _colorController.text = category.color ?? '#6200EE';
    });
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kategoriler')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Kategori Adı',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _colorController,
                  decoration: const InputDecoration(
                    labelText: 'Renk (Hex)',
                    border: OutlineInputBorder(),
                    hintText: '#6200EE',
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveCategory,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Text(
                          _editingCategory == null
                              ? 'Kategori Oluştur'
                              : 'Kategoriyi Güncelle',
                        ),
                ),
                if (_editingCategory != null)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _editingCategory = null;
                        _nameController.clear();
                        _colorController.text = '#6200EE';
                      });
                    },
                    child: const Text('İptal'),
                  ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: categoriesAsync.when(
              data: (categories) => categories.isEmpty
                  ? const Center(child: Text('Henüz kategori yok'))
                  : ListView.builder(
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                cat.color != null && cat.color!.isNotEmpty
                                ? Color(
                                    int.parse(
                                      cat.color!.replaceFirst('#', '0xFF'),
                                    ),
                                  )
                                : null,
                          ),
                          title: Text(cat.name),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _startEdit(cat),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Kategoriyi Sil'),
                                      content: const Text(
                                        'Bu kategoriyi silmek istediğinize emin misiniz?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('İptal'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text('Sil'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    await _deleteCategory(cat.id);
                                  }
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Hata: $err')),
            ),
          ),
        ],
      ),
    );
  }
}
