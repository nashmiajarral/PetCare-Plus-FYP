class Pet {
  int? petId;
  int? ownerId;

  String name;
  String type;
  String breed;

  int age;

  String gender;
  double weight;

  String? imageUrl;
  String? createdAt;
  String status;

  Pet({
    this.petId,
    this.ownerId,
    required this.name,
    required this.type,
    required this.breed,
    required this.age,
    required this.gender,
    required this.weight,
    this.imageUrl,
    this.createdAt,
    this.status = 'pending',
  });

  // FROM JSON
  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(
      petId: json['pet_id'],
      ownerId: json['owner_id'],

      name: json['pet_name'] ?? '',
      type: json['species'] ?? '',
      breed: json['breed'] ?? '',

      age: json['age'] ?? 0,

      gender: json['gender'] ?? '',
      weight: double.tryParse(
        json['weight'].toString(),
      ) ?? 0.0,

      imageUrl: json['image_url'],

      createdAt: json['created_at'],
      status: json['status'] ?? 'pending',
    );
  }

  // TO JSON
  Map<String, dynamic> toJson() {
    return {
      'pet_id': petId,
      'owner_id': ownerId,
      'pet_name': name,
      'species': type,
      'breed': breed,
      'age': age,
      'gender': gender,
      'weight': weight,
      'image_url': imageUrl,
      'created_at': createdAt,
      'status': status,
    };
  }
}
