import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/transaction_model.dart';
import 'package:uuid/uuid.dart';

class TransactionProvider with ChangeNotifier {
  static const String _boxName = 'transactionsBox';
  List<TransactionModel> _transactions = [];

  List<TransactionModel> get transactions => _transactions;

  double get totalIncome => _transactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => !t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get netBalance => totalIncome - totalExpense;

  Future<void> init() async {
    final box = await Hive.openBox<TransactionModel>(_boxName);
    _transactions = box.values.toList();
    _transactions.sort((a, b) => b.date.compareTo(a.date)); // Newest first
    notifyListeners();
  }

  Future<void> addTransaction({
    required double amount,
    required bool isIncome,
    required String category,
    required String description,
    required DateTime date,
    required String currency,
  }) async {
    final transaction = TransactionModel(
      id: const Uuid().v4(),
      amount: amount,
      isIncome: isIncome,
      category: category,
      description: description,
      date: date,
      currency: currency,
    );

    final box = Hive.box<TransactionModel>(_boxName);
    await box.put(transaction.id, transaction);
    _transactions.add(transaction);
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    final box = Hive.box<TransactionModel>(_boxName);
    await box.put(transaction.id, transaction);
    
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      _transactions[index] = transaction;
      _transactions.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(String id) async {
    final box = Hive.box<TransactionModel>(_boxName);
    await box.delete(id);
    
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
