import 'package:dio/dio.dart';
import '../../../core/constants/app_urls.dart';
import '../../../core/init/network/network_manager.dart';

class AuthRepository {
  final Dio _dio = NetworkManager.instance.dio;

  Future<String?> login(String email, String password) async {
    try {
      final response = await _dio.post(
        AppUrls.login,
        data: {'email': email, 'password': password},
      );

      print('Login response: ${response.data}');
      print('Status code: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Backend might return token directly or in accessToken field
        if (response.data is String) {
          return response.data;
        } else if (response.data is Map) {
          return response.data['accessToken'] ?? response.data['access_token'];
        }
      }
      return null;
    } on DioException catch (e) {
      print('Login error: ${e.response?.data}');
      throw e.response?.data['message'] ?? 'Bir hata oluştu';
    }
  }

  Future<void> register(String email, String password, String name) async {
    try {
      await _dio.post(
        AppUrls.register,
        data: {'email': email, 'password': password, 'name': name},
      );
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Kayıt olurken hata oluştu';
    }
  }
}
