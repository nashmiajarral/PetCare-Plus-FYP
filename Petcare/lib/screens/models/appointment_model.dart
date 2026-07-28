import 'prescription_model.dart';

class Appointment {
  int? appointmentId;
  int? petId;
  String petName;
  String doctorName;

  String date;
  String time;

  String issue;
  String urgency;

  String status;

  String? imagePath;
  String? petImageUrl;

  Prescription? prescription;

  Appointment({
    this.appointmentId,
    this.petId,
    required this.petName,
    required this.doctorName,
    required this.date,
    required this.time,
    required this.issue,
    required this.urgency,
    required this.status,
    this.imagePath,
    this.petImageUrl,
    this.prescription,
  });

  // ✅ FIXED: handles both flat keys AND nested objects from the API
  factory Appointment.fromJson(Map<String, dynamic> json) {
    // Pet name — try nested Pet object first, then flat key
    String petName = '';
    String? petImageUrl;
    if (json['Pet'] != null) {
      petName = json['Pet']['pet_name'] ?? '';
      petImageUrl = json['Pet']['image_url'];
    } else if (json['pet'] != null) {
      petName = json['pet']['pet_name'] ?? '';
      petImageUrl = json['pet']['image_url'];
    } else if (json['pet_name'] != null) {
      petName = json['pet_name'];
    }

    // Doctor name — try nested doctor/client object first, then flat key
    String doctorName = '';
    if (json['doctor'] != null) {
      doctorName = json['doctor']['full_name'] ?? '';
    } else if (json['client'] != null) {
      // doctor appointments return the client as the "other party"
      doctorName = json['client']['full_name'] ?? '';
    } else if (json['doctor_name'] != null) {
      doctorName = json['doctor_name'];
    }

    return Appointment(
      appointmentId: json['appointment_id'],
      petId:         json['pet_id'],

      petName:    petName,
      doctorName: doctorName,

      date: json['appointment_date'] ?? '',
      time: json['appointment_time'] ?? '',

      issue:   json['issue']   ?? '',
      urgency: json['urgency'] ?? '',

      status: json['status'] ?? '',

      imagePath: json['image_path'],
      petImageUrl: petImageUrl,

      prescription: json['prescription'] != null
          ? Prescription.fromJson(json['prescription'])
          : (json['Prescription'] != null
              ? Prescription.fromJson(json['Prescription'])
              : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'appointment_id':   appointmentId,
      'pet_id':           petId,
      'appointment_date': date,
      'appointment_time': time,
      'issue':            issue,
      'urgency':          urgency,
      'status':           status,
      'image_path':       imagePath,
    };
  }
}
