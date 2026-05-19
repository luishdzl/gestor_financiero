class Transaction {
  final int? id;
  final String type; // 'income' or 'expense'
  final double amount;
  final String currency;
  final String date;
  final String? description;
  final int categoryId;
  final int? userId;
  final String? categoryName;

  Transaction({
    this.id,
    required this.type,
    required this.amount,
    this.currency = 'USD',
    required this.date,
    this.description,
    required this.categoryId,
    this.userId,
    this.categoryName,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'type': type,
    'amount': amount,
    'currency': currency,
    'date': date,
    'description': description,
    'category_id': categoryId,
    'user_id': userId,
  };

  factory Transaction.fromMap(Map<String, dynamic> map) => Transaction(
    id: map['id'] as int?,
    type: map['type'] as String,
    amount: (map['amount'] as num).toDouble(),
    currency: map['currency'] as String? ?? 'USD',
    date: map['date'] as String,
    description: map['description'] as String?,
    categoryId: map['category_id'] as int,
    userId: map['user_id'] as int?,
    categoryName: map['category_name'] as String?,
  );

  Transaction copyWith({
    int? id,
    String? type,
    double? amount,
    String? currency,
    String? date,
    String? description,
    int? categoryId,
    int? userId,
    String? categoryName,
  }) =>
      Transaction(
        id: id ?? this.id,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        date: date ?? this.date,
        description: description ?? this.description,
        categoryId: categoryId ?? this.categoryId,
        userId: userId ?? this.userId,
        categoryName: categoryName ?? this.categoryName,
      );
}
