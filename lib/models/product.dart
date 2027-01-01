import 'dart:convert';

class Product {
  final String id;
  final String name;
  final String description;
  final String hsnSac;
  final String unit;
  final double defaultRate;
  final double defaultGstRate;
  final DateTime createdAt;

  const Product({
    required this.id,
    required this.name,
    this.description = '',
    this.hsnSac = '',
    this.unit = 'NOS',
    this.defaultRate = 0,
    this.defaultGstRate = 0,
    required this.createdAt,
  });

  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? hsnSac,
    String? unit,
    double? defaultRate,
    double? defaultGstRate,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      hsnSac: hsnSac ?? this.hsnSac,
      unit: unit ?? this.unit,
      defaultRate: defaultRate ?? this.defaultRate,
      defaultGstRate: defaultGstRate ?? this.defaultGstRate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'hsnSac': hsnSac,
        'unit': unit,
        'defaultRate': defaultRate,
        'defaultGstRate': defaultGstRate,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Product.fromMap(Map<String, dynamic> map) => Product(
        id: map['id'] as String? ?? '',
        name: map['name'] as String? ?? '',
        description: map['description'] as String? ?? '',
        hsnSac: map['hsnSac'] as String? ?? '',
        unit: map['unit'] as String? ?? 'NOS',
        defaultRate: (map['defaultRate'] as num?)?.toDouble() ?? 0,
        defaultGstRate: (map['defaultGstRate'] as num?)?.toDouble() ?? 0,
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );

  String toJson() => jsonEncode(toMap());

  factory Product.fromJson(String source) =>
      Product.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
