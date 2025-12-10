import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recurring_transaction_provider.dart';
import '../providers/category_provider.dart';
import '../providers/account_provider.dart';
import '../models/recurring_transaction.dart';
import '../utils/currency_formatter.dart';
import 'add_edit_recurring_transaction_screen.dart';

class RecurringTransactionsScreen extends StatelessWidget {
  const RecurringTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recurring Transactions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddEditRecurringTransactionScreen(),
                ),
              );
              if (result == true) {
                context.read<RecurringTransactionProvider>().loadRecurringTransactions();
              }
            },
          ),
        ],
      ),
      body: Consumer<RecurringTransactionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.recurringTransactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.repeat_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No recurring transactions',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddEditRecurringTransactionScreen(),
                        ),
                      );
                      if (result == true) {
                        provider.loadRecurringTransactions();
                      }
                    },
                    child: const Text('Add Recurring Transaction'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.recurringTransactions.length,
            itemBuilder: (context, index) {
              final recurring = provider.recurringTransactions[index];
              return _buildRecurringTransactionTile(context, recurring, provider);
            },
          );
        },
      ),
    );
  }

  Widget _buildRecurringTransactionTile(
    BuildContext context,
    RecurringTransaction recurring,
    RecurringTransactionProvider provider,
  ) {
    return Consumer2<CategoryProvider, AccountProvider>(
      builder: (context, categoryProvider, accountProvider, _) {
        final category = categoryProvider.getCategoryById(recurring.categoryId);
        final account = accountProvider.getAccountById(recurring.accountId);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _parseColor(category?.color ?? '#9E9E9E'),
              child: Icon(
                _getIconData(category?.icon ?? 'help'),
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(category?.name ?? 'Unknown'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(account?.name ?? 'Unknown'),
                if (recurring.description != null) Text(recurring.description!),
                Text(
                  '${_getRecurrenceText(recurring.recurrenceType)} • ${CurrencyFormatter.format(recurring.amount)}',
                ),
                Row(
                  children: [
                    Chip(
                      label: Text(
                        recurring.isActive ? 'Active' : 'Inactive',
                        style: const TextStyle(fontSize: 12),
                      ),
                      backgroundColor: recurring.isActive ? Colors.green : Colors.grey,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ],
            ),
            trailing: PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(recurring.isActive ? 'Deactivate' : 'Activate'),
                ),
                const PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: Colors.red)),
                ),
              ],
              onSelected: (value) async {
                if (value == 'toggle') {
                  await _toggleRecurring(context, recurring, provider);
                } else if (value == 'edit') {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditRecurringTransactionScreen(
                        recurringTransaction: recurring,
                      ),
                    ),
                  );
                  if (result == true) {
                    provider.loadRecurringTransactions();
                  }
                } else if (value == 'delete') {
                  await _deleteRecurring(context, recurring, provider);
                }
              },
            ),
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditRecurringTransactionScreen(
                    recurringTransaction: recurring,
                  ),
                ),
              );
              if (result == true) {
                provider.loadRecurringTransactions();
              }
            },
          ),
        );
      },
    );
  }

  Future<void> _toggleRecurring(
    BuildContext context,
    RecurringTransaction recurring,
    RecurringTransactionProvider provider,
  ) async {
    try {
      await provider.updateRecurringTransaction(
        recurring.copyWith(isActive: !recurring.isActive),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _deleteRecurring(
    BuildContext context,
    RecurringTransaction recurring,
    RecurringTransactionProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Recurring Transaction'),
        content: const Text(
          'Are you sure you want to delete this recurring transaction?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await provider.deleteRecurringTransaction(recurring.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Recurring transaction deleted')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  String _getRecurrenceText(RecurrenceType type) {
    switch (type) {
      case RecurrenceType.daily:
        return 'Daily';
      case RecurrenceType.weekly:
        return 'Weekly';
      case RecurrenceType.monthly:
        return 'Monthly';
      case RecurrenceType.yearly:
        return 'Yearly';
    }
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

