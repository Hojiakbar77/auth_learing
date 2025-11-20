import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class AuthService {
  static const String baseUrl = 'https://dummyjson.com/auth';

  // Login funksiyasi
  static Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'username': username.trim(),
          'password': password.trim(),
          'expiresInMins': 30,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        return UserModel.fromJson(data);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Login yoki parol xato!');
      }
    } on http.ClientException {
      throw Exception('Internet bilan bog\'lanishda xatolik');
    } on FormatException {
      throw Exception('Ma\'lumotni o\'qishda xatolik');
    } catch (e) {
      throw Exception('Xatolik yuz berdi: ${e.toString()}');
    }
  }

  // Token validatsiyasi (agar kerak bo'lsa)
  static Future<bool> validateToken(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/me'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}