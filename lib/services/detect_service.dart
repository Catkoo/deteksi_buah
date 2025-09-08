import 'dart:io';
import 'package:dio/dio.dart';

class DetectService {
  final Dio _dio = Dio();
  final String baseUrl =
      "http://10.0.2.2:8080"; // ganti ke GCP kalau sudah hosting

  Future<Map<String, dynamic>?> detectDisease({
    required String fruit,
    required File imageFile,
    required String userId,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        "user_id": userId,
        "image": await MultipartFile.fromFile(imageFile.path),
      });

      final response = await _dio.post(
        "$baseUrl/detect/$fruit",
        data: formData,
      );

      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (e) {
      print("Error detectDisease: $e");
    }
    return null;
  }
}
