import 'package:dio/dio.dart';
import '../../../core/constants/app_urls.dart';
import '../../../core/init/network/network_manager.dart';
import '../../../product/models/note.dart';

class CategoriesRepository {
  final Dio _dio = NetworkManager.instance.dio;

  Future<List<Category>> getCategories() async {
    try {
      final response = await _dio.get(AppUrls.categories);
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((cat) => Category.fromJson(cat))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw e.response?.data['message'] ??
          'Kategoriler yüklenirken hata oluştu';
    }
  }

  Future<Category> createCategory(String name, {String? color}) async {
    try {
      final response = await _dio.post(
        AppUrls.categories,
        data: {'name': name, if (color != null) 'color': color},
      );
      return Category.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ??
          'Kategori oluşturulurken hata oluştu';
    }
  }

  Future<Category> updateCategory(int id, String name, {String? color}) async {
    try {
      final response = await _dio.patch(
        '${AppUrls.categories}/$id',
        data: {'name': name, if (color != null) 'color': color},
      );
      return Category.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ??
          'Kategori güncellenirken hata oluştu';
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _dio.delete('${AppUrls.categories}/$id');
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Kategori silinirken hata oluştu';
    }
  }
}
