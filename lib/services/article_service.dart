import 'package:dio/dio.dart';

class ArticleService {
  final Dio _dio = Dio();
  final String baseUrl = "http://10.0.2.2:8080";
  // NOTE: ganti ke IP PC kalau real device (contoh: http://192.168.1.13:8080)

  Future<List<Map<String, dynamic>>> getArticles() async {
    try {
      final response = await _dio.get("$baseUrl/articles");

      print("Articles response: ${response.data}");

      if (response.statusCode == 200) {
        if (response.data is List) {
          return List<Map<String, dynamic>>.from(response.data);
        }
      }
    } catch (e) {
      print("Error getArticles: $e");
    }
    return [];
  }
}
