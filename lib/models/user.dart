class User {
  final int? id;
  final String name;
  final String defaultCurrency;

  User({this.id, required this.name, this.defaultCurrency = 'USD'});

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'default_currency': defaultCurrency,
  };

  factory User.fromMap(Map<String, dynamic> map) => User(
    id: map['id'] as int?,
    name: map['name'] as String,
    defaultCurrency: map['default_currency'] as String? ?? 'USD',
  );

  User copyWith({int? id, String? name, String? defaultCurrency}) => User(
    id: id ?? this.id,
    name: name ?? this.name,
    defaultCurrency: defaultCurrency ?? this.defaultCurrency,
  );
}
