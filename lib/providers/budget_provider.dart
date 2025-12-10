import 'package:flutter/foundation.dart';
import '../models/budget.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';
import '../providers/transaction_provider.dart';

class BudgetProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  List<Budget> _budgets = [];
  bool _isLoading = false;
  String? _error;
  final TransactionProvider transactionProvider;

  BudgetProvider(this.transactionProvider);

  List<Budget> get budgets => _budgets;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadBudgets({DateTime? month}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _budgets = await _db.getBudgets(month: month);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addBudget(Budget budget) async {
    try {
      await _db.createBudget(budget);
      await loadBudgets();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateBudget(Budget budget) async {
    try {
      await _db.updateBudget(budget);
      await loadBudgets();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteBudget(String id) async {
    try {
      await _db.deleteBudget(id);
      await loadBudgets();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Budget? getBudgetByCategory(String categoryId, {DateTime? month}) {
    try {
      final targetMonth = month ?? DateTime.now();
      return _budgets.firstWhere(
        (budget) =>
            budget.categoryId == categoryId &&
            budget.startDate.isBefore(targetMonth) &&
            budget.endDate.isAfter(targetMonth),
      );
    } catch (e) {
      return null;
    }
  }

  double getSpentForCategory(String categoryId, {DateTime? month}) {
    final targetMonth = month ?? DateTime.now();
    final start = DateTime(targetMonth.year, targetMonth.month, 1);
    final end = DateTime(targetMonth.year, targetMonth.month + 1, 0, 23, 59, 59);

    return transactionProvider.transactions
        .where((t) =>
            t.categoryId == categoryId &&
            t.type == TransactionType.expense &&
            t.date.isAfter(start.subtract(const Duration(days: 1))) &&
            t.date.isBefore(end.add(const Duration(days: 1))))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getBudgetProgress(String categoryId, {DateTime? month}) {
    final budget = getBudgetByCategory(categoryId, month: month);
    if (budget == null) return 0.0;
    final spent = getSpentForCategory(categoryId, month: month);
    return (spent / budget.limit).clamp(0.0, 1.0);
  }
}

