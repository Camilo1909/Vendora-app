class Client {
  final int id;
  final String name;
  final String phone;
  final String email;
  final String notes;
  final double balance;

  Client({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.notes,
    required this.balance,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'] ?? '',
      notes: json['notes'] ?? '',
      balance: double.parse(json['balance'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'email': email,
        'notes': notes,
      };
}
