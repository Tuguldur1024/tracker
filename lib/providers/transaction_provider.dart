import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';

class TransactionProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Filters
  String? _selectedAccountId;
  TransactionType? _selectedType;
  String? _selectedCategoryId;
  DateTime? _startDate;
  DateTime? _endDate;
  String? _searchQuery;

  String? get selectedAccountId => _selectedAccountId;
  TransactionType? get selectedType => _selectedType;
  String? get selectedCategoryId => _selectedCategoryId;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  String? get searchQuery => _searchQuery;

  Future<void> loadTransactions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final transactions = await _db.getTransactions(
        accountId: _selectedAccountId,
        type: _selectedType,
        categoryId: _selectedCategoryId,
        startDate: _startDate,
        endDate: _endDate,
        searchQuery: _searchQuery,
      );
      _transactions = transactions;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    try {
      await _db.createTransaction(transaction);
      await loadTransactions();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    try {
      await _db.updateTransaction(transaction);
      await loadTransactions();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      await _db.deleteTransaction(id);
      await loadTransactions();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  void setFilter({
    String? accountId,
    TransactionType? type,
    String? categoryId,
    DateTime? startDate,
    DateTime? endDate,
    String? searchQuery,
  }) {
    _selectedAccountId = accountId;
    _selectedType = type;
    _selectedCategoryId = categoryId;
    _startDate = startDate;
    _endDate = endDate;
    _searchQuery = searchQuery;
    loadTransactions();
  }

  void clearFilters() {
    _selectedAccountId = null;
    _selectedType = null;
    _selectedCategoryId = null;
    _startDate = null;
    _endDate = null;
    _searchQuery = null;
    loadTransactions();
  }

  double getTotalIncome({DateTime? startDate, DateTime? endDate}) {
    return _transactions
        .where((t) => t.type == TransactionType.income)
        .where((t) {
          if (startDate != null && t.date.isBefore(startDate)) return false;
          if (endDate != null && t.date.isAfter(endDate)) return false;
          return true;
        })
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getTotalExpense({DateTime? startDate, DateTime? endDate}) {
    return _transactions
        .where((t) => t.type == TransactionType.expense)
        .where((t) {
          if (startDate != null && t.date.isBefore(startDate)) return false;
          if (endDate != null && t.date.isAfter(endDate)) return false;
          return true;
        })
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  Map<String, double> getCategoryTotals(TransactionType type) {
    final result = <String, double>{};
    for (var transaction in _transactions.where((t) => t.type == type)) {
      result[transaction.categoryId] =
          (result[transaction.categoryId] ?? 0) + transaction.amount;
    }
    return result;
  }
}

