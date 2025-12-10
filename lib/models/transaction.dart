class Transaction {
  final String id;
  final String accountId;
  final TransactionType type;
  final double amount;
  final String categoryId;
  final DateTime date;
  final String? description;
  final String? paymentMethod;
  final List<String> tags;
  final String? note;
  final String? receiptPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  Transaction({
    required this.id,
    required this.accountId,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.date,
    this.description,
    this.paymentMethod,
    this.tags = const [],
    this.note,
    this.receiptPath,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'accountId': accountId,
      'type': type.toString().split('.').last,
      'amount': amount,
      'categoryId': categoryId,
      'date': date.toIso8601String(),
      'description': description,
      'paymentMethod': paymentMethod,
      'tags': tags.join(','),
      'note': note,
      'receiptPath': receiptPath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as String,
      accountId: map['accountId'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => TransactionType.expense,
      ),
      amount: map['amount'] as double,
      categoryId: map['categoryId'] as String,
      date: DateTime.parse(map['date'] as String),
      description: map['description'] as String?,
      paymentMethod: map['paymentMethod'] as String?,
      tags: (map['tags'] as String?)?.split(',').where((t) => t.isNotEmpty).toList() ?? [],
      note: map['note'] as String?,
      receiptPath: map['receiptPath'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  Transaction copyWith({
    String? id,
    String? accountId,
    TransactionType? type,
    double? amount,
    String? categoryId,
    DateTime? date,
    String? description,
    String? paymentMethod,
    List<String>? tags,
    String? note,
    String? receiptPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      description: description ?? this.description,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      tags: tags ?? this.tags,
      note: note ?? this.note,
      receiptPath: receiptPath ?? this.receiptPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum TransactionType {
  income,
  expense,
}

