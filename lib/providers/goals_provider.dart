import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/savings_goal.dart';
import '../services/database_service.dart';

class GoalsProvider extends ChangeNotifier {
  List<SavingsGoal> _goals = [];
  bool _isLoading = false;
  String? _error;

  List<SavingsGoal> get goals => List.unmodifiable(_goals);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadGoals() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _goals = await DatabaseService.fetchAllGoals();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addGoal({
    required String name,
    required String description,
    required double targetAmount,
    DateTime? deadline,
  }) async {
    final goal = SavingsGoal(
      id: const Uuid().v4(),
      name: name,
      description: description,
      targetAmount: targetAmount,
      currentAmount: 0.0,
      createdAt: DateTime.now(),
      deadline: deadline,
    );
    await DatabaseService.insertGoal(goal);
    _goals.insert(0, goal);
    notifyListeners();
  }

  Future<void> addSavingsToGoal(String goalId, double amount) async {
    final index = _goals.indexWhere((g) => g.id == goalId);
    if (index == -1) return;

    final goal = _goals[index];
    final updated = goal.copyWith(
      currentAmount: (goal.currentAmount + amount)
          .clamp(0.0, goal.targetAmount),
    );
    await DatabaseService.updateGoal(updated);
    _goals[index] = updated;
    notifyListeners();
  }

  Future<void> deleteGoal(String id) async {
    await DatabaseService.deleteGoal(id);
    _goals.removeWhere((g) => g.id == id);
    notifyListeners();
  }

  /// Distribuye los ahorros netos del mes entre todas las metas activas.
  Future<void> distributeMonthlySavings(double netSavings) async {
    final activeGoals = _goals.where((g) => !g.isCompleted).toList();
    if (activeGoals.isEmpty || netSavings <= 0) return;

    final perGoal = netSavings / activeGoals.length;
    for (final g in activeGoals) {
      await addSavingsToGoal(g.id, perGoal);
    }
  }
}
