import 'dart:convert';

class UserAccount {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;

  const UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.role = 'Owner',
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
  });

  UserAccount copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? role,
    String? passwordHash,
    String? salt,
    DateTime? createdAt,
  }) {
    return UserAccount(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      passwordHash: passwordHash ?? this.passwordHash,
      salt: salt ?? this.salt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'role': role,
        'passwordHash': passwordHash,
        'salt': salt,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserAccount.fromMap(Map<String, dynamic> map) => UserAccount(
        id: map['id'] as String? ?? '',
        fullName: map['fullName'] as String? ?? '',
        email: map['email'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        role: map['role'] as String? ?? 'Owner',
        passwordHash: map['passwordHash'] as String? ?? '',
        salt: map['salt'] as String? ?? '',
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );

  String toJson() => jsonEncode(toMap());

  factory UserAccount.fromJson(String source) =>
      UserAccount.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
