import 'package:flutter/foundation.dart';
import '../models/recurring_transaction.dart';
import '../services/database_service.dart';

class RecurringTransactionProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  List<RecurringTransaction> _recurringTransactions = [];
  bool _isLoading = false;
  String? _error;

  List<RecurringTransaction> get recurringTransactions => _recurringTransactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadRecurringTransactions({bool? isActive}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _recurringTransactions = await _db.getRecurringTransactions(isActive: isActive);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addRecurringTransaction(RecurringTransaction recurring) async {
    try {
      await _db.createRecurringTransaction(recurring);
      await loadRecurringTransactions();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateRecurringTransaction(RecurringTransaction recurring) async {
    try {
      await _db.updateRecurringTransaction(recurring);
      await loadRecurringTransactions();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteRecurringTransaction(String id) async {
    try {
      await _db.deleteRecurringTransaction(id);
      await loadRecurringTransactions();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  RecurringTransaction? getRecurringTransactionById(String id) {
    try {
      return _recurringTransactions.firstWhere((rt) => rt.id == id);
    } catch (e) {
      return null;
    }
  }
}

