import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';
import '../services/category_service.dart';

class TransactionProvider extends ChangeNotifier {
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  List<Transaction> get transactions => List.unmodifiable(_transactions);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadTransactions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _transactions = await DatabaseService.fetchAllTransactions();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction({
    required String description,
    required double amount,
    required TransactionType type,
    String? manualCategory,
    DateTime? date,
  }) async {
    final category =
        manualCategory ?? CategoryService.classify(type, description);
    final t = Transaction(
      id: const Uuid().v4(),
      description: description,
      amount: amount,
      type: type,
      category: category,
      date: date ?? DateTime.now(),
    );
    await DatabaseService.insertTransaction(t);
    _transactions.insert(0, t);
    notifyListeners();
  }

  Future<void> deleteTransaction(String id) async {
    await DatabaseService.deleteTransaction(id);
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // ── Analytics ─────────────────────────────────────────────────────────────

  double get totalIncome => _transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0, (s, t) => s + t.amount);

  double get totalExpenses => _transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0, (s, t) => s + t.amount);

  double get balance => totalIncome - totalExpenses;

  double incomeForMonth(int year, int month) => _transactions
      .where((t) =>
          t.type == TransactionType.income &&
          t.date.year == year &&
          t.date.month == month)
      .fold(0, (s, t) => s + t.amount);

  double expensesForMonth(int year, int month) => _transactions
      .where((t) =>
          t.type == TransactionType.expense &&
          t.date.year == year &&
          t.date.month == month)
      .fold(0, (s, t) => s + t.amount);

  double savingsForMonth(int year, int month) =>
      incomeForMonth(year, month) - expensesForMonth(year, month);

  List<Transaction> transactionsForMonth(int year, int month) =>
      _transactions
          .where((t) => t.date.year == year && t.date.month == month)
          .toList();

  /// Gastos agrupados por categoría para el mes dado.
  Map<String, double> expensesByCategoryForMonth(int year, int month) {
    final result = <String, double>{};
    for (final t in _transactions.where((t) =>
        t.type == TransactionType.expense &&
        t.date.year == year &&
        t.date.month == month)) {
      result[t.category] = (result[t.category] ?? 0) + t.amount;
    }
    return result;
  }
}
