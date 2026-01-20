import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../product/models/note.dart';
import '../data/tags_repository.dart';

final tagsProvider = FutureProvider<List<Tag>>((ref) async {
  final repository = TagsRepository();
  return await repository.getTags();
});
