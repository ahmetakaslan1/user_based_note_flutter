class AppUrls {
  // TODO: Buraya localhost olarak çalıştıracaksan ip adresini buraya yaz
  // TODO: http://buraya:3000/api
  static const String baseUrl = 'http://192.168.1.160:3000/api';

  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String notes = '$baseUrl/notes';
  static const String categories = '$baseUrl/categories';
  static const String tags = '$baseUrl/tags';
}
