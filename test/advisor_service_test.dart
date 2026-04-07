import 'package:flutter_test/flutter_test.dart';
import 'package:finance_tracker/services/advisor_service.dart';
import 'package:finance_tracker/models/transaction.dart';

void main() {
  group('AdvisorService - analyzeMonthly()', () {
    final baseDate = DateTime(2024, 3, 15);

    Transaction makeIncome(double amount) => Transaction(
          id: 'income-1',
          description: 'Sueldo',
          amount: amount,
          type: TransactionType.income,
          category: 'Salario',
          date: baseDate,
        );

    Transaction makeExpense(double amount, String category) => Transaction(
          id: 'expense-${category.toLowerCase()}',
          description: category,
          amount: amount,
          type: TransactionType.expense,
          category: category,
          date: baseDate,
        );

    test('Sin transacciones no genera alertas', () {
      final alerts = AdvisorService.analyzeMonthly([], 2024, 3);
      expect(alerts, isEmpty);
    });

    test('Sin ingresos no genera alertas', () {
      final txs = [makeExpense(1000, 'Alimentación')];
      final alerts = AdvisorService.analyzeMonthly(txs, 2024, 3);
      expect(alerts, isEmpty);
    });

    test('Genera alerta cuando Entretenimiento supera el 10% de ingresos', () {
      // Income: 1000, Entertainment: 150 (15% > 10% max)
      final txs = [
        makeIncome(1000),
        makeExpense(150, 'Entretenimiento'),
      ];
      final alerts = AdvisorService.analyzeMonthly(txs, 2024, 3);
      expect(alerts.length, 1);
      expect(alerts.first.category, 'Entretenimiento');
      expect(alerts.first.spentPercent, closeTo(0.15, 0.001));
    });

    test('No genera alerta cuando el gasto está dentro del límite', () {
      // Income: 1000, Food: 200 (20% <= 30% max)
      final txs = [
        makeIncome(1000),
        makeExpense(200, 'Alimentación'),
      ];
      final alerts = AdvisorService.analyzeMonthly(txs, 2024, 3);
      expect(alerts, isEmpty);
    });

    test('Genera alertas para múltiples categorías excedidas', () {
      final txs = [
        makeIncome(1000),
        makeExpense(150, 'Entretenimiento'), // 15% > 10%
        makeExpense(200, 'Transporte'), // 20% > 15%
      ];
      final alerts = AdvisorService.analyzeMonthly(txs, 2024, 3);
      expect(alerts.length, 2);
    });

    test('isCritical es true cuando supera 1.5x el límite', () {
      // Entretenimiento max = 10%, critical = 15%+
      final txs = [
        makeIncome(1000),
        makeExpense(200, 'Entretenimiento'), // 20% > 15% (1.5x del max 10%)
      ];
      final alerts = AdvisorService.analyzeMonthly(txs, 2024, 3);
      expect(alerts.length, 1);
      expect(alerts.first.isCritical, isTrue);
    });

    test('Alertas se ordenan por porcentaje descendente', () {
      final txs = [
        makeIncome(1000),
        makeExpense(120, 'Entretenimiento'), // 12%
        makeExpense(200, 'Transporte'), // 20%
      ];
      final alerts = AdvisorService.analyzeMonthly(txs, 2024, 3);
      expect(alerts.length, 2);
      expect(alerts.first.spentPercent,
          greaterThanOrEqualTo(alerts.last.spentPercent));
    });
  });

  group('AdvisorService - monthlyNetSavings()', () {
    test('Calcula ahorro neto correctamente', () {
      final txs = [
        Transaction(
          id: '1',
          description: 'Sueldo',
          amount: 1000,
          type: TransactionType.income,
          category: 'Salario',
          date: DateTime(2024, 3, 1),
        ),
        Transaction(
          id: '2',
          description: 'Alquiler',
          amount: 300,
          type: TransactionType.expense,
          category: 'Vivienda',
          date: DateTime(2024, 3, 15),
        ),
      ];
      final savings = AdvisorService.monthlyNetSavings(txs, 2024, 3);
      expect(savings, closeTo(700, 0.001));
    });

    test('Ahorro negativo cuando gastos superan ingresos', () {
      final txs = [
        Transaction(
          id: '1',
          description: 'Sueldo',
          amount: 500,
          type: TransactionType.income,
          category: 'Salario',
          date: DateTime(2024, 3, 1),
        ),
        Transaction(
          id: '2',
          description: 'Gastos varios',
          amount: 700,
          type: TransactionType.expense,
          category: 'Otros',
          date: DateTime(2024, 3, 15),
        ),
      ];
      final savings = AdvisorService.monthlyNetSavings(txs, 2024, 3);
      expect(savings, closeTo(-200, 0.001));
    });
  });
}
