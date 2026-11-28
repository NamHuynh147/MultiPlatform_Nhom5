class User {
  final String id;
  final String fullName;
  final String email;
  final String passwordHash;
  final String role;
  final String? createdAt;

  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.passwordHash,
    this.role = 'student',
    this.createdAt,
    required int roleId,
  });

  factory User.fromMap(Map<String, dynamic> map) => User(
    id: map['id'] as String,
    fullName: map['full_name'] as String,
    email: map['email'] as String,
    passwordHash: map['password_hash'] as String,
    role: map['role'] as String? ?? 'student',
    createdAt: map['created_at'] as String?,
    roleId: 1,
  );

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'full_name': fullName,
    'email': email,
    'password_hash': passwordHash,
    'role': role,
    if (createdAt != null) 'created_at': createdAt,
  };
}
