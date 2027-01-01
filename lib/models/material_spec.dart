import 'dart:convert';

class MaterialSpec {
  final String id;
  final String specification;
  final String details;

  const MaterialSpec({
    required this.id,
    required this.specification,
    required this.details,
  });

  MaterialSpec copyWith({
    String? id,
    String? specification,
    String? details,
  }) {
    return MaterialSpec(
      id: id ?? this.id,
      specification: specification ?? this.specification,
      details: details ?? this.details,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'specification': specification,
        'details': details,
      };

  factory MaterialSpec.fromMap(Map<String, dynamic> map) => MaterialSpec(
        id: map['id'] as String? ?? '',
        specification: map['specification'] as String? ?? '',
        details: map['details'] as String? ?? '',
      );

  String toJson() => jsonEncode(toMap());

  factory MaterialSpec.fromJson(String source) =>
      MaterialSpec.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
