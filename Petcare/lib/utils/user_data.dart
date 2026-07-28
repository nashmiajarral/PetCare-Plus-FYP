
// ================= USER STORAGE =================

// 🔹 Fake database (temporary)
List<Map<String, dynamic>> fakeUsers = [

  // 👨‍⚕️ DOCTOR (for testing)
  {
    "name": "Dr Ahmed",
    "email": "ahmed@gmail.com",
    "phone": "03001234567",
    "role": "Doctor",
    "password": "123456",
  },

  // 👤 CLIENT (for testing)
  {
    "name": "Ali Khan",
    "email": "client@gmail.com",
    "phone": "03111234567",
    "role": "Client",
    "password": "123456",
  },

  // 🛠 ADMIN (for future)
  {
    "name": "Admin",
    "email": "admin@gmail.com",
    "phone": "0000000000",
    "role": "Admin",
    "password": "admin123",
  },
];

// 🔹 Currently logged-in user
Map<String, dynamic> currentUser = {};


// ================= AP

// ===============================
// PET MODEL (Frontend Only)
// ===============================
class Pet {
  String name;
  String type;
  String breed;
  int age;
  String? imageUrl; // 👈 added

  Pet({
    required this.name,
    required this.type,
    required this.breed,
    required this.age,
    this.imageUrl,
  });
}

// ===============================
// LOCAL PET STORAGE (In-Memory)
// ===============================
List<Pet> petList = [];

class Prescription {
  String details;
  String date;

  Prescription({
    required this.details,
    required this.date,
  });
}

class Appointment {
  String petName;
  String doctorName;
  String date;
  String time;

  String issue;
  String urgency;
  String status;
  String? imagePath;

  // ✅ ADD THIS
  Prescription? prescription;

  Appointment({
    required this.petName,
    required this.doctorName,
    required this.date,
    required this.time,
    required this.issue,
    required this.urgency,
    required this.status,
    this.imagePath,
    this.prescription, // optional
  });
}

// Dummy doctors
List<String> doctorList = [
  "Dr. Ahmed",
  "Dr. Sarah",
  "Dr. Ali",
];

// Dummy appointments list (LOCAL STORAGE)
List<Appointment> appointmentList = [];

