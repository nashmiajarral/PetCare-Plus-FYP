import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:petcare/screens/models/pet_model.dart';
import 'package:petcare/screens/models/pet_medical_record_model.dart';
import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/config/api_config.dart';

class PetService {

  static const String baseUrl =
      "${ApiConfig.serverBaseUrl}/api/pets";

  // =========================
  // ADD PET
  // =========================
  static Future<bool> addPet({
    required String name,
    required String type,
    required String breed,
    required int age,
    required String gender,
    required double weight,
    XFile? imageFile,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(baseUrl),
      );

      request.headers['Authorization'] = 'Bearer $authToken';

      request.fields['pet_name'] = name;
      request.fields['species'] = type;
      request.fields['breed'] = breed;
      request.fields['age'] = age.toString();
      request.fields['gender'] = gender;
      request.fields['weight'] = weight.toString();

      if (imageFile != null) {
        final bytes = await imageFile.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'pet_image',
            bytes,
            filename: imageFile.name,
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('addPet: ${response.statusCode} ${response.body}');
      return response.statusCode == 201;
    } catch (e) {
      print(e);
      return false;
    }
  }

  // =========================
  // GET MY PETS
  // =========================
  static Future<List<Pet>> getMyPets() async {

    final response = await http.get(
      Uri.parse(baseUrl),

      headers: {
        'Authorization':
        'Bearer ${authToken}',
      },
    );
    print(response.statusCode);
    print(response.body);

    if (response.statusCode == 200) {

      List data = jsonDecode(response.body);

      return data
          .map((e) => Pet.fromJson(e))
          .toList();
    }

    return [];
  }

  // =========================
  // UPDATE PET
  // =========================
  static Future<bool> updatePet({

    required int petId,
    required String name,
    required String type,
    required String breed,
    required int age,
    required String gender,
    required double weight,

    XFile? imageFile,

  }) async {

    try {

      var request = http.MultipartRequest(

        'PUT',

        Uri.parse('$baseUrl/$petId'),
      );

      request.headers['Authorization'] =
      'Bearer $authToken';

      request.fields['pet_name'] = name;

      request.fields['species'] = type;

      request.fields['breed'] = breed;

      request.fields['age'] =
          age.toString();

      request.fields['gender'] =
          gender;

      request.fields['weight'] =
          weight.toString();

      if (imageFile != null) {


        final bytes =
        await imageFile.readAsBytes();

        request.files.add(

          http.MultipartFile.fromBytes(

            'pet_image',

            bytes,

            filename: imageFile.name,
          ),
        );

      }

      var response =
      await request.send();

      print(response.statusCode);

      return response.statusCode == 200;

    } catch (e) {

      print(e);

      return false;
    }
  }

  // =========================
  // DELETE PET
  // =========================
  static Future<bool> deletePet(int petId) async {

    final response = await http.delete(
      Uri.parse('$baseUrl/$petId'),

      headers: {
        'Authorization':
        'Bearer ${authToken}',
      },
    );

    return response.statusCode == 200;
  }

  static Future<List<PetMedicalRecordModel>> getMedicalRecords(int petId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$petId/medical-records'),
        headers: {
          'Authorization': 'Bearer $authToken',
        },
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => PetMedicalRecordModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('getMedicalRecords error: $e');
    }
    return [];
  }

  static Future<bool> addMedicalRecord({
    required int petId,
    required String diagnosis,
    required String treatment,
    required String vaccinationDetails,
    required String recordDate,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$petId/medical-records'),
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'diagnosis': diagnosis,
          'treatment': treatment,
          'vaccination_details': vaccinationDetails,
          'record_date': recordDate,
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('addMedicalRecord error: $e');
      return false;
    }
  }
}
