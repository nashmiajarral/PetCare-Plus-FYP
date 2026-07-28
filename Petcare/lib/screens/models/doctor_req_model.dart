class DoctorRequestModel {
  int? requestId;

  int? userId;

  String doctorName;

  String email;

  String phone;

  String specialization;

  String licenseNumber;

  int experienceYears;

  String description;

  String status;

  String? profilePic;

  String? degreePic;

  String? licensePic;

  DoctorRequestModel({
    this.requestId,
    this.userId,

    required this.doctorName,

    required this.email,

    required this.phone,

    required this.specialization,

    required this.licenseNumber,

    required this.experienceYears,

    required this.description,

    required this.status,

    this.profilePic,

    this.degreePic,

    this.licensePic,
  });

  // FROM JSON
  factory DoctorRequestModel.fromJson(
      Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;

    return DoctorRequestModel(
      requestId: json['id'],

      userId: json['user_id'],

      doctorName:
      user?['full_name'] ?? json['doctor_name'] ?? '',

      email:
      user?['email'] ?? json['email'] ?? '',

      phone:
      user?['phone'] ?? json['phone'] ?? '',

      specialization:
      json['specialization'] ?? '',

      licenseNumber:
      json['license_number'] ?? '',

      experienceYears:
      json['experience'] ?? 0,

      description:
      json['description'] ?? '',

      status:
      json['status'] ?? 'pending',

      profilePic:
      json['profile_pic'],

      degreePic:
      json['degree_pic'],

      licensePic:
      json['license_pic'],
    );
  }

  // TO JSON
  Map<String, dynamic> toJson() {
    return {
      'request_id': requestId,

      'user_id': userId,

      'doctor_name': doctorName,

      'email': email,

      'phone': phone,

      'specialization':
      specialization,

      'license_number':
      licenseNumber,

      'experience_years':
      experienceYears,

      'description':
      description,

      'status': status,

      'profile_pic':
      profilePic,

      'degree_pic':
      degreePic,

      'license_pic':
      licensePic,
    };
  }
}
