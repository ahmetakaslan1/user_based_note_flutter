import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../provider/notes_provider.dart';
import '../../../features/auth/provider/auth_provider.dart';

class NotesListScreen extends ConsumerWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesState = ref.watch(notesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notlarım'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'categories') {
                context.push('/manage-categories');
              } else if (value == 'tags') {
                context.push('/manage-tags');
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'categories',
                child: Text('Kategorileri Yönet'),
              ),
              const PopupMenuItem(
                value: 'tags',
                child: Text('Etiketleri Yönet'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
      body: notesState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : notesState.error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    notesState.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () =>
                        ref.read(notesProvider.notifier).loadNotes(),
                    child: const Text('Tekrar Dene'),
                  ),
                ],
              ),
            )
          : notesState.notes.isEmpty
          ? const Center(child: Text('Henüz not yok. Hemen bir tane oluştur!'))
          : RefreshIndicator(
              onRefresh: () => ref.read(notesProvider.notifier).loadNotes(),
              child: ListView.builder(
                itemCount: notesState.notes.length,
                itemBuilder: (context, index) {
                  final note = notesState.notes[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: ListTile(
                      onTap: () => context.push('/note-detail', extra: note),
                      title: Text(note.title),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            note.content,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (note.category != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Chip(
                                label: Text(note.category!.name),
                                backgroundColor:
                                    note.category!.color != null &&
                                        note.category!.color!.isNotEmpty
                                    ? Color(
                                        int.parse(
                                          note.category!.color!.replaceFirst(
                                            '#',
                                            '0xFF',
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          if (note.tags.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Wrap(
                                spacing: 4,
                                children: note.tags
                                    .map(
                                      (tag) => Chip(
                                        label: Text(tag.name),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Notu Sil'),
                              content: const Text(
                                'Bu notu silmek istediğinize emin misiniz?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('İptal'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Sil'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await ref
                                .read(notesProvider.notifier)
                                .deleteNote(note.id);
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/create-note'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
