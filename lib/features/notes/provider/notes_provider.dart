import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../product/models/note.dart';
import '../data/notes_repository.dart';

class NotesState {
  final List<Note> notes;
  final bool isLoading;
  final String? error;

  NotesState({this.notes = const [], this.isLoading = false, this.error});

  NotesState copyWith({List<Note>? notes, bool? isLoading, String? error}) {
    return NotesState(
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

final notesProvider = StateNotifierProvider<NotesNotifier, NotesState>((ref) {
  return NotesNotifier();
});

class NotesNotifier extends StateNotifier<NotesState> {
  final _repository = NotesRepository();

  NotesNotifier() : super(NotesState()) {
    loadNotes();
  }

  Future<void> loadNotes() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final notes = await _repository.getNotes();
      state = state.copyWith(notes: notes, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createNote(
    String title,
    String content, {
    int? categoryId,
    List<int>? tagIds,
  }) async {
    try {
      await _repository.createNote(
        title,
        content,
        categoryId: categoryId,
        tagIds: tagIds,
      );
      await loadNotes();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteNote(int id) async {
    try {
      await _repository.deleteNote(id);
      await loadNotes();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateNote(
    int id,
    String title,
    String content, {
    int? categoryId,
    List<int>? tagIds,
  }) async {
    try {
      await _repository.updateNote(
        id,
        title,
        content,
        categoryId: categoryId,
        tagIds: tagIds,
      );
      await loadNotes();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}
