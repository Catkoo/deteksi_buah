import 'package:dio/dio.dart';

class ArticleService {
  final Dio _dio = Dio();
  final String baseUrl =
      "http://10.0.2.2:8080"; // emulator, ganti kalau real device

  Future<List<Map<String, dynamic>>> getArticles() async {
    try {
      final response = await _dio.get("$baseUrl/articles");
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data);
      }
    } catch (e) {
      print("Error getArticles: $e");
    }
    return [];
  }
}
