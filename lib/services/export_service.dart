import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../services/database_service.dart';

class ExportService {
  final DatabaseService _db = DatabaseService.instance;

  Future<String> exportToCSV() async {
    final transactions = await _db.getTransactions();
    
    final List<List<dynamic>> rows = [];
    rows.add([
      'Date',
      'Type',
      'Amount',
      'Category',
      'Account',
      'Description',
      'Payment Method',
      'Tags',
      'Note',
    ]);

    for (var transaction in transactions) {
      final account = await _db.getAccount(transaction.accountId);
      final category = await _db.getCategory(transaction.categoryId);

      rows.add([
        DateFormat('yyyy-MM-dd HH:mm:ss').format(transaction.date),
        transaction.type.toString().split('.').last,
        transaction.amount.toStringAsFixed(2),
        category?.name ?? 'Unknown',
        account?.name ?? 'Unknown',
        transaction.description ?? '',
        transaction.paymentMethod ?? '',
        transaction.tags.join('; '),
        transaction.note ?? '',
      ]);
    }

    final csv = const ListToCsvConverter().convert(rows);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/transactions_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv');
    await file.writeAsString(csv);

    // Share the file
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Personal Finance Transactions Export',
    );

    return file.path;
  }
}

