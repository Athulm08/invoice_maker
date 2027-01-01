import 'dart:convert';

class InvoiceItem {
  final String id;
  final String? productId;
  final String name;
  final String description;
  final String hsnSac;
  final double quantity;
  final String unit;
  final double rate;

  const InvoiceItem({
    required this.id,
    this.productId,
    required this.name,
    this.description = '',
    this.hsnSac = '',
    this.quantity = 1,
    this.unit = 'NOS',
    this.rate = 0,
  });

  /// Line item total: Quantity × Rate rounded to 2 decimal places.
  double get amount => double.parse((quantity * rate).toStringAsFixed(2));

  String get displayTitle {
    if (name.trim().isNotEmpty && description.trim().isNotEmpty) {
      return '${name.trim()} — ${description.trim()}';
    }
    return name.trim().isNotEmpty ? name.trim() : description.trim();
  }

  InvoiceItem copyWith({
    String? id,
    String? productId,
    String? name,
    String? description,
    String? hsnSac,
    double? quantity,
    String? unit,
    double? rate,
  }) {
    return InvoiceItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      description: description ?? this.description,
      hsnSac: hsnSac ?? this.hsnSac,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      rate: rate ?? this.rate,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'productId': productId,
        'name': name,
        'description': description,
        'hsnSac': hsnSac,
        'quantity': quantity,
        'unit': unit,
        'rate': rate,
      };

  factory InvoiceItem.fromMap(Map<String, dynamic> map) => InvoiceItem(
        id: map['id'] as String? ?? '',
        productId: map['productId'] as String?,
        name: map['name'] as String? ?? '',
        description: map['description'] as String? ?? '',
        hsnSac: map['hsnSac'] as String? ?? '',
        quantity: (map['quantity'] as num?)?.toDouble() ?? 1,
        unit: map['unit'] as String? ?? 'NOS',
        rate: (map['rate'] as num?)?.toDouble() ?? 0,
      );

  String toJson() => jsonEncode(toMap());

  factory InvoiceItem.fromJson(String source) =>
      InvoiceItem.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
