class ExpenseCategory {
  final int? id;
  final String name;
  final int? groupId;

  ExpenseCategory({this.id, required this.name, this.groupId});

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'group_id': groupId,
  };

  factory ExpenseCategory.fromMap(Map<String, dynamic> map) => ExpenseCategory(
    id: map['id'] as int?,
    name: map['name'] as String,
    groupId: map['group_id'] as int?,
  );

  ExpenseCategory copyWith({int? id, String? name, int? groupId}) =>
      ExpenseCategory(id: id ?? this.id, name: name ?? this.name, groupId: groupId ?? this.groupId);
}
