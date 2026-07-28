import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:petcare/config/api_config.dart';

class AIService {
  static const String aiUrl = ApiConfig.aiBaseUrl;

  // ── /chat → customer support / navigation
  static Future<String> chat(String message) async {
    final response = await http.post(
      Uri.parse('$aiUrl/chat'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'message': message}),
    );
    final data = jsonDecode(response.body);
    return data['reply'];
  }

  // ── /predict-symptom → vet AI diagnosis
  static Future<Map<String, dynamic>> predictSymptom(String symptoms) async {
    final response = await http.post(
      Uri.parse('$aiUrl/predict-symptom'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'symptoms': symptoms}),
    );
    return jsonDecode(response.body);
  }
}
