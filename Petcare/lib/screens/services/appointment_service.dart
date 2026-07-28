import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:petcare/screens/models/appointment_model.dart';
import 'package:petcare/screens/data/current_user.dart';
import 'package:petcare/screens/models/prescription_model.dart';
import 'package:petcare/config/api_config.dart';

class AppointmentService {
  static String? serverTime;

  static const String baseUrl =
      "${ApiConfig.serverBaseUrl}/api/appointments";

  // =========================
  // GET BOOKED SLOTS
  // =========================
  static Future<List<String>> getBookedSlots({
    required int doctorId,
    required String date,
  }) async {
    try {
      final uri = Uri.parse(
        '$baseUrl/booked-slots?doctor_id=$doctorId&date=$date',
      );
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        serverTime = data['serverTime'];
        final List slots = data['bookedSlots'] ?? [];
        return slots.map((s) => s.toString()).toList();
      }
    } catch (e) {
      print('getBookedSlots error: $e');
    }
    return [];
  }

  // =========================
  // GET DOCTORS
  // =========================
  static Future<List<dynamic>> getDoctors() async {

    final response = await http.get(
      Uri.parse('$baseUrl/doctors'),

      headers: {
        'Authorization': 'Bearer $authToken',
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return [];
  }

  // =========================
  // BOOK APPOINTMENT
  // =========================
  static Future<bool> bookAppointment({
    required int doctorId,
    required int petId,
    required String date,
    required String time,
    required String issue,
    required String urgency,
    List<List<int>>? imagesBytes,
    List<String>? imageNames,
  }) async {
    try {
      final uri = Uri.parse(baseUrl);
      final request = http.MultipartRequest('POST', uri);

      // Auth header
      request.headers['Authorization'] = 'Bearer $authToken';

      // Text fields
      request.fields['doctor_id']         = doctorId.toString();
      request.fields['pet_id']            = petId.toString();
      request.fields['appointment_date']  = date;
      request.fields['appointment_time']  = time;
      request.fields['issue']             = issue;
      request.fields['urgency']           = urgency;

      // Attach multiple image files
      if (imagesBytes != null && imageNames != null) {
        for (int i = 0; i < imagesBytes.length; i++) {
          request.files.add(http.MultipartFile.fromBytes(
            'pet_images',
            imagesBytes[i],
            filename: imageNames[i],
          ));
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('bookAppointment: \${response.statusCode} \${response.body}');
      return response.statusCode == 201;
    } catch (e) {
      print(e);
      return false;
    }
  }

  // =========================
  // CLIENT APPOINTMENTS
  // =========================
  static Future<List<Appointment>>
  getClientAppointments() async {

    final response = await http.get(
      Uri.parse('$baseUrl/client'),

      headers: {
        'Authorization': 'Bearer $authToken',
      },
    );

    print(response.body);

    if (response.statusCode == 200) {

      List data = jsonDecode(response.body);

      return data.map((e) => Appointment.fromJson(e)).toList();
    }

    return [];
  }

  // =========================
  // DOCTOR APPOINTMENTS
  // =========================
  static Future<List<Appointment>>
  getDoctorAppointments() async {

    final response = await http.get(
      Uri.parse('$baseUrl/doctor'),

      headers: {
        'Authorization': 'Bearer $authToken',
      },
    );

    print(response.body);

    if (response.statusCode == 200) {

      List data = jsonDecode(response.body);

      return data.map((e) => Appointment.fromJson(e)).toList();
    }

    return [];
  }

  // =========================
  // UPDATE STATUS
  // =========================
  static Future<bool>
  updateAppointmentStatus({

    required int appointmentId,
    required String status,
  }) async {

    final response = await http.put(
      Uri.parse(
        '$baseUrl/$appointmentId/status',
      ),

      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },

      body: jsonEncode({
        'status': status,
      }),
    );

    print(response.body);

    return response.statusCode == 200;
  }

  static Future<bool>
  deleteAppointment(
      int appointmentId,
      ) async {

    final response =
    await http.delete(

      Uri.parse(
        '$baseUrl/$appointmentId',
      ),

      headers: {
        'Authorization':
        'Bearer $authToken',
      },
    );

    print(response.body);

    return response.statusCode == 200;
  }
  // =========================
// UPLOAD PRESCRIPTION
// =========================
  static Future<bool>
  uploadPrescription({

    required int appointmentId,

    required String notes,

  }) async {

    final response = await http.post(

      Uri.parse(
        '$baseUrl/$appointmentId/prescriptions',
      ),

      headers: {

        'Content-Type':
        'application/json',

        'Authorization':
        'Bearer $authToken',
      },

      body: jsonEncode({

        'notes': notes,
      }),
    );

    print(response.body);

    return response.statusCode == 201;
  }

// =========================
// GET PRESCRIPTION
// =========================
  static Future<Prescription?>
  getPrescription(
      int appointmentId,
      ) async {

    final response = await http.get(

      Uri.parse(
        '$baseUrl/$appointmentId/prescriptions',
      ),

      headers: {

        'Authorization':
        'Bearer $authToken',
      },
    );

    print(response.body);

    if (response.statusCode == 200) {

      return Prescription.fromJson(
        jsonDecode(response.body),
      );
    }

    return null;
  }

  static Future<List<Prescription>>
  getPetMedicalHistory(
      int petId,
      ) async {

    final response = await http.get(

      Uri.parse(
        '$baseUrl/pet/$petId/history',
      ),

      headers: {

        'Authorization':
        'Bearer $authToken',
      },
    );

    print(response.body);

    if (response.statusCode == 200) {

      final List data =
      jsonDecode(response.body);

      return data.map((json) {

        return Prescription.fromJson(json);

      }).toList();
    }

    return [];
  }

  static Future<List<Prescription>> getAllPrescriptions() async {
    final response = await http.get(
      Uri.parse('$baseUrl/prescriptions/all'),
      headers: {
        'Authorization': 'Bearer $authToken',
      },
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => Prescription.fromJson(json)).toList();
    }
    return [];
  }
}
