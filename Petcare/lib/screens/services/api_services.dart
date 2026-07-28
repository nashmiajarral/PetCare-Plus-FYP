import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/screens/models/user_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:petcare/screens/models/doctor_model.dart';
import 'package:petcare/config/api_config.dart';

class ApiService {

  static const String baseUrl =
      "${ApiConfig.serverBaseUrl}/api/auth";

  // 🔥 LOGIN
  static Future<Map<String, dynamic>> loginUser(
      String email,
      String password,
      ) async {

    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    var data = jsonDecode(response.body);

    authToken = data['token'];

    currentUser = UserModel.fromJson(
      data['user'],
    );

    return data;
  }

  // 🔥 REGISTER
  static Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {

    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'full_name': name,
        'email': email,
        'password': password,
        'phone': phone,
        "role": role.toLowerCase(),
      }),
    );

    return jsonDecode(response.body);
  }

  static Future<bool> submitDoctorApplication({
    required int userId,
    required String specialization,
    required String licenseNumber,
    required int experience,
    required String description,
    XFile? profilePic,
    XFile? degreePic,
    XFile? licensePic,
  }) async {

    var uri = Uri.parse(
        '$baseUrl/doctor-apply',
    );

    var request =
    http.MultipartRequest(
      'POST',
      uri,
    );
    request.headers['Authorization'] =
    'Bearer $authToken';

    request.fields['specialization'] =
        specialization;

    request.fields['license_number'] =
        licenseNumber;

    request.fields['experience'] =
        experience.toString();

    request.fields['description'] =
        description;
    request.fields['user_id'] =
        userId.toString();

    if (profilePic != null) {

      request.files.add(
        http.MultipartFile.fromBytes(
          'profile_pic',
          await profilePic.readAsBytes(),
          filename: profilePic.name,
        ),
      );

    }

    if (degreePic != null) {

      request.files.add(
        http.MultipartFile.fromBytes(
          'degree_pic',
          await degreePic.readAsBytes(),
          filename: degreePic.name,
        ),
      );

    }

    if (licensePic != null) {

      request.files.add(
        http.MultipartFile.fromBytes(
          'license_pic',
          await licensePic.readAsBytes(),
          filename: licensePic.name,
        ),
      );

    }

    var response =
    await request.send();
    print(response.statusCode);
    final responseBody = await response.stream.bytesToString();

    print(responseBody);

    return response.statusCode == 201;
  }

  static Future<List<dynamic>>
  getDoctorRequests() async {

    final response = await http.get(
      Uri.parse(
        '$baseUrl/doctor-requests',
      ),
    );

    return jsonDecode(response.body);
  }

  static Future<bool>
  approveDoctor(int id) async {

    final response = await http.put(
      Uri.parse(
        '$baseUrl/approve-doctor/$id',
      ),
    );

    return response.statusCode == 200;
  }

  static Future<bool>
  rejectDoctor(int id) async {

    final response = await http.delete(
      Uri.parse(
        '$baseUrl/reject-doctor/$id',
      ),
    );

    return response.statusCode == 200;
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    final response = await http.post(
      Uri.parse('$baseUrl/forgot-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/reset-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'otp': otp,
        'newPassword': newPassword,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getPendingPets() async {
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.serverBaseUrl}/api/admin/pets/pending'),
        headers: {
          'Authorization': 'Bearer $authToken',
        },
      );
      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
    } catch (e) {
      print('getPendingPets error: $e');
    }
    return [];
  }

  static Future<bool> updatePetStatus(int petId, String status) async {
    try {
      final res = await http.put(
        Uri.parse('${ApiConfig.serverBaseUrl}/api/admin/pets/$petId/status'),
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'status': status}),
      );
      return res.statusCode == 200;
    } catch (e) {
      print('updatePetStatus error: $e');
    }
    return false;
  }
}
