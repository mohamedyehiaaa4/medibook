class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.city,
    required this.phone,
  });
  final int id;
  final String name;
  final String city;
  final String phone;
  
// create and return an object
  factory Doctor.fromJson(Map<String, dynamic> json) => Doctor(
    id: json['id'] as int,
    name: json['name'] as String,
    city: json['address']['city'] as String,
    phone: json['phone'] as String,
  );
}
