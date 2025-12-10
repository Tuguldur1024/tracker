import 'transaction.dart';

class RecurringTransaction {
  final String id;
  final String accountId;
  final TransactionType type;
  final double amount;
  final String categoryId;
  final RecurrenceType recurrenceType;
  final int recurrenceInterval;
  final DateTime startDate;
  final DateTime? endDate;
  final String? description;
  final String? paymentMethod;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  RecurringTransaction({
    required this.id,
    required this.accountId,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.recurrenceType,
    this.recurrenceInterval = 1,
    required this.startDate,
    this.endDate,
    this.description,
    this.paymentMethod,
    this.isActive = true,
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
      'recurrenceType': recurrenceType.toString().split('.').last,
      'recurrenceInterval': recurrenceInterval,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'description': description,
      'paymentMethod': paymentMethod,
      'isActive': isActive ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory RecurringTransaction.fromMap(Map<String, dynamic> map) {
    return RecurringTransaction(
      id: map['id'] as String,
      accountId: map['accountId'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => TransactionType.expense,
      ),
      amount: map['amount'] as double,
      categoryId: map['categoryId'] as String,
      recurrenceType: RecurrenceType.values.firstWhere(
        (e) => e.toString().split('.').last == map['recurrenceType'],
        orElse: () => RecurrenceType.monthly,
      ),
      recurrenceInterval: map['recurrenceInterval'] as int? ?? 1,
      startDate: DateTime.parse(map['startDate'] as String),
      endDate: map['endDate'] != null ? DateTime.parse(map['endDate'] as String) : null,
      description: map['description'] as String?,
      paymentMethod: map['paymentMethod'] as String?,
      isActive: (map['isActive'] as int? ?? 1) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  RecurringTransaction copyWith({
    String? id,
    String? accountId,
    TransactionType? type,
    double? amount,
    String? categoryId,
    RecurrenceType? recurrenceType,
    int? recurrenceInterval,
    DateTime? startDate,
    DateTime? endDate,
    String? description,
    String? paymentMethod,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RecurringTransaction(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      recurrenceInterval: recurrenceInterval ?? this.recurrenceInterval,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      description: description ?? this.description,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum RecurrenceType {
  daily,
  weekly,
  monthly,
  yearly,
}

