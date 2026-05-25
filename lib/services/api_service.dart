import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class FoodAnalysisResult {
  final String foodName;
  final int calories;
  final String detail;

  FoodAnalysisResult({
    required this.foodName,
    required this.calories,
    required this.detail,
  });

  factory FoodAnalysisResult.fromJson(Map<String, dynamic> json) {
    return FoodAnalysisResult(
      foodName: json['food_name'] as String? ?? '',
      calories: json['calories'] as int? ?? 0,
      detail: json['detail'] as String? ?? '',
    );
  }
}

/// Backend API client for cloud services.
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _token;

  // Change this to your backend URL after deployment
  static const String _baseUrl = 'https://daylog-api.onrender.com';

  void setToken(String token) => _token = token;
  void clearToken() => _token = null;

  /// Analyze a food image and return food name + estimated calories.
  Future<FoodAnalysisResult?> analyzeFood(String imagePath) async {
    try {
      final uri = Uri.parse('$_baseUrl/analyze-food');
      final request = http.MultipartRequest('POST', uri);
      request.files.add(await http.MultipartFile.fromPath('file', imagePath));

      final response = await request.send().timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        final body = await response.stream.bytesToString();
        final json = jsonDecode(body) as Map<String, dynamic>;
        return FoodAnalysisResult.fromJson(json);
      }
      return null;
    } catch (e) {
      // Network error or backend not deployed yet — return null
      return null;
    }
  }
}
