import 'dart:convert';

class Customer {
  final String id;
  final String name;
  final String address;
  final String district;
  final String state;
  final String pinCode;
  final String phone;
  final String email;
  final String gstin;
  final String stateCode;
  final DateTime createdAt;

  const Customer({
    required this.id,
    required this.name,
    this.address = '',
    this.district = '',
    this.state = '',
    this.pinCode = '',
    this.phone = '',
    this.email = '',
    this.gstin = '',
    this.stateCode = '',
    required this.createdAt,
  });

  String get fullAddress {
    final parts = [
      address.trim(),
      district.trim(),
      if (state.trim().isNotEmpty && pinCode.trim().isNotEmpty)
        '${state.trim()} - ${pinCode.trim()}'
      else ...[
        state.trim(),
        pinCode.trim(),
      ],
    ].where((p) => p.isNotEmpty).toList();
    return parts.join(', ');
  }

  Customer copyWith({
    String? id,
    String? name,
    String? address,
    String? district,
    String? state,
    String? pinCode,
    String? phone,
    String? email,
    String? gstin,
    String? stateCode,
    DateTime? createdAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      district: district ?? this.district,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      gstin: gstin ?? this.gstin,
      stateCode: stateCode ?? this.stateCode,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'address': address,
        'district': district,
        'state': state,
        'pinCode': pinCode,
        'phone': phone,
        'email': email,
        'gstin': gstin,
        'stateCode': stateCode,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Customer.fromMap(Map<String, dynamic> map) => Customer(
        id: map['id'] as String? ?? '',
        name: map['name'] as String? ?? '',
        address: map['address'] as String? ?? '',
        district: map['district'] as String? ?? '',
        state: map['state'] as String? ?? '',
        pinCode: map['pinCode'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        email: map['email'] as String? ?? '',
        gstin: map['gstin'] as String? ?? '',
        stateCode: map['stateCode'] as String? ?? '',
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );

  String toJson() => jsonEncode(toMap());

  factory Customer.fromJson(String source) =>
      Customer.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
