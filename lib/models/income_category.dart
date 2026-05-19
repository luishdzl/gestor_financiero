class IncomeCategory {
  final int? id;
  final String name;
  final String? description;

  IncomeCategory({this.id, required this.name, this.description});

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
  };

  factory IncomeCategory.fromMap(Map<String, dynamic> map) => IncomeCategory(
    id: map['id'] as int?,
    name: map['name'] as String,
    description: map['description'] as String?,
  );

  IncomeCategory copyWith({int? id, String? name, String? description}) =>
      IncomeCategory(id: id ?? this.id, name: name ?? this.name, description: description ?? this.description);
}
