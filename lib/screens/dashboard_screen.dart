import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/account_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import '../models/transaction.dart';
import '../utils/currency_formatter.dart';
import '../utils/app_localizations.dart';
import 'add_edit_account_screen.dart';
import 'add_edit_transaction_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DateTime _selectedMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().loadTransactions();
      context.read<AccountProvider>().loadAccounts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppLocalizations.dashboard),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedMonth,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                initialDatePickerMode: DatePickerMode.year,
              );
              if (picked != null) {
                setState(() {
                  _selectedMonth = picked;
                });
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<TransactionProvider>().loadTransactions();
          await context.read<AccountProvider>().loadAccounts();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBalanceCard(),
              const SizedBox(height: 16),
              _buildMonthSelector(),
              const SizedBox(height: 16),
              _buildIncomeExpenseCard(),
              const SizedBox(height: 16),
              _buildAccountsList(),
              const SizedBox(height: 16),
              _buildRecentTransactions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Consumer<AccountProvider>(
      builder: (context, accountProvider, _) {
        final totalBalance = accountProvider.totalBalance;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.totalBalance,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  CurrencyFormatter.format(totalBalance),
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: totalBalance >= 0
                            ? Colors.green
                            : Colors.red,
                      ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMonthSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () {
            setState(() {
              _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
            });
          },
        ),
        Text(
          DateFormat('MMMM yyyy').format(_selectedMonth),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: _selectedMonth.month < DateTime.now().month ||
                  _selectedMonth.year < DateTime.now().year
              ? () {
                  setState(() {
                    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
                  });
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildIncomeExpenseCard() {
    final startDate = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final endDate = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0, 23, 59, 59);

    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, _) {
        final income = transactionProvider.getTotalIncome(
          startDate: startDate,
          endDate: endDate,
        );
        final expense = transactionProvider.getTotalExpense(
          startDate: startDate,
          endDate: endDate,
        );
        final net = income - expense;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    AppLocalizations.income,
                    income,
                    Colors.green,
                    Icons.trending_up,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatItem(
                    AppLocalizations.expense,
                    expense,
                    Colors.red,
                    Icons.trending_down,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatItem(
                    AppLocalizations.net,
                    net,
                    net >= 0 ? Colors.green : Colors.red,
                    Icons.account_balance,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, double amount, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(
          CurrencyFormatter.format(amount),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
      ],
    );
  }

  Widget _buildAccountsList() {
    return Consumer<AccountProvider>(
      builder: (context, accountProvider, _) {
        if (accountProvider.accounts.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.noAccountsYet,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddEditAccountScreen(),
                          ),
                        );
                        if (result == true) {
                          accountProvider.loadAccounts();
                        }
                      },
                      child: const Text(AppLocalizations.addAccount),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.accounts,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    TextButton(
                      onPressed: () {
                        // This will be handled by parent navigation
                      },
                      child: const Text(AppLocalizations.viewAll),
                    ),
                  ],
                ),
              ),
              ...accountProvider.accounts.take(3).map((account) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _parseColor(account.color),
                    child: Icon(
                      _getAccountIcon(account.type),
                      color: Colors.white,
                    ),
                  ),
                  title: Text(account.name),
                  subtitle: Text(account.type.toString().split('.').last),
                  trailing: Text(
                    CurrencyFormatter.format(account.balance),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: account.balance >= 0 ? Colors.green : Colors.red,
                        ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecentTransactions() {
    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, _) {
        final transactions = transactionProvider.transactions.take(5).toList();
        
        if (transactions.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.noTransactionsYet,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddEditTransactionScreen(),
                          ),
                        );
                        if (result == true) {
                          context.read<TransactionProvider>().loadTransactions();
                        }
                      },
                      child: const Text(AppLocalizations.addTransaction),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.recentTransactions,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    TextButton(
                      onPressed: () {
                        // This will be handled by parent navigation
                      },
                      child: const Text(AppLocalizations.viewAll),
                    ),
                  ],
                ),
              ),
              ...transactions.map((transaction) {
                return _buildTransactionTile(transaction);
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTransactionTile(Transaction transaction) {
    return Consumer2<CategoryProvider, AccountProvider>(
      builder: (context, categoryProvider, accountProvider, _) {
        final category = categoryProvider.getCategoryById(transaction.categoryId);
        final account = accountProvider.getAccountById(transaction.accountId);

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: _parseColor(category?.color ?? '#9E9E9E'),
            child: Icon(
              _getIconData(category?.icon ?? 'help'),
              color: Colors.white,
              size: 20,
            ),
          ),
          title: Text(category?.name ?? 'Unknown'),
          subtitle: Text(
            '${account?.name ?? 'Unknown'} • ${DateFormat('MMM dd, yyyy').format(transaction.date)}',
          ),
          trailing: Text(
            '${transaction.type == TransactionType.income ? '+' : '-'}${CurrencyFormatter.format(transaction.amount)}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: transaction.type == TransactionType.income
                      ? Colors.green
                      : Colors.red,
                ),
          ),
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddEditTransactionScreen(transaction: transaction),
              ),
            );
            if (result == true) {
              context.read<TransactionProvider>().loadTransactions();
            }
          },
        );
      },
    );
  }

  Color _parseColor(String colorString) {
    try {
      return Color(int.parse(colorString.replaceFirst('#', '0xFF')));
    } catch (e) {
      return Colors.grey;
    }
  }

  IconData _getAccountIcon(accountType) {
    switch (accountType.toString().split('.').last) {
      case 'cash':
        return Icons.money;
      case 'bank':
        return Icons.account_balance;
      case 'creditCard':
        return Icons.credit_card;
      case 'savings':
        return Icons.savings;
      case 'investment':
        return Icons.trending_up;
      default:
        return Icons.account_balance_wallet;
    }
  }

  IconData _getIconData(String iconName) {
    // Map icon names to Material Icons
    final iconMap = {
      'work': Icons.work,
      'laptop': Icons.laptop,
      'card_giftcard': Icons.card_giftcard,
      'trending_up': Icons.trending_up,
      'attach_money': Icons.attach_money,
      'restaurant': Icons.restaurant,
      'directions_car': Icons.directions_car,
      'movie': Icons.movie,
      'home': Icons.home,
      'local_hospital': Icons.local_hospital,
      'shopping_bag': Icons.shopping_bag,
      'school': Icons.school,
      'receipt': Icons.receipt,
      'more_horiz': Icons.more_horiz,
    };
    return iconMap[iconName] ?? Icons.help;
  }
}

