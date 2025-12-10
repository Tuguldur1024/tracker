import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction.dart' as models;
import '../models/account.dart';
import '../models/category.dart';
import '../models/budget.dart';
import '../models/recurring_transaction.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('personal_finance.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Migrate budgets table: rename 'limit' column to 'budgetLimit'
          await db.execute('DROP TABLE IF EXISTS budgets');
          await db.execute('''
            CREATE TABLE budgets (
              id TEXT PRIMARY KEY,
              categoryId TEXT NOT NULL,
              budgetLimit REAL NOT NULL,
              startDate TEXT NOT NULL,
              endDate TEXT NOT NULL,
              createdAt TEXT NOT NULL,
              updatedAt TEXT NOT NULL,
              FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE CASCADE
            )
          ''');
        }
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Accounts table
    await db.execute('''
      CREATE TABLE accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0,
        description TEXT,
        color TEXT NOT NULL DEFAULT '#2196F3',
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Categories table
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon TEXT NOT NULL,
        color TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // Transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        accountId TEXT NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        categoryId TEXT NOT NULL,
        date TEXT NOT NULL,
        description TEXT,
        paymentMethod TEXT,
        tags TEXT,
        note TEXT,
        receiptPath TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (accountId) REFERENCES accounts (id) ON DELETE CASCADE,
        FOREIGN KEY (categoryId) REFERENCES categories (id)
      )
    ''');

    // Budgets table
    await db.execute('''
      CREATE TABLE budgets (
        id TEXT PRIMARY KEY,
        categoryId TEXT NOT NULL,
        budgetLimit REAL NOT NULL,
        startDate TEXT NOT NULL,
        endDate TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');

    // Recurring transactions table
    await db.execute('''
      CREATE TABLE recurring_transactions (
        id TEXT PRIMARY KEY,
        accountId TEXT NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        categoryId TEXT NOT NULL,
        recurrenceType TEXT NOT NULL,
        recurrenceInterval INTEGER NOT NULL DEFAULT 1,
        startDate TEXT NOT NULL,
        endDate TEXT,
        description TEXT,
        paymentMethod TEXT,
        isActive INTEGER NOT NULL DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (accountId) REFERENCES accounts (id) ON DELETE CASCADE,
        FOREIGN KEY (categoryId) REFERENCES categories (id)
      )
    ''');

    // Create indexes
    await db.execute('CREATE INDEX idx_transactions_date ON transactions(date)');
    await db.execute('CREATE INDEX idx_transactions_account ON transactions(accountId)');
    await db.execute('CREATE INDEX idx_transactions_category ON transactions(categoryId)');
    await db.execute('CREATE INDEX idx_budgets_category ON budgets(categoryId)');

    // Insert default categories
    await _insertDefaultCategories(db);
  }

  Future<void> _insertDefaultCategories(Database db) async {
    final now = DateTime.now().toIso8601String();
    
    // Income categories
    final incomeCategories = [
      {'id': 'inc_salary', 'name': 'Salary', 'type': 'income', 'icon': 'work', 'color': '#4CAF50'},
      {'id': 'inc_freelance', 'name': 'Freelance', 'type': 'income', 'icon': 'laptop', 'color': '#4CAF50'},
      {'id': 'inc_gifts', 'name': 'Gifts', 'type': 'income', 'icon': 'card_giftcard', 'color': '#4CAF50'},
      {'id': 'inc_investment', 'name': 'Investment', 'type': 'income', 'icon': 'trending_up', 'color': '#4CAF50'},
      {'id': 'inc_other', 'name': 'Other Income', 'type': 'income', 'icon': 'attach_money', 'color': '#4CAF50'},
    ];

    // Expense categories
    final expenseCategories = [
      {'id': 'exp_food', 'name': 'Food', 'type': 'expense', 'icon': 'restaurant', 'color': '#FF9800'},
      {'id': 'exp_transport', 'name': 'Transport', 'type': 'expense', 'icon': 'directions_car', 'color': '#2196F3'},
      {'id': 'exp_entertainment', 'name': 'Entertainment', 'type': 'expense', 'icon': 'movie', 'color': '#9C27B0'},
      {'id': 'exp_utilities', 'name': 'Utilities', 'type': 'expense', 'icon': 'home', 'color': '#F44336'},
      {'id': 'exp_healthcare', 'name': 'Healthcare', 'type': 'expense', 'icon': 'local_hospital', 'color': '#E91E63'},
      {'id': 'exp_shopping', 'name': 'Shopping', 'type': 'expense', 'icon': 'shopping_bag', 'color': '#FF5722'},
      {'id': 'exp_education', 'name': 'Education', 'type': 'expense', 'icon': 'school', 'color': '#3F51B5'},
      {'id': 'exp_bills', 'name': 'Bills', 'type': 'expense', 'icon': 'receipt', 'color': '#607D8B'},
      {'id': 'exp_other', 'name': 'Other Expense', 'type': 'expense', 'icon': 'more_horiz', 'color': '#9E9E9E'},
    ];

    for (var cat in [...incomeCategories, ...expenseCategories]) {
      await db.insert('categories', {
        ...cat,
        'createdAt': now,
      });
    }
  }

  // Transaction CRUD
  Future<String> createTransaction(models.Transaction transaction) async {
    final db = await database;
    
    // Check if balance would go negative for expense transactions
    if (transaction.type == models.TransactionType.expense) {
      final account = await getAccount(transaction.accountId);
      if (account != null && account.balance < transaction.amount) {
        throw Exception('Insufficient balance. Account balance: ${account.balance}, Transaction amount: ${transaction.amount}');
      }
    }
    
    await db.insert('transactions', transaction.toMap());
    
    // Update account balance
    await _updateAccountBalance(transaction.accountId, transaction.type, transaction.amount);
    
    return transaction.id;
  }

  Future<List<models.Transaction>> getTransactions({
    String? accountId,
    models.TransactionType? type,
    String? categoryId,
    DateTime? startDate,
    DateTime? endDate,
    String? searchQuery,
  }) async {
    final db = await database;
    var query = 'SELECT * FROM transactions WHERE 1=1';
    final args = <dynamic>[];

    if (accountId != null) {
      query += ' AND accountId = ?';
      args.add(accountId);
    }
    if (type != null) {
      query += ' AND type = ?';
      args.add(type.toString().split('.').last);
    }
    if (categoryId != null) {
      query += ' AND categoryId = ?';
      args.add(categoryId);
    }
    if (startDate != null) {
      query += ' AND date >= ?';
      args.add(startDate.toIso8601String());
    }
    if (endDate != null) {
      query += ' AND date <= ?';
      args.add(endDate.toIso8601String());
    }
    if (searchQuery != null && searchQuery.isNotEmpty) {
      query += ' AND (description LIKE ? OR amount LIKE ?)';
      args.add('%$searchQuery%');
      args.add('%$searchQuery%');
    }

    query += ' ORDER BY date DESC, createdAt DESC';

    final maps = await db.rawQuery(query, args);
    return maps.map((map) => models.Transaction.fromMap(map)).toList();
  }

  Future<models.Transaction?> getTransaction(String id) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return models.Transaction.fromMap(maps.first);
  }

  Future<void> updateTransaction(models.Transaction transaction) async {
    final db = await database;
    final oldTransaction = await getTransaction(transaction.id);
    
    // Calculate what the balance would be after reverting old transaction
    double projectedBalance = 0.0;
    if (oldTransaction != null) {
      final oldAccount = await getAccount(oldTransaction.accountId);
      if (oldAccount != null) {
        // Revert old transaction
        projectedBalance = oldTransaction.type == models.TransactionType.income
            ? oldAccount.balance - oldTransaction.amount
            : oldAccount.balance + oldTransaction.amount;
      }
    } else {
      final account = await getAccount(transaction.accountId);
      if (account != null) {
        projectedBalance = account.balance;
      }
    }
    
    // Check if new transaction would make balance negative
    if (transaction.type == models.TransactionType.expense) {
      if (projectedBalance < transaction.amount) {
        throw Exception('Insufficient balance. Available balance: $projectedBalance, Transaction amount: ${transaction.amount}');
      }
    }
    
    if (oldTransaction != null) {
      // Revert old transaction's effect on account balance
      await _updateAccountBalance(
        oldTransaction.accountId,
        oldTransaction.type,
        -oldTransaction.amount,
      );
    }
    
    await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
    
    // Apply new transaction's effect on account balance
    await _updateAccountBalance(transaction.accountId, transaction.type, transaction.amount);
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    final transaction = await getTransaction(id);
    
    if (transaction != null) {
      // Revert transaction's effect on account balance
      await _updateAccountBalance(
        transaction.accountId,
        transaction.type,
        -transaction.amount,
      );
    }
    
    await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> _updateAccountBalance(String accountId, models.TransactionType type, double amount) async {
    final db = await database;
    final account = await getAccount(accountId);
    if (account == null) return;

    final newBalance = type == models.TransactionType.income
        ? account.balance + amount
        : account.balance - amount;

    // Ensure balance doesn't go negative
    final finalBalance = newBalance < 0 ? 0.0 : newBalance;

    await db.update(
      'accounts',
      {'balance': finalBalance, 'updatedAt': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [accountId],
    );
  }

  // Account CRUD
  Future<String> createAccount(Account account) async {
    try {
      final db = await database;
      await db.insert('accounts', account.toMap());
      return account.id;
    } catch (e) {
      throw Exception('Failed to create account: $e');
    }
  }

  Future<List<Account>> getAccounts() async {
    final db = await database;
    final maps = await db.query('accounts', orderBy: 'createdAt DESC');
    return maps.map((map) => Account.fromMap(map)).toList();
  }

  Future<Account?> getAccount(String id) async {
    final db = await database;
    final maps = await db.query(
      'accounts',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Account.fromMap(maps.first);
  }

  Future<void> updateAccount(Account account) async {
    final db = await database;
    await db.update(
      'accounts',
      account.toMap(),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  Future<void> deleteAccount(String id) async {
    final db = await database;
    await db.delete('accounts', where: 'id = ?', whereArgs: [id]);
  }

  // Category CRUD
  Future<String> createCategory(Category category) async {
    final db = await database;
    await db.insert('categories', category.toMap());
    return category.id;
  }

  Future<List<Category>> getCategories({CategoryType? type}) async {
    final db = await database;
    if (type != null) {
      final maps = await db.query(
        'categories',
        where: 'type = ?',
        whereArgs: [type.toString().split('.').last],
        orderBy: 'name ASC',
      );
      return maps.map((map) => Category.fromMap(map)).toList();
    }
    final maps = await db.query('categories', orderBy: 'name ASC');
    return maps.map((map) => Category.fromMap(map)).toList();
  }

  Future<Category?> getCategory(String id) async {
    final db = await database;
    final maps = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Category.fromMap(maps.first);
  }

  Future<void> updateCategory(Category category) async {
    final db = await database;
    await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<void> deleteCategory(String id) async {
    final db = await database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // Budget CRUD
  Future<String> createBudget(Budget budget) async {
    final db = await database;
    await db.insert('budgets', budget.toMap());
    return budget.id;
  }

  Future<List<Budget>> getBudgets({DateTime? month}) async {
    final db = await database;
    if (month != null) {
      final start = DateTime(month.year, month.month, 1);
      final end = DateTime(month.year, month.month + 1, 0, 23, 59, 59);
      final maps = await db.query(
        'budgets',
        where: 'startDate <= ? AND endDate >= ?',
        whereArgs: [end.toIso8601String(), start.toIso8601String()],
      );
      return maps.map((map) => Budget.fromMap(map)).toList();
    }
    final maps = await db.query('budgets', orderBy: 'createdAt DESC');
    return maps.map((map) => Budget.fromMap(map)).toList();
  }

  Future<Budget?> getBudget(String id) async {
    final db = await database;
    final maps = await db.query(
      'budgets',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Budget.fromMap(maps.first);
  }

  Future<void> updateBudget(Budget budget) async {
    final db = await database;
    await db.update(
      'budgets',
      budget.toMap(),
      where: 'id = ?',
      whereArgs: [budget.id],
    );
  }

  Future<void> deleteBudget(String id) async {
    final db = await database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  // Recurring Transaction CRUD
  Future<String> createRecurringTransaction(RecurringTransaction recurring) async {
    final db = await database;
    await db.insert('recurring_transactions', recurring.toMap());
    return recurring.id;
  }

  Future<List<RecurringTransaction>> getRecurringTransactions({bool? isActive}) async {
    final db = await database;
    if (isActive != null) {
      final maps = await db.query(
        'recurring_transactions',
        where: 'isActive = ?',
        whereArgs: [isActive ? 1 : 0],
        orderBy: 'createdAt DESC',
      );
      return maps.map((map) => RecurringTransaction.fromMap(map)).toList();
    }
    final maps = await db.query('recurring_transactions', orderBy: 'createdAt DESC');
    return maps.map((map) => RecurringTransaction.fromMap(map)).toList();
  }

  Future<RecurringTransaction?> getRecurringTransaction(String id) async {
    final db = await database;
    final maps = await db.query(
      'recurring_transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return RecurringTransaction.fromMap(maps.first);
  }

  Future<void> updateRecurringTransaction(RecurringTransaction recurring) async {
    final db = await database;
    await db.update(
      'recurring_transactions',
      recurring.toMap(),
      where: 'id = ?',
      whereArgs: [recurring.id],
    );
  }

  Future<void> deleteRecurringTransaction(String id) async {
    final db = await database;
    await db.delete('recurring_transactions', where: 'id = ?', whereArgs: [id]);
  }

  // Analytics queries
  Future<Map<String, double>> getCategoryTotals({
    models.TransactionType? type,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    var query = 'SELECT categoryId, SUM(amount) as total FROM transactions WHERE 1=1';
    final args = <dynamic>[];

    if (type != null) {
      query += ' AND type = ?';
      args.add(type.toString().split('.').last);
    }
    if (startDate != null) {
      query += ' AND date >= ?';
      args.add(startDate.toIso8601String());
    }
    if (endDate != null) {
      query += ' AND date <= ?';
      args.add(endDate.toIso8601String());
    }

    query += ' GROUP BY categoryId';

    final maps = await db.rawQuery(query, args);
    final result = <String, double>{};
    for (var map in maps) {
      result[map['categoryId'] as String] = (map['total'] as num).toDouble();
    }
    return result;
  }

  Future<double> getTotalBalance() async {
    final db = await database;
    final result = await db.rawQuery('SELECT SUM(balance) as total FROM accounts');
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

