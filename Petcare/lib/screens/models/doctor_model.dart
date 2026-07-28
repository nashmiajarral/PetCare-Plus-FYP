class DoctorModel {
  int? doctorId;
  String? name;
  String? email;
  String? phone;

  String specialization;
  String licenseNumber;

  int experienceYears;

  String availability;

  String? profilePic;
  String? degreePic;
  String? licensePic;

  DoctorModel({
    this.doctorId,
    this.name = '',
    this.email = '',
    this.phone = '',
    required this.specialization,
    required this.licenseNumber,
    required this.experienceYears,
    required this.availability,
    this.profilePic,
    this.degreePic,
    this.licensePic,
  });

  // FROM JSON
  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      doctorId: json['doctor_id'],

      name:
      json['user']?['full_name'] ?? '',

      email:
      json['user']?['email'] ?? '',

      phone:
      json['user']?['phone'] ?? '',

      specialization: json['specialization'] ?? '',

      licenseNumber: json['license_number'] ?? '',

      experienceYears:
      json['experience_years'] ?? 0,

      availability:
      json['availability'] ?? '',

      profilePic: json['profile_pic'],

      degreePic: json['degree_pic'],

      licensePic: json['license_pic'],
    );
  }

  // TO JSON
  Map<String, dynamic> toJson() {
    return {
      'doctor_id': doctorId,
      'name': name,
      'email': email,
      'phone': phone,

      'specialization': specialization,

      'license_number': licenseNumber,

      'experience_years': experienceYears,

      'availability': availability,

      'profile_pic': profilePic,

      'degree_pic': degreePic,

      'license_pic': licensePic,
    };
  }
}
