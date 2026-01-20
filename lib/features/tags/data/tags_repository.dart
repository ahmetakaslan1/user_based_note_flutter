import 'package:dio/dio.dart';
import '../../../core/constants/app_urls.dart';
import '../../../core/init/network/network_manager.dart';
import '../../../product/models/note.dart';

class TagsRepository {
  final Dio _dio = NetworkManager.instance.dio;

  Future<List<Tag>> getTags() async {
    try {
      final response = await _dio.get(AppUrls.tags);
      if (response.statusCode == 200) {
        return (response.data as List).map((tag) => Tag.fromJson(tag)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Etiketler yüklenirken hata oluştu';
    }
  }

  Future<Tag> createTag(String name) async {
    try {
      final response = await _dio.post(AppUrls.tags, data: {'name': name});
      return Tag.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Etiket oluşturulurken hata oluştu';
    }
  }

  Future<Tag> updateTag(int id, String name) async {
    try {
      final response = await _dio.patch(
        '${AppUrls.tags}/$id',
        data: {'name': name},
      );
      return Tag.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Etiket güncellenirken hata oluştu';
    }
  }

  Future<void> deleteTag(int id) async {
    try {
      await _dio.delete('${AppUrls.tags}/$id');
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Etiket silinirken hata oluştu';
    }
  }
}
