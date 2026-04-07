import 'package:flutter_test/flutter_test.dart';
import 'package:finance_tracker/models/savings_goal.dart';

void main() {
  group('SavingsGoal - progress', () {
    test('progress es 0 cuando no hay ahorro', () {
      final goal = SavingsGoal(
        id: '1',
        name: 'Reloj',
        description: '',
        targetAmount: 1000,
        currentAmount: 0,
        createdAt: DateTime.now(),
      );
      expect(goal.progress, 0.0);
    });

    test('progress es 0.5 al llegar al 50%', () {
      final goal = SavingsGoal(
        id: '1',
        name: 'Reloj',
        description: '',
        targetAmount: 1000,
        currentAmount: 500,
        createdAt: DateTime.now(),
      );
      expect(goal.progress, closeTo(0.5, 0.001));
    });

    test('progress no supera 1.0 aunque currentAmount > targetAmount', () {
      final goal = SavingsGoal(
        id: '1',
        name: 'Reloj',
        description: '',
        targetAmount: 1000,
        currentAmount: 1500,
        createdAt: DateTime.now(),
      );
      expect(goal.progress, 1.0);
    });

    test('isCompleted es true cuando currentAmount >= targetAmount', () {
      final goal = SavingsGoal(
        id: '1',
        name: 'Reloj',
        description: '',
        targetAmount: 1000,
        currentAmount: 1000,
        createdAt: DateTime.now(),
      );
      expect(goal.isCompleted, isTrue);
    });

    test('remainingAmount es correcto', () {
      final goal = SavingsGoal(
        id: '1',
        name: 'Reloj',
        description: '',
        targetAmount: 1000,
        currentAmount: 300,
        createdAt: DateTime.now(),
      );
      expect(goal.remainingAmount, closeTo(700, 0.001));
    });

    test('remainingAmount no es negativo', () {
      final goal = SavingsGoal(
        id: '1',
        name: 'Reloj',
        description: '',
        targetAmount: 1000,
        currentAmount: 1200,
        createdAt: DateTime.now(),
      );
      expect(goal.remainingAmount, 0.0);
    });
  });

  group('SavingsGoal - serialización', () {
    test('toMap y fromMap son inversos', () {
      final original = SavingsGoal(
        id: 'abc-123',
        name: 'Viaje a Europa',
        description: 'Ahorrar para vacaciones',
        targetAmount: 5000.0,
        currentAmount: 1200.0,
        createdAt: DateTime(2024, 1, 15),
        deadline: DateTime(2024, 12, 31),
      );

      final map = original.toMap();
      final restored = SavingsGoal.fromMap(map);

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.description, original.description);
      expect(restored.targetAmount, original.targetAmount);
      expect(restored.currentAmount, original.currentAmount);
      expect(restored.createdAt.toIso8601String(),
          original.createdAt.toIso8601String());
      expect(restored.deadline?.toIso8601String(),
          original.deadline?.toIso8601String());
    });
  });
}
