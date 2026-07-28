import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/screens/models/doctor_model.dart';
import 'package:petcare/config/api_config.dart';


class ProfileService {

  static const String baseUrl =
      "${ApiConfig.serverBaseUrl}/api/profile";

  static Future<bool> updateDoctorProfile({
    required String fullName,
    required String phone,
    required String specialization,
    required String licenseNumber,
    required int experienceYears,
    required String availability,
    File? profileImage,
  }) async {
    try {
      var uri = Uri.parse(baseUrl);
      var request = http.MultipartRequest('PUT', uri);
      request.headers['Authorization'] = 'Bearer $authToken';

      request.fields['full_name'] = fullName;
      request.fields['phone'] = phone;
      request.fields['specialization'] = specialization;
      request.fields['license_number'] = licenseNumber;
      request.fields['experience_years'] = experienceYears.toString();
      request.fields['availability'] = availability;

      if (profileImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'profile_pic',
            profileImage.path,
          ),
        );
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      print("Update profile response: ${response.body}");
      return response.statusCode == 200;
    } catch (e) {
      print("Error updating profile: $e");
      return false;
    }
  }

  static Future<DoctorModel?>
  getDoctorProfile() async {

    final response = await http.get(

      Uri.parse(
        '$baseUrl/doctor',
      ),

      headers: {
        'Authorization':
        'Bearer $authToken',
      },
    );
    print(response.statusCode);
    print(response.body);

    if (response.statusCode == 200) {

      final data =
      jsonDecode(response.body);

      return DoctorModel.fromJson(data);
    }

    return null;
  }
}
