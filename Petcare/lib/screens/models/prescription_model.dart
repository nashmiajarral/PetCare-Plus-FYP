class Prescription {
  int? prescriptionId;

  int? appointmentId;

  int? doctorId;

  int? petId;

  String doctorName;

  String issue;

  String details;

  String date;

  String? filePath;

  Prescription({
    this.prescriptionId,
    this.appointmentId,
    this.doctorId,
    this.petId,

    required this.doctorName,
    required this.issue,

    required this.details,

    required this.date,

    this.filePath,
  });

  // FROM JSON
  factory Prescription.fromJson(
      Map<String, dynamic> json) {
    return Prescription(
      prescriptionId:
      json['prescription_id'],

      appointmentId:
      json['appointment_id'],

      doctorId:
      json['doctor_id'],

      petId:
      json['pet_id'],

      doctorName:
      json['Appointment']?['doctor']?['full_name'] ?? '',

      issue:
      json['Appointment']?['issue'] ?? '',

      details:
      json['notes'] ?? '',

      date:
      json['created_at'] ?? '',

      filePath:
      json['file_path'],
    );
  }

  // TO JSON
  Map<String, dynamic> toJson() {
    return {
      'prescription_id':
      prescriptionId,

      'appointment_id':
      appointmentId,

      'doctor_id':
      doctorId,

      'pet_id':
      petId,

      'doctor_name':
      doctorName,

      'issue':
      issue,

      'notes':
      details,

      'created_at':
      date,

      'file_path':
      filePath,
    };
  }
}
