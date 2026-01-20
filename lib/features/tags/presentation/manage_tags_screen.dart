import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/tags_provider.dart';
import '../data/tags_repository.dart';
import '../../../product/models/note.dart';

class ManageTagsScreen extends ConsumerStatefulWidget {
  const ManageTagsScreen({super.key});

  @override
  ConsumerState<ManageTagsScreen> createState() => _ManageTagsScreenState();
}

class _ManageTagsScreenState extends ConsumerState<ManageTagsScreen> {
  final _nameController = TextEditingController();
  bool _isLoading = false;
  Tag? _editingTag;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveTag() async {
    if (_nameController.text.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      if (_editingTag == null) {
        await TagsRepository().createTag(_nameController.text);
      } else {
        await TagsRepository().updateTag(_editingTag!.id, _nameController.text);
      }
      _nameController.clear();
      _editingTag = null;
      ref.invalidate(tagsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _editingTag == null
                  ? 'Etiket oluşturuldu!'
                  : 'Etiket güncellendi!',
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

  Future<void> _deleteTag(int id) async {
    try {
      await TagsRepository().deleteTag(id);
      ref.invalidate(tagsProvider);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Etiket silindi!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  void _startEdit(Tag tag) {
    setState(() {
      _editingTag = tag;
      _nameController.text = tag.name;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tagsAsync = ref.watch(tagsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Etiketler')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Etiket Adı',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveTag,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Text(
                          _editingTag == null
                              ? 'Etiket Oluştur'
                              : 'Etiketi Güncelle',
                        ),
                ),
                if (_editingTag != null)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _editingTag = null;
                        _nameController.clear();
                      });
                    },
                    child: const Text('İptal'),
                  ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: tagsAsync.when(
              data: (tags) => tags.isEmpty
                  ? const Center(child: Text('Henüz etiket yok'))
                  : ListView.builder(
                      itemCount: tags.length,
                      itemBuilder: (context, index) {
                        final tag = tags[index];
                        return ListTile(
                          title: Text(tag.name),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _startEdit(tag),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Etiketi Sil'),
                                      content: const Text(
                                        'Bu etiketi silmek istediğinize emin misiniz?',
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
                                    await _deleteTag(tag.id);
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
