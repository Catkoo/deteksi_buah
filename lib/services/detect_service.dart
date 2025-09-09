import 'dart:io';
import 'package:dio/dio.dart';

class DetectService {
  final Dio _dio = Dio();
  final String baseUrl = "http://10.0.2.2:8080";
  // NOTE: kalau di device fisik, ganti jadi IP PC, misalnya: http://192.168.1.13:8080

  Future<Map<String, dynamic>?> detectDisease({
    required String fruit,
    required File imageFile,
    required String userId,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        "user_id": userId,
        "image": await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split('/').last, // biar aman
        ),
      });

      final response = await _dio.post(
        "$baseUrl/detect/$fruit",
        data: formData,
        options: Options(contentType: "multipart/form-data"),
      );

      print("Detect response: ${response.data}");

      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(response.data);
      } else {
        print(
          "Detect failed: ${response.statusCode} ${response.statusMessage}",
        );
      }
    } catch (e) {
      print("Error detectDisease: $e");
    }
    return null;
  }
}
