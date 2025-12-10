import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../providers/account_provider.dart';
import '../providers/category_provider.dart';
import '../utils/app_localizations.dart';
import '../utils/currency_formatter.dart';

class AddEditTransactionScreen extends StatefulWidget {
  final Transaction? transaction;

  const AddEditTransactionScreen({super.key, this.transaction});

  @override
  State<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _noteController = TextEditingController();
  final _tagsController = TextEditingController();

  TransactionType _type = TransactionType.expense;
  String? _selectedAccountId;
  String? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();
  String? _paymentMethod;
  final List<String> _tags = [];

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      final t = widget.transaction!;
      _type = t.type;
      _selectedAccountId = t.accountId;
      _selectedCategoryId = t.categoryId;
      _selectedDate = t.date;
      _amountController.text = t.amount.toString();
      _descriptionController.text = t.description ?? '';
      _noteController.text = t.note ?? '';
      _paymentMethod = t.paymentMethod;
      _tags.addAll(t.tags);
      _tagsController.text = t.tags.join(', ');
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _noteController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAccountId == null || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppLocalizations.pleaseSelectAccountAndCategory),
        ),
      );
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppLocalizations.pleaseEnterValidAmount)),
      );
      return;
    }

    // Check account balance for expense transactions
    if (_type == TransactionType.expense) {
      final accountProvider = context.read<AccountProvider>();
      final account = accountProvider.getAccountById(_selectedAccountId!);
      if (account != null) {
        // Calculate projected balance (considering old transaction if editing)
        double currentBalance = account.balance;
        if (widget.transaction != null &&
            widget.transaction!.type == TransactionType.expense) {
          // If editing an expense, add back the old amount
          currentBalance += widget.transaction!.amount;
        } else if (widget.transaction != null &&
            widget.transaction!.type == TransactionType.income) {
          // If changing from income to expense, subtract the old income
          currentBalance -= widget.transaction!.amount;
        }

        if (currentBalance < amount) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${AppLocalizations.insufficientBalanceDetails} ${CurrencyFormatter.format(currentBalance)}',
              ),
              duration: const Duration(seconds: 3),
            ),
          );
          return;
        }
      }
    }

    final now = DateTime.now();
    final transaction = Transaction(
      id: widget.transaction?.id ?? const Uuid().v4(),
      accountId: _selectedAccountId!,
      type: _type,
      amount: amount,
      categoryId: _selectedCategoryId!,
      date: _selectedDate,
      description: _descriptionController.text.isEmpty
          ? null
          : _descriptionController.text,
      paymentMethod: _paymentMethod,
      tags: _tags,
      note: _noteController.text.isEmpty ? null : _noteController.text,
      createdAt: widget.transaction?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      final provider = context.read<TransactionProvider>();
      if (widget.transaction == null) {
        await provider.addTransaction(transaction);
      } else {
        await provider.updateTransaction(transaction);
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = e.toString();
        if (errorMessage.contains('Insufficient balance')) {
          errorMessage = AppLocalizations.insufficientBalance;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Алдаа: $errorMessage'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transaction == null
              ? AppLocalizations.addTransactionTitle
              : AppLocalizations.editTransactionTitle,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Type selector
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text(AppLocalizations.expense),
                  icon: Icon(Icons.remove),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text(AppLocalizations.income),
                  icon: Icon(Icons.add),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (Set<TransactionType> newSelection) {
                setState(() {
                  _type = newSelection.first;
                  _selectedCategoryId =
                      null; // Reset category when type changes
                });
              },
            ),
            const SizedBox(height: 24),

            // Amount
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: AppLocalizations.amount,
                prefixText: '₮ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return AppLocalizations.pleaseEnterAmount;
                }
                final amount = double.tryParse(value);
                if (amount == null || amount <= 0) {
                  return AppLocalizations.pleaseEnterValidAmount;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Account
            Consumer<AccountProvider>(
              builder: (context, provider, _) {
                return DropdownButtonFormField<String>(
                  value: _selectedAccountId,
                  decoration: const InputDecoration(
                    labelText: AppLocalizations.account,
                  ),
                  items: provider.accounts.map((account) {
                    return DropdownMenuItem(
                      value: account.id,
                      child: Text(account.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedAccountId = value);
                  },
                  validator: (value) {
                    if (value == null)
                      return AppLocalizations.pleaseSelectAccount;
                    return null;
                  },
                );
              },
            ),
            const SizedBox(height: 16),

            // Category
            Consumer<CategoryProvider>(
              builder: (context, provider, _) {
                final categories = _type == TransactionType.income
                    ? provider.incomeCategories
                    : provider.expenseCategories;
                return DropdownButtonFormField<String>(
                  value: _selectedCategoryId,
                  decoration: const InputDecoration(
                    labelText: AppLocalizations.category,
                  ),
                  items: categories.map((category) {
                    return DropdownMenuItem(
                      value: category.id,
                      child: Row(
                        children: [
                          Icon(
                            _getIconData(category.icon),
                            color: _parseColor(category.color),
                          ),
                          const SizedBox(width: 8),
                          Text(category.name),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedCategoryId = value);
                  },
                  validator: (value) {
                    if (value == null)
                      return AppLocalizations.pleaseSelectCategory;
                    return null;
                  },
                );
              },
            ),
            const SizedBox(height: 16),

            // Date
            ListTile(
              title: const Text(AppLocalizations.date),
              subtitle: Text(
                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() => _selectedDate = picked);
                }
              },
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: AppLocalizations.description,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // Payment Method
            DropdownButtonFormField<String>(
              value: _paymentMethod,
              decoration: const InputDecoration(
                labelText: AppLocalizations.paymentMethod,
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Cash',
                  child: Text(AppLocalizations.cash),
                ),
                DropdownMenuItem(
                  value: 'Card',
                  child: Text(AppLocalizations.card),
                ),
                DropdownMenuItem(
                  value: 'Bank Transfer',
                  child: Text(AppLocalizations.bankTransfer),
                ),
                DropdownMenuItem(
                  value: 'Digital Wallet',
                  child: Text(AppLocalizations.digitalWallet),
                ),
                DropdownMenuItem(
                  value: 'Other',
                  child: Text(AppLocalizations.other),
                ),
              ],
              onChanged: (value) {
                setState(() => _paymentMethod = value);
              },
            ),
            const SizedBox(height: 16),

            // Tags
            // TextFormField(
            //   controller: _tagsController,
            //   decoration: const InputDecoration(
            //     labelText: AppLocalizations.tags,
            //     hintText: AppLocalizations.tagsHint,
            //   ),
            //   onChanged: (value) {
            //     setState(() {
            //       _tags.clear();
            //       _tags.addAll(
            //         value.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty),
            //       );
            //     });
            //   },
            // ),
            // const SizedBox(height: 16),

            // Note
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: AppLocalizations.note,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // Save button
            ElevatedButton(
              onPressed: _saveTransaction,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(AppLocalizations.saveTransaction),
            ),
          ],
        ),
      ),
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
