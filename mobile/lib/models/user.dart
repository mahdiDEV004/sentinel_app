class User {
  final int id;
  final String name;
  final String email;
  final String? role;
  final String? department;
  final String status; // ACTIVE, BLOCKED

  User({
    required this.id,
    required this.name,
    required this.email,
    this.role,
    this.department,
    required this.status,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] ?? 0,
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        role: json['role'],
        department: json['department'],
        status: json['status'] ?? 'ACTIVE',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'department': department,
        'status': status,
      };

  @override
  String toString() => 'User(id: $id, name: $name, email: $email, status: $status)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
