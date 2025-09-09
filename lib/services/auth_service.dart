import 'package:dio/dio.dart';
import '../models/user_model.dart';

class AuthService {
  final Dio _dio = Dio();
  final String baseUrl = "http://10.0.2.2:8080";
  // NOTE: pakai http://192.168.xxx.xxx:8080 kalau run di device fisik

  /// Login user
  Future<UserModel?> login(String email, String password) async {
    try {
      final response = await _dio.post(
        "$baseUrl/login",
        data: {"email": email, "password": password},
      );

      print("Login response: ${response.data}");

      if (response.statusCode == 200 && response.data['user'] != null) {
        return UserModel.fromJson(response.data['user']);
      }
    } catch (e) {
      print("Login error: $e");
    }
    return null;
  }

  Future<UserModel?> updateProfile(
    String userId,
    String name,
    String email,
  ) async {
    try {
      final response = await _dio.put(
        "$baseUrl/users/$userId",
        data: {"name": name, "email": email},
      );

      if (response.statusCode == 200) {
        final data = response.data;

        // Kalau backend balikin user lengkap
        if (data is Map && data.containsKey("id")) {
          return UserModel.fromJson(data as Map<String, dynamic>);
        }

        // Kalau backend cuma balikin success/boolean
        return UserModel(id: userId, name: name, email: email);
      }
    } catch (e) {
      print("Error updateProfile: $e");
    }
    return null;
  }

  /// Register user
  Future<UserModel?> register(
    String email,
    String name,
    String password,
  ) async {
    try {
      final response = await _dio.post(
        "$baseUrl/users",
        data: {"email": email, "password": password, "name": name},
      );

      print("Register response: ${response.data}");

      if (response.statusCode == 201 && response.data['id'] != null) {
        return UserModel(id: response.data['id'], email: email, name: name);
      }
    } catch (e) {
      print("Register error: $e");
    }
    return null;
  }
}
