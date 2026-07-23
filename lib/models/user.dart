class User {
  final int id;
  final String email;
  final String businessName;
  final String phone;

  User({
    required this.id,
    required this.email,
    required this.businessName,
    required this.phone,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      businessName: json['business_name'] ?? '',
      phone: json['phone'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'business_name': businessName,
        'phone': phone,
      };
}
