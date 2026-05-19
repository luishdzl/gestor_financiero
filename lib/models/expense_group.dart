class ExpenseGroup {
  final int? id;
  final String name;

  ExpenseGroup({this.id, required this.name});

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
  };

  factory ExpenseGroup.fromMap(Map<String, dynamic> map) => ExpenseGroup(
    id: map['id'] as int?,
    name: map['name'] as String,
  );

  ExpenseGroup copyWith({int? id, String? name}) =>
      ExpenseGroup(id: id ?? this.id, name: name ?? this.name);
}
