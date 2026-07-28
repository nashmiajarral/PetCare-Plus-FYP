import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:petcare/screens/models/user_model.dart';
import 'package:petcare/screens/models/appointment_model.dart';
import 'package:petcare/screens/models/product_model.dart';
import 'package:petcare/screens/models/doctor_model.dart';
import 'package:petcare/config/api_config.dart';

class AdminService {

  static const String baseUrl =
      "${ApiConfig.serverBaseUrl}/api/admin";

  static Future<Map<String, dynamic>?>
  getDashboardStats(
      String token,
      ) async {

    try {

      final response = await http.get(

        Uri.parse(
          '$baseUrl/dashboard-stats',
        ),

        headers: {

          'Content-Type':
          'application/json',

          'Authorization':
          'Bearer $token',
        },
      );

      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {

        return jsonDecode(response.body);

      } else {

        return null;
      }

    } catch (e) {

      print(e);

      return null;
    }
  }

  static Future<List<UserModel>>
  getAllUsers(
      String token,
      ) async {

    try {

      final response = await http.get(

        Uri.parse(
          '$baseUrl/users',
        ),

        headers: {

          'Content-Type':
          'application/json',

          'Authorization':
          'Bearer $token',
        },
      );

      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {

        final List data =
        jsonDecode(response.body);

        return data
            .map(
              (user) =>
              UserModel.fromJson(user),
        )
            .toList();

      } else {

        return [];
      }

    } catch (e) {

      print(e);

      return [];
    }
  }

  static Future<bool> deleteUser(
      int userId,
      String token,
      ) async {

    try {

      final response =
      await http.delete(

        Uri.parse(
          '$baseUrl/users/$userId',
        ),

        headers: {

          'Content-Type':
          'application/json',

          'Authorization':
          'Bearer $token',
        },
      );

      print(response.statusCode);
      print(response.body);

      return response.statusCode == 200;

    } catch (e) {

      print(e);

      return false;
    }
  }

  static Future<bool> updateUser({
    required int userId,
    required String name,
    required String email,
    required String phone,
    required String token,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'full_name': name,
          'email': email,
          'phone': phone,
        }),
      );
      print(response.statusCode);
      print(response.body);
      return response.statusCode == 200;
    } catch (e) {
      print(e);
      return false;
    }
  }

  static Future<List<Appointment>>
  getAllAppointments(
      String token,
      ) async {

    try {

      final response = await http.get(

        Uri.parse(
          '$baseUrl/appointments',
        ),

        headers: {

          'Content-Type':
          'application/json',

          'Authorization':
          'Bearer $token',
        },
      );

      print(response.statusCode);

      if (response.statusCode == 200) {

        final List data =
        jsonDecode(response.body);

        return data
            .map(
              (appt) =>
              Appointment.fromJson(appt),
        )
            .toList();

      } else {

        return [];
      }

    } catch (e) {

      print(e);

      return [];
    }
  }

  static Future<bool>
  deleteAppointment(
      int appointmentId,
      String token,
      ) async {

    try {

      final response =
      await http.delete(

        Uri.parse(
          '$baseUrl/appointments/$appointmentId',
        ),

        headers: {

          'Content-Type':
          'application/json',

          'Authorization':
          'Bearer $token',
        },
      );

      print(response.statusCode);
      print(response.body);

      return response.statusCode == 200;

    } catch (e) {

      print(e);

      return false;
    }
  }

  static Future<List<ProductModel>>
  getAllProducts(
      String token,
      ) async {

    try {

      final response = await http.get(

        Uri.parse(
          '$baseUrl/products',
        ),

        headers: {

          'Content-Type':
          'application/json',

          'Authorization':
          'Bearer $token',
        },
      );

      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {

        final List data =
        jsonDecode(response.body);

        return data
            .map(
              (product) =>
              ProductModel.fromJson(
                  product),
        )
            .toList();

      } else {

        return [];
      }

    } catch (e) {

      print(e);

      return [];
    }
  }

  static Future<bool>
  addProduct(

      ProductModel product,

      Uint8List imageBytes,

      String imageName,

      String token,

      ) async {

    try {

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/products'),
      );

      request.headers[
      'Authorization'
      ] = 'Bearer $token';

      request.fields['product_name']
      = product.name;

      request.fields['category_id']
      = product.categoryId.toString();

      request.fields['price']
      = product.price.toString();

      request.fields['stock']
      = product.stock.toString();

      request.fields['description']
      = product.description;


      request.files.add(

        http.MultipartFile.fromBytes(

          'image',

          imageBytes,

          filename: imageName,
        ),
      );

      var response =
      await request.send();

      print(response.statusCode);

      print(
        await response.stream.bytesToString(),
      );


      print(response.statusCode);

      return response.statusCode
          == 201;

    } catch (e) {

      print(e);

      return false;
    }
  }

  static Future<bool> updateProduct(
      ProductModel product,
      Uint8List? imageBytes,
      String? imageName,
      String token,
      ) async {

    try {

      var request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/products/${product.id}'),
      );

      request.headers['Authorization'] =
      'Bearer $token';

      request.fields['product_name'] =
          product.name;

      request.fields['category_id'] =
          product.categoryId.toString();

      request.fields['price'] =
          product.price.toString();

      request.fields['stock'] =
          product.stock.toString();

      request.fields['description'] =
          product.description;

      // 🔥 IMAGE
      if (imageBytes != null &&
          imageName != null) {

        request.files.add(

          http.MultipartFile.fromBytes(

            'image',

            imageBytes,

            filename: imageName,
          ),
        );
      }

      final response =
      await request.send();

      print(response.statusCode);

      return response.statusCode == 200;

    } catch (e) {

      print(e);

      return false;
    }
  }

  static Future<bool>
  deleteProduct(
      int productId,
      String token,
      ) async {

    try {

      final response =
      await http.delete(

        Uri.parse(
          '$baseUrl/products/$productId',
        ),

        headers: {

          'Content-Type':
          'application/json',

          'Authorization':
          'Bearer $token',
        },
      );

      return response.statusCode == 200;

    } catch (e) {

      print(e);

      return false;
    }
  }

  static Future<List<DoctorModel>> getAllDoctors(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/doctors'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((d) => DoctorModel.fromJson(d)).toList();
      }
      return [];
    } catch (e) {
      print(e);
      return [];
    }
  }

  static Future<bool> updateDoctor({
    required int doctorId,
    required String name,
    required String email,
    required String phone,
    required String specialization,
    required String licenseNumber,
    required int experienceYears,
    required String availability,
    required String token,
    File? profilePic,
    File? degreePic,
    File? licensePic,
  }) async {
    try {
      var uri = Uri.parse('$baseUrl/doctors/$doctorId');
      var request = http.MultipartRequest('PUT', uri);
      request.headers['Authorization'] = 'Bearer $token';

      request.fields['name'] = name;
      request.fields['email'] = email;
      request.fields['phone'] = phone;
      request.fields['specialization'] = specialization;
      request.fields['license_number'] = licenseNumber;
      request.fields['experience_years'] = experienceYears.toString();
      request.fields['availability'] = availability;

      if (profilePic != null) {
        request.files.add(
          await http.MultipartFile.fromPath('profile_pic', profilePic.path),
        );
      }
      if (degreePic != null) {
        request.files.add(
          await http.MultipartFile.fromPath('degree_pic', degreePic.path),
        );
      }
      if (licensePic != null) {
        request.files.add(
          await http.MultipartFile.fromPath('license_pic', licensePic.path),
        );
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      print('updateDoctor response: ${response.statusCode} ${response.body}');
      return response.statusCode == 200;
    } catch (e) {
      print(e);
      return false;
    }
  }

}
