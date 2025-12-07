import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/transaction.dart';

class TransactionProvider extends ChangeNotifier {
  final Box<TransactionModel> _box = Hive.box<TransactionModel>('transactions');

  // Return list newest-first (for UI)
  List<TransactionModel> get all {
    final list = _box.values.toList();
    return list.reversed.toList();
  }

  // Add new transaction
  Future<void> add(TransactionModel t) async {
    await _box.add(t);
    notifyListeners();
  }

  // Delete by UI index (0 = newest). Convert to hive key index
  Future<void> delete(int uiIndex) async {
    final int realIndex = _box.length - 1 - uiIndex;
    final key = _box.keyAt(realIndex);
    await _box.delete(key);
    notifyListeners();
  }

  // Edit by UI index
  Future<void> edit(int uiIndex, TransactionModel newT) async {
    final int realIndex = _box.length - 1 - uiIndex;
    final key = _box.keyAt(realIndex);
    await _box.put(key, newT);
    notifyListeners();
  }

  // Totals only for expenses for statistics (you can change to include income)
  Map<String, double> get expenseCategoryTotals {
    Map<String, double> totals = {};
    for (var t in all) {
      if (!t.isExpense) continue;
      totals[t.category] = (totals[t.category] ?? 0) + t.amount;
    }
    return totals;
  }

  Map<String, double> get categoryTotals {
    Map<String, double> totals = {};
    for (var t in all) {
      totals[t.category] = (totals[t.category] ?? 0) + t.amount;
    }
    return totals;
  }

  double get totalIncome =>
      all.fold(0.0, (s, t) => s + (t.isExpense ? 0 : t.amount));
  double get totalExpense =>
      all.fold(0.0, (s, t) => s + (t.isExpense ? t.amount : 0.0));
}
