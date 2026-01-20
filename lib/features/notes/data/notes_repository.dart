import 'package:dio/dio.dart';
import '../../../core/constants/app_urls.dart';
import '../../../core/init/network/network_manager.dart';
import '../../../product/models/note.dart';

class NotesRepository {
  final Dio _dio = NetworkManager.instance.dio;

  Future<List<Note>> getNotes() async {
    try {
      final response = await _dio.get(AppUrls.notes);
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((note) => Note.fromJson(note))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Notlar yüklenirken hata oluştu';
    }
  }

  Future<Note> createNote(
    String title,
    String content, {
    int? categoryId,
    List<int>? tagIds,
  }) async {
    try {
      final response = await _dio.post(
        AppUrls.notes,
        data: {
          'title': title,
          'content': content,
          if (categoryId != null) 'categoryId': categoryId,
          if (tagIds != null && tagIds.isNotEmpty) 'tagIds': tagIds,
        },
      );
      return Note.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Not oluşturulurken hata oluştu';
    }
  }

  Future<void> deleteNote(int id) async {
    try {
      await _dio.delete('${AppUrls.notes}/$id');
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Not silinirken hata oluştu';
    }
  }

  Future<Note> updateNote(
    int id,
    String title,
    String content, {
    int? categoryId,
    List<int>? tagIds,
  }) async {
    try {
      final response = await _dio.patch(
        '${AppUrls.notes}/$id',
        data: {
          'title': title,
          'content': content,
          if (categoryId != null) 'categoryId': categoryId,
          if (tagIds != null) 'tagIds': tagIds,
        },
      );
      return Note.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Not güncellenirken hata oluştu';
    }
  }
}
