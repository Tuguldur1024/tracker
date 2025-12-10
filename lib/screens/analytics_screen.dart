import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import '../providers/budget_provider.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../utils/currency_formatter.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final startDate = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final endDate = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0, 23, 59, 59);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMonthSelector(),
            const SizedBox(height: 24),
            Consumer<TransactionProvider>(
              builder: (context, provider, _) {
                final income = provider.getTotalIncome(
                  startDate: startDate,
                  endDate: endDate,
                );
                final expense = provider.getTotalExpense(
                  startDate: startDate,
                  endDate: endDate,
                );
                return _buildIncomeExpenseChart(income, expense);
              },
            ),
            const SizedBox(height: 24),
            _buildCategoryChart(TransactionType.expense, startDate, endDate),
            const SizedBox(height: 24),
            _buildCategoryChart(TransactionType.income, startDate, endDate),
            const SizedBox(height: 24),
            _buildTopCategories(startDate, endDate),
            const SizedBox(height: 24),
            _buildBudgetProgress(startDate, endDate),
          ],
        ),
      ),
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

  Widget _buildIncomeExpenseChart(double income, double expense) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Income vs Expense',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: (income > expense ? income : expense) * 1.2,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() == 0) return const Text('Income');
                          if (value.toInt() == 1) return const Text('Expense');
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(CurrencyFormatter.formatCompact(value));
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    BarChartGroupData(
                      x: 0,
                      barRods: [
                        BarChartRodData(
                          toY: income,
                          color: Colors.green,
                          width: 40,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 1,
                      barRods: [
                        BarChartRodData(
                          toY: expense,
                          color: Colors.red,
                          width: 40,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChart(
    TransactionType type,
    DateTime startDate,
    DateTime endDate,
  ) {
    return Consumer2<TransactionProvider, CategoryProvider>(
      builder: (context, transactionProvider, categoryProvider, _) {
        final categoryTotals = transactionProvider.getCategoryTotals(type);
        final categories = categoryProvider.categories
            .where((c) => c.type == (type == TransactionType.income
                ? CategoryType.income
                : CategoryType.expense))
            .toList();

        if (categoryTotals.isEmpty) {
          return const SizedBox.shrink();
        }

        final total = categoryTotals.values.fold(0.0, (sum, value) => sum + value);
        final pieData = categoryTotals.entries.map((entry) {
          final category = categories.firstWhere(
            (c) => c.id == entry.key,
            orElse: () => categories.first,
          );
          return {
            'category': category,
            'amount': entry.value,
            'percentage': (entry.value / total * 100),
          };
        }).toList()
          ..sort((a, b) => (b['amount'] as double).compareTo(a['amount'] as double));

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type == TransactionType.income ? 'Income by Category' : 'Expense by Category',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sections: pieData.asMap().entries.map((entry) {
                        final index = entry.key;
                        final data = entry.value;
                        final category = data['category'] as dynamic;
                        final amount = data['amount'] as double;
                        final percentage = data['percentage'] as double;

                        return PieChartSectionData(
                          value: amount,
                          title: '${percentage.toStringAsFixed(1)}%',
                          color: _parseColor(category.color),
                          radius: 80,
                        );
                      }).toList(),
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ...pieData.take(5).map((data) {
                  final category = data['category'] as dynamic;
                  final amount = data['amount'] as double;
                  final percentage = data['percentage'] as double;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _parseColor(category.color),
                      child: Icon(
                        _getIconData(category.icon),
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    title: Text(category.name),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.format(amount),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopCategories(DateTime startDate, DateTime endDate) {
    return Consumer2<TransactionProvider, CategoryProvider>(
      builder: (context, transactionProvider, categoryProvider, _) {
        final categoryTotals = transactionProvider.getCategoryTotals(TransactionType.expense);
        final categories = categoryProvider.expenseCategories;

        if (categoryTotals.isEmpty) {
          return const SizedBox.shrink();
        }

        final sorted = categoryTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Top Spending Categories',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                ...sorted.take(5).map((entryData) {
                  final category = categories.firstWhere(
                    (c) => c.id == entryData.key,
                    orElse: () => categories.first,
                  );
                  final maxAmount = sorted.first.value;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: _parseColor(category.color),
                                  radius: 16,
                                  child: Icon(
                                    _getIconData(category.icon),
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  category.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            Text(
                              CurrencyFormatter.format(entryData.value),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: entryData.value / maxAmount,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _parseColor(category.color),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBudgetProgress(DateTime startDate, DateTime endDate) {
    return Consumer2<BudgetProvider, CategoryProvider>(
      builder: (context, budgetProvider, categoryProvider, _) {
        final budgets = budgetProvider.budgets
            .where((b) =>
                b.startDate.isBefore(endDate) && b.endDate.isAfter(startDate))
            .toList();

        if (budgets.isEmpty) {
          return const SizedBox.shrink();
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Budget Progress',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                ...budgets.map((budget) {
                  final category = categoryProvider.getCategoryById(budget.categoryId);
                  if (category == null) return const SizedBox.shrink();
                  final spent = budgetProvider.getSpentForCategory(
                    budget.categoryId,
                    month: _selectedMonth,
                  );
                  final progress = budgetProvider.getBudgetProgress(
                    budget.categoryId,
                    month: _selectedMonth,
                  );
                  final remaining = budget.limit - spent;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              category.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${CurrencyFormatter.format(spent)} / ${CurrencyFormatter.format(budget.limit)}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            progress > 1.0 ? Colors.red : Colors.green,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          remaining >= 0
                              ? 'Remaining: ${CurrencyFormatter.format(remaining)}'
                              : 'Over budget: ${CurrencyFormatter.format(-remaining)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: remaining >= 0 ? Colors.green : Colors.red,
                              ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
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

  IconData _getIconData(String iconName) {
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

