import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../product/models/note.dart';
import '../data/categories_repository.dart';

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repository = CategoriesRepository();
  return await repository.getCategories();
});
