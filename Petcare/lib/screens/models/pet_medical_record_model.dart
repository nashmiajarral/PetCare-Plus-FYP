class PetMedicalRecordModel {
  final int? recordId;
  final int petId;
  final String diagnosis;
  final String treatment;
  final String vaccinationDetails;
  final String recordDate;

  PetMedicalRecordModel({
    this.recordId,
    required this.petId,
    required this.diagnosis,
    required this.treatment,
    required this.vaccinationDetails,
    required this.recordDate,
  });

  factory PetMedicalRecordModel.fromJson(Map<String, dynamic> json) {
    return PetMedicalRecordModel(
      recordId: json['record_id'],
      petId: json['pet_id'] ?? 0,
      diagnosis: json['diagnosis'] ?? '',
      treatment: json['treatment'] ?? '',
      vaccinationDetails: json['vaccination_details'] ?? '',
      recordDate: json['record_date'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'record_id': recordId,
      'pet_id': petId,
      'diagnosis': diagnosis,
      'treatment': treatment,
      'vaccination_details': vaccinationDetails,
      'record_date': recordDate,
    };
  }
}
